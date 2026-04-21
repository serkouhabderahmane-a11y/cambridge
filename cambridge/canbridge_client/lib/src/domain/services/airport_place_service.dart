import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;

class AirportPlaceResult {
  final String description;
  final String placeId;
  final List<String> types;
  final String? structuredMainText;
  final String? structuredSecondaryText;

  AirportPlaceResult({
    required this.description,
    required this.placeId,
    required this.types,
    this.structuredMainText,
    this.structuredSecondaryText,
  });

  factory AirportPlaceResult.fromJson(Map<String, dynamic> json) {
    final structuredFormatting = json['structured_formatting'] as Map<String, dynamic>? ?? {};
    return AirportPlaceResult(
      description: json['description'] as String? ?? '',
      placeId: json['place_id'] as String? ?? '',
      types: List<String>.from(json['types'] ?? []),
      structuredMainText: structuredFormatting['main_text'] as String?,
      structuredSecondaryText: structuredFormatting['secondary_text'] as String?,
    );
  }
}

class PlaceDetails {
  final String name;
  final String description;
  final String address;
  final List<String> types;
  final double? latitude;
  final double? longitude;

  PlaceDetails({
    required this.name,
    required this.description,
    required this.address,
    required this.types,
    this.latitude,
    this.longitude,
  });

  bool get isAirport => types.contains('airport');
}

class AirportPlaceService {
  static const String _baseAutocompleteUrl =
      'https://maps.googleapis.com/maps/api/place/autocomplete/json';
  static const String _baseDetailsUrl =
      'https://maps.googleapis.com/maps/api/place/details/json';

  static const List<String> _airportKeywords = [
    'airport',
    'aéroport',
    'aeroport',
    'مطار',
    'flughafen',
    'lufthavn',
    'lufthansa',
    'aeropuerto',
    'aeroporto',
    'airport',
  ];

  static const List<String> _airportTypeFilter = [
    'airport',
  ];

  Future<List<AirportPlaceResult>> searchAirports(String query, {
    String? apiKey,
    String language = 'en',
    String? countryRestriction,
  }) async {
    if (query.isEmpty) {
      return [];
    }

    final effectiveApiKey = apiKey ?? _getApiKey();
    if (effectiveApiKey.isEmpty) {
      throw Exception('Google Places API key not configured');
    }

    final predictions = await _fetchPredictions(
      query: query,
      apiKey: effectiveApiKey,
      language: language,
      countryRestriction: countryRestriction,
    );

    print('AirportPlaceService: Before filter: ${predictions.length} predictions');

    final filteredPredictions = _filterAirportOnly(predictions);

    print('AirportPlaceService: After filter: ${filteredPredictions.length} predictions');

    return filteredPredictions;
  }

  Future<PlaceDetails?> getPlaceDetails(String placeId, {String? apiKey}) async {
    final effectiveApiKey = apiKey ?? _getApiKey();
    if (effectiveApiKey.isEmpty) {
      throw Exception('Google Places API key not configured');
    }

    final url = Uri.parse('$_baseDetailsUrl'
        '?place_id=$placeId'
        '&fields=name,types,address_components,formatted_address,geometry'
        '&key=$effectiveApiKey');

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == 'OK') {
          final result = data['result'] as Map<String, dynamic>;
          final geometry = result['geometry'] as Map<String, dynamic>?;
          final location = geometry?['location'] as Map<String, dynamic>?;

          return PlaceDetails(
            name: result['name'] as String? ?? '',
            description: result['formatted_address'] as String? ?? '',
            address: result['formatted_address'] as String? ?? '',
            types: List<String>.from(result['types'] ?? []),
            latitude: location?['lat'] as double?,
            longitude: location?['lng'] as double?,
          );
        }
      }
    } catch (e) {
      print('AirportPlaceService: Error fetching place details: $e');
    }

    return null;
  }

  Future<List<AirportPlaceResult>> _fetchPredictions({
    required String query,
    required String apiKey,
    required String language,
    String? countryRestriction,
  }) async {
    final queryParams = {
      'input': query,
      'types': 'airport',
      'language': language,
      'key': apiKey,
    };

    if (countryRestriction != null) {
      queryParams['components'] = 'country:$countryRestriction';
    }

    final uri = Uri.parse(_baseAutocompleteUrl).replace(queryParameters: queryParams);

    print('AirportPlaceService: Fetching predictions from: $uri');

    final response = await http.get(uri);

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final status = data['status'] as String?;

      if (status == 'OK' || status == 'ZERO_RESULTS') {
        final predictionsJson = data['predictions'] as List? ?? [];
        return predictionsJson
            .map((p) => AirportPlaceResult.fromJson(p as Map<String, dynamic>))
            .toList();
      } else {
        print('AirportPlaceService: API error status: $status');
        throw Exception('Places API error: $status');
      }
    } else {
      throw Exception('HTTP error: ${response.statusCode}');
    }
  }

  List<AirportPlaceResult> _filterAirportOnly(List<AirportPlaceResult> predictions) {
    return predictions.where((prediction) {
      return _isAirportPrediction(prediction);
    }).toList();
  }

  bool _isAirportPrediction(AirportPlaceResult prediction) {
    if (_hasAirportType(prediction.types)) {
      return true;
    }

    final descriptionLower = prediction.description.toLowerCase();
    final mainTextLower = prediction.structuredMainText?.toLowerCase() ?? '';
    final secondaryTextLower = prediction.structuredSecondaryText?.toLowerCase() ?? '';

    final combinedText = '$descriptionLower $mainTextLower $secondaryTextLower';

    for (final keyword in _airportKeywords) {
      if (combinedText.contains(keyword)) {
        return true;
      }
    }

    if (_hasAirportCode(prediction.description)) {
      return true;
    }

    return false;
  }

  bool _hasAirportType(List<String> types) {
    for (final type in types) {
      if (_airportTypeFilter.contains(type.toLowerCase())) {
        return true;
      }
    }
    return false;
  }

  bool _hasAirportCode(String text) {
    final airportCodePattern = RegExp(r'\b[A-Z]{3}\b');
    return airportCodePattern.hasMatch(text);
  }

  String _getApiKey() {
    return const String.fromEnvironment(
      'GOOGLE_PLACES_API_KEY',
      defaultValue: 'AIzaSyCVgRxsFUXudZRBOCtja3AjV85Gr8VSiTc',
    );
  }
}

final airportPlaceService = AirportPlaceService();
