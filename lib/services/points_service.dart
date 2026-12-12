import '../data/sighting_db.dart';
import '../species.dart';

class HomeStats {
  final int points;
  final int animals;
  final int plants;
  final int speciesFound;
  final List<Species> recent;
  HomeStats(this.points, this.animals, this.plants, this.speciesFound,
      this.recent);
}

class PointsService {
  // Same rule as the Log screen: 50 for a new species, 5 for each repeat
  static Future<HomeStats> load() async {
    final all = await SightingDb.instance.getAll(); // newest first
    final Map<String, int> counts = {};
    final Map<String, String> types = {};
    final List<String> order = [];
    for (final s in all) {
      if (!counts.containsKey(s.speciesName)) order.add(s.speciesName);
      counts[s.speciesName] = (counts[s.speciesName] ?? 0) + 1;
      types[s.speciesName] = s.type;
    }
    int points = 0, animals = 0, plants = 0;
    counts.forEach((name, n) {
      points += 50 + 5 * (n - 1);
      if (types[name] == 'plant') {
        plants++;
      } else {
        animals++;
      }
    });
    final List<Species> recent = [];
    for (final name in order) {
      for (final sp in Species.samples) {
        if (sp.commonName == name) recent.add(sp);
      }
    }
    final int seedFound = recent.length;
    return HomeStats(points, animals, plants, seedFound, recent);
  }
}