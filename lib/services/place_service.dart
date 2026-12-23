import 'dart:convert';

import 'package:http/http.dart' as http;

class PlaceService {
  PlaceService._();
  static final PlaceService instance = PlaceService._();

  /// Returns a short place name, or null on any failure.
  Future<String?> nameFor(double lat, double lng) async {
    try {
      final uri = Uri.https('nominatim.openstreetmap.org', '/reverse', {
        'format': 'jsonv2',
        'lat': '$lat',
        'lon': '$lng',
        'zoom': '14',
      });

      final res = await http
          .get(
            uri,
            headers: {
              // Nominatim requires an identifying User-Agent
              'User-Agent': 'BioMori/1.0 (student project)',
            },
          )
          .timeout(const Duration(seconds: 6));

      if (res.statusCode != 200) return null;

      final data = jsonDecode(res.body) as Map<String, dynamic>;
      final a = (data['address'] as Map<String, dynamic>?) ?? {};

      final parts = [
        a['suburb'] ?? a['village'] ?? a['town'],
        a['city'] ?? a['state'],
      ].whereType<String>().toList();

      return parts.isEmpty ? data['display_name'] as String? : parts.join(', ');
    } catch (_) {
      return null;
    }
  }
}
