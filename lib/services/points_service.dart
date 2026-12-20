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
  // Rarity multiplier from the seed species' conservation status.
  // Species not in the seed list count as x1.
  static int multiplierFor(String speciesName) {
    for (final sp in Species.samples) {
      if (sp.commonName == speciesName) {
        switch (sp.conservationStatus) {
          case 'Critically Endangered':
            return 8;
          case 'Endangered':
            return 5;
          case 'Vulnerable':
            return 3;
          case 'Near Threatened':
            return 2;
          default:
            return 1;
        }
      }
    }
    return 1;
  }

  // Points for one new sighting: 50 if first time, 5 if a repeat, times rarity
  static int sightingPoints(String speciesName, bool isNew) =>
      (isNew ? 50 : 5) * multiplierFor(speciesName);

  // Total points for a species seen [count] times
  static int speciesPoints(String speciesName, int count) =>
      (50 + 5 * (count - 1)) * multiplierFor(speciesName);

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
      points += speciesPoints(name, n);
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
    return HomeStats(points, animals, plants, recent.length, recent);
  }
}