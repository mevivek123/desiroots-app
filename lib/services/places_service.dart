import 'dart:convert';
import 'package:http/http.dart' as http;

class PlaceSuggestion {
  final String placeId;
  final String text;

  PlaceSuggestion({
    required this.placeId,
    required this.text,
  });

  factory PlaceSuggestion.fromJson(Map<String, dynamic> json) {
    return PlaceSuggestion(
      placeId: (json['place_id'] ?? '').toString(),
      text: (json['text'] ?? '').toString(),
    );
  }
}

class ResolvedAddress {
  final String formattedAddress;
  final String pincode;
  final String area;
  final String city;

  ResolvedAddress({
    required this.formattedAddress,
    required this.pincode,
    required this.area,
    required this.city,
  });

  factory ResolvedAddress.fromJson(Map<String, dynamic> json) {
    return ResolvedAddress(
      formattedAddress: (json['formatted_address'] ?? '').toString(),
      pincode: (json['pincode'] ?? '').toString(),
      area: (json['area'] ?? '').toString(),
      city: (json['city'] ?? 'Raipur').toString(),
    );
  }
}

class PlacesService {
  static const String _baseUrl = 'https://api.savirm.com/api/v1/places';

  Future<List<PlaceSuggestion>> autocomplete(String input) async {
    final trimmed = input.trim();
    if (trimmed.length < 3) return [];

    final res = await http
        .post(
          Uri.parse('$_baseUrl/autocomplete'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'input': trimmed}),
        )
        .timeout(const Duration(seconds: 12));

    if (res.statusCode != 200) {
      throw Exception('Autocomplete failed (${res.statusCode})');
    }

    final data = jsonDecode(res.body) as Map<String, dynamic>;
    final list = (data['suggestions'] as List<dynamic>? ?? []);
    return list
        .map((e) => PlaceSuggestion.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<ResolvedAddress> getPlaceDetails(String placeId) async {
    final res = await http
        .get(Uri.parse('$_baseUrl/${Uri.encodeComponent(placeId)}'))
        .timeout(const Duration(seconds: 12));

    if (res.statusCode != 200) {
      throw Exception('Place lookup failed (${res.statusCode})');
    }

    return ResolvedAddress.fromJson(
      jsonDecode(res.body) as Map<String, dynamic>,
    );
  }

  Future<ResolvedAddress> reverseGeocode({
    required double lat,
    required double lon,
  }) async {
    final uri = Uri.parse('$_baseUrl/reverse').replace(
      queryParameters: {
        'lat': lat.toString(),
        'lon': lon.toString(),
      },
    );

    final res = await http.get(uri).timeout(const Duration(seconds: 12));
    if (res.statusCode != 200) {
      throw Exception('Reverse geocode failed (${res.statusCode})');
    }

    return ResolvedAddress.fromJson(
      jsonDecode(res.body) as Map<String, dynamic>,
    );
  }
}
