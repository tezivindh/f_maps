import 'dart:async';
import 'dart:convert';
import 'package:flutter_riverpod/legacy.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';
import 'package:maps_flutter/models/map_state.dart';
import 'package:geolocator/geolocator.dart' as geo;
import 'package:maps_flutter/services/direction_service.dart';
import 'package:maps_flutter/services/location_service.dart';
import 'package:maps_flutter/services/search_service.dart';

final mapProvider = StateNotifierProvider<MapNotifier, MapState>((ref) => MapNotifier());

class MapNotifier extends StateNotifier<MapState> {
  MapNotifier() : super(const MapState());

  MapboxMap? _mapboxMap;
  geo.Position? _currentposition;
  PointAnnotationManager? _annotationManager;
  PointAnnotation? _driverMarker;
  StreamSubscription? _simulationSubscription;

  final SearchService _searchService = SearchService();
  final DirectionService _directionService = DirectionService();

  static const String _routeSourceId = 'route-source';
  static const String _routeLayerId = 'route-layer';

  
  Future<void> onMapCreated(MapboxMap mapboxMap) async {
    _mapboxMap = mapboxMap;
    _annotationManager = await _mapboxMap!.annotations.createPointAnnotationManager(id: 'driver-layer', below: '');
    
    await mapboxMap.location.updateSettings(
      LocationComponentSettings(
        enabled: true,
        pulsingEnabled: true,
        showAccuracyRing: true,
      )
    );
    
    await initLocation();
  }

  //Location
  Future<void> initLocation() async {
    final position = await LocationService.getCurrentPosition();
    if(position != null) {
      _currentposition = position;
      await flytoLocation(position.longitude, position.latitude, zoom : 14);
    }
  }

  //camera
  Future<void> flytoLocation(double long, double lat, {double zoom = 14}) async {
    await _mapboxMap?.flyTo(
      CameraOptions(
        center: Point(coordinates: Position(long, lat)),
        zoom: zoom,
        bearing: 0,
        pitch: 0
      ),
      MapAnimationOptions(duration: 1500)
    );
  }

  //search
  Future<void> onSearchChanged(String query) async {
    if(query.isEmpty) {
      state = state.copyWith(suggestions: [],showSuggestions: false);
      return;
    }

    final suggestions = await _searchService.getSuggestions(
      query,
      proximityLong: _currentposition?.longitude,
      proximityLat: _currentposition?.latitude,
    );
    state = state.copyWith(suggestions: suggestions, showSuggestions: suggestions.isNotEmpty);
  }

  void hideSuggestions() {
    state = state.copyWith(suggestions: [], showSuggestions: false);
  }

  Future<void> onSuggestionSelected(PlaceSuggestion place) async {
    hideSuggestions();
    state = state.copyWith(
      showSuggestions: false, 
      suggestions: [], 
      isLoading: true,
      selectedPlaceName: place.name
      );

    await flytoLocation(place.longitude, place.latitude, zoom: 13);

    if(_currentposition == null) {
      state = state.copyWith(isLoading: false);
      return;
    }

    final route = await _directionService.getRoute(
      originLong: _currentposition!.longitude,
      originLat: _currentposition!.latitude,
      destinationLong: place.longitude,
      destinationLat: place.latitude,
    );

    if(route != null) {
      state = state.copyWith(isLoading: false);
      await _drawroute(route);
      // await _createDriverMarker(
      //   route.coordinates[0][0],
      //   route.coordinates[0][1],
      //   );
        await _fitRouteBounds(route);
    }
    state = state.copyWith(isLoading: false);
  }

  //draw route
  Future<void> _drawroute(RouteResult route) async {
    final map = _mapboxMap;
    if(map == null) return;
    
    final styleLoaded = await map.style.isStyleLoaded();
    if(!styleLoaded) return;

    await clearRoute(clearState : false);

    final geoJson = {
      'type': 'Feature',
      'geometry': {
        'type': 'LineString',
        'coordinates': route.coordinates,
      },
    };
    await map.style.addSource(
      GeoJsonSource(id: _routeSourceId, data: jsonEncode(geoJson)),
    );

    await map.style.addLayer(
      LineLayer(
        id: _routeLayerId,
        sourceId: _routeSourceId,
        lineColor: 0xff4a90d9,
        lineWidth: 5.0,
        lineCap: LineCap.ROUND,
        lineJoin: LineJoin.ROUND,
      ),
    );

    await _annotationManager?.deleteAll();
    _annotationManager = await _mapboxMap?.annotations.createPointAnnotationManager();
  }

  //clear route
  Future<void> clearRoute({bool clearState = true}) async {
    final map = _mapboxMap;
    if(map == null) return;    
    try {
      await map.style.removeStyleLayer(_routeLayerId);
      await map.style.removeStyleSource(_routeSourceId);
    } catch (_) {}
    if(clearState) {
      state = state.copyWith(clearRoute: true);
    }
  }

  Future<void> _fitRouteBounds(RouteResult route) async {
    final map = _mapboxMap;
    if(map == null) return;

    final coordinates = route.coordinates;
    if(coordinates.isEmpty) return;

    double minLong = coordinates[0][0];
    double maxLong = coordinates[0][0];
    double minLat = coordinates[0][1];
    double maxLat = coordinates[0][1];

    for(final coord in coordinates) {
      if(coord[0] < minLong) minLong = coord[0];
      if(coord[0] > maxLong) maxLong = coord[0];
      if(coord[1] < minLat) minLat = coord[1];
      if(coord[1] > maxLat) maxLat = coord[1];
    }
    
    await _mapboxMap
    ?.cameraForCoordinateBounds(
      CoordinateBounds(
        southwest: Point(coordinates: Position(minLong, minLat)), 
        northeast: Point(coordinates: Position(maxLong, maxLat)), 
        infiniteBounds: false,
        ), 
        MbxEdgeInsets(top: 100, left: 50, bottom: 200, right: 50), 
        null, null, null, null,
        )
        .then(
          (camera) =>
            _mapboxMap?.flyTo(
              camera,
              MapAnimationOptions(duration: 1500),
            ),
        );
  }
  Future<void> recenterLocation() async {
    final position = await LocationService.getCurrentPosition();
    if(position != null) {
      _currentposition = position;
      await flytoLocation(position.longitude, position.latitude, zoom : 15);
    }
  }
} 