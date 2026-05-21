import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class PlaceSuggestion {
  final String id;
  final String name;
  final String fullAddress;
  final double longitude;
  final double latitude;

  PlaceSuggestion({
    required this.id,
    required this.name,
    required this.fullAddress,
    required this.longitude,
    required this.latitude,
  });
}

class SearchService {

  final Dio _dio = Dio();
  final String _token = dotenv.env['MAPBOX_ACCESS_TOKEN'] ?? '';

  Future<List<PlaceSuggestion>> getSuggestions(String query, {double? proximityLong, double? proximityLat}) async {
    try {
      // final proximity = (proximityLong != null && proximityLat != null) ? '$proximityLong,$proximityLat' : null;

      final response = await _dio.get(
        'https://api.mapbox.com/geocoding/v5/mapbox.places/$query.json',
        queryParameters: {
          'access_token': _token,
          'proximity': proximityLong != null && proximityLat != null ? '$proximityLong,$proximityLat' : null,
          'autocomplete': true,
          'limit': 5,
        },
      );

      final features = response.data['features'] as List;
      return features.map((feature) {
        final placeId = feature['id'] as String;
        final placeName = feature['text'] as String;
        final fullAddress = feature['place_name'] as String;
        final coordinates = feature['geometry']['coordinates'] as List;
        return PlaceSuggestion(
          id: placeId,
          name: placeName,
          fullAddress: fullAddress,
          longitude: coordinates[0] as double,
          latitude: coordinates[1] as double,
        );
      }).toList();
    } catch (e) {
      print('Error fetching suggestions: $e');
      return [];
    }
  }
}