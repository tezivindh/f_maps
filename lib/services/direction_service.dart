import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class RouteResult {
  final List<List<double>> coordinates;
  final double distanceMeters;
  final double durationSeconds;
  final String distanceText;
  final String durationText;

  RouteResult({
    required this.coordinates,
    required this.distanceMeters,
    required this.durationSeconds,
    required this.distanceText,
    required this.durationText,
  });
}


class DirectionService {

  final Dio _dio = Dio();
  final String _token = dotenv.env['MAPBOX_ACCESS_TOKEN'] ?? '';

  Future<RouteResult?> getRoute({
    required double originLong, 
    required double originLat, 
    required double destinationLong, 
    required double destinationLat,
    String profile = 'driving', // can be 'driving', 'walking', 'cycling' 
    }) async {
    try {
      final response = await _dio.get(
        'https://api.mapbox.com/directions/v5/mapbox/$profile/$originLong,$originLat;$destinationLong,$destinationLat',
        queryParameters: {
          'access_token': _token,
          'geometries': 'geojson',
          'overview': 'full',
          'steps': false,
        },
      );

      final routes = response.data['routes'] as List;
      if (routes.isEmpty) return null;

      final route = routes[0];
      final geometry = route['geometry']['coordinates'] as List;
      final distanceMeters = route['distance'] as double;
      final durationSeconds = route['duration'] as double;

      return RouteResult(
        coordinates: geometry.map((coord) => [coord[0] as double, coord[1] as double]).toList(),
        distanceMeters: distanceMeters,
        durationSeconds: durationSeconds,
        distanceText: _formatDistance(distanceMeters),
        durationText: _formatDuration(durationSeconds),
      );
    } catch (e) {
      print('Error fetching route: $e');
      return null;
    }
  }

  String _formatDistance(double distanceMeters) {
    if (distanceMeters >= 1000) return '${(distanceMeters / 1000).toStringAsFixed(1)} km'; 
    return '${distanceMeters.toInt()} m';
  }

  String _formatDuration(double durationSeconds) {
    final minutes = (durationSeconds / 60).round();
    if (minutes >= 60) {
      final hours = (minutes ~/ 60).round();
      final remainingMinutes = minutes % 60;
      return '$hours hr $remainingMinutes mins';
    }
    return '$minutes mins';
  }
}