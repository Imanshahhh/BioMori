
import 'package:material_ui/material_ui.dart';
import '../data/sighting_db.dart';
import '../species.dart';

class BadgeInfo {
  final String label;
  final String hint;
  final IconData icon;
  final bool earned;

  BadgeInfo(this.label, this.hint, this.icon, this.earned);
}

class BadgeService {
  static Future<List<BadgeInfo>> load() async {
    final all = await SightingDb.instance.getAll();

    final Set<String> species = {};
    final Set<String> plants = {};
    final Set<String> places = {};

    for (final s in all) {
      species.add(s.speciesName);

      if (s.type == 'plant') {
        plants.add(s.speciesName);
      }

      if (s.place != null && s.place!.isNotEmpty) {
        places.add(s.place!);
      }
    }

    bool rare = false;
    bool critical = false;

    for (final name in species) {
      for (final sp in Species.samples) {
        if (sp.commonName != name) continue;

        if (sp.localRarity == 'Rare') rare = true;
        if (sp.conservationStatus == 'Critically Endangered') {
          critical = true;
        }
      }
    }

    return [
      BadgeInfo(
        'First sighting',
        'Log your first sighting',
        Icons.camera_alt,
        species.isNotEmpty,
      ),
      BadgeInfo(
        '5 species',
        'Find 5 different species',
        Icons.emoji_nature,
        species.length >= 5,
      ),
      BadgeInfo(
        'Collector',
        'Find 10 different species',
        Icons.collections,
        species.length >= 10,
      ),
      BadgeInfo(
        'Plant lover',
        'Find 3 different plants',
        Icons.local_florist,
        plants.length >= 3,
      ),
      BadgeInfo(
        'Rare find',
        'Spot a rare species',
        Icons.diamond,
        rare,
      ),
      BadgeInfo(
        'Guardian',
        'Spot a critically endangered species',
        Icons.shield,
        critical,
      ),
      BadgeInfo(
        'Explorer',
        'Log sightings in 3 different places',
        Icons.explore,
        places.length >= 3,
      ),

      // New badges
      BadgeInfo(
        'Nature Enthusiast',
        'Log 20 sightings',
        Icons.forest,
        all.length >= 20,
      ),
      BadgeInfo(
        'Biodiversity Explorer',
        'Discover 15 different species',
        Icons.public,
        species.length >= 15,
      ),
    ];
  }
}
