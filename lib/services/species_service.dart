
import 'dart:convert';
import 'package:http/http.dart' as http;

class SpeciesResult {
  final String scientificName;
  final String? commonName;
  final String type; // 'animal' or 'plant'
  final String? photoUrl;

  SpeciesResult({
    required this.scientificName,
    this.commonName,
    required this.type,
    this.photoUrl,
  });

  String get label => commonName ?? scientificName;
}

class SpeciesService {
  SpeciesService._();
  static final SpeciesService instance = SpeciesService._();

  /// Returns [] on any failure (offline, timeout, bad response).
  Future<List<SpeciesResult>> search(String query) async {
    if (query.trim().length < 2) return [];

    try {
      final uri = Uri.https('api.inaturalist.org', '/v1/taxa/autocomplete', {
        'q': query.trim(),
        'per_page': '8',
        'rank': 'species',
      });

      final res = await http.get(uri).timeout(const Duration(seconds: 6));

      if (res.statusCode != 200) return [];

      final data = jsonDecode(res.body) as Map<String, dynamic>;
      final results = (data['results'] as List?) ?? [];

      return results.map<SpeciesResult>((r) {
        final photo = r['default_photo'] as Map<String, dynamic>?;

        return SpeciesResult(
          scientificName: (r['name'] ?? '') as String,
          commonName: r['preferred_common_name'] as String?,
          type: r['iconic_taxon_name'] == 'Plantae' ? 'plant' : 'animal',
          photoUrl: photo?['square_url'] as String?,
        );
      }).toList();
    } catch (_) {
      return [];
    }
  }
}
