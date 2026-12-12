
import 'package:material_ui/material_ui.dart';
import 'screens/log_sighting_screen.dart';
import 'services/points_service.dart';
import 'theme.dart';
import 'species.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  HomeStats? _stats;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final s = await PointsService.load();
    if (!mounted) return;
    setState(() => _stats = s);
  }

  @override
  Widget build(BuildContext context) {
    final stats = _stats;

    if (stats == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final int points = stats.points;
    final int animalsCollected = stats.animals;
    final int plantsCollected = stats.plants;
    final int totalSpecies = Species.samples.length;
    final int collected = stats.speciesFound;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Greeting
        Text(
          'Hi, Explorer!',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 4),
        Text(
          'What will you discover today?',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 16),

        // Progress card
        Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Your progress',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    Text(
                      '$points pts',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                LinearProgressIndicator(
                  value: totalSpecies == 0
                      ? 0
                      : (collected / totalSpecies).clamp(0.0, 1.0),
                  minHeight: 10,
                  color: AppColors.primary,
                  backgroundColor: AppColors.secondary,
                  borderRadius: BorderRadius.circular(8),
                ),
                const SizedBox(height: 8),
                Text(
                  '$collected / $totalSpecies species discovered',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Icon(Icons.pets, color: AppColors.accent),
                    const SizedBox(width: 6),
                    Text('Animals $animalsCollected'),
                    const SizedBox(width: 24),
                    const Icon(Icons.eco, color: AppColors.accent),
                    const SizedBox(width: 6),
                    Text('Plants $plantsCollected'),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Main action button
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () async {
              await Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const LogSightingScreen(),
                ),
              );
              _load();
            },
            icon: const Icon(Icons.add_a_photo),
            label: const Text('Log a Sighting'),
          ),
        ),
        const SizedBox(height: 24),

        // Recently discovered
        Text(
          'Recently discovered',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 8),
        stats.recent.isEmpty
            ? const Text('Nothing yet. Log your first sighting!')
            : SizedBox(
                height: 150,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: stats.recent.length,
                  itemBuilder: (BuildContext context, int index) {
                    return buildSpeciesCard(stats.recent[index]);
                  },
                ),
              ),
        const SizedBox(height: 16),

        // Featured species
        Text(
          'Featured species',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 8),
        buildFeaturedCard(Species.samples[0]),
      ],
    );
  }

  // A small card for one species
  Widget buildSpeciesCard(Species species) {
    return SizedBox(
      width: 120,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: AppColors.secondary,
                child: Icon(
                  species.category == 'Animal'
                      ? Icons.pets
                      : Icons.eco,
                  color: AppColors.textMain,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                species.commonName,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // A bigger card for the featured species
  Widget buildFeaturedCard(Species species) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            // Photo placeholder
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppColors.secondary,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                species.category == 'Animal'
                    ? Icons.pets
                    : Icons.eco,
                size: 40,
                color: AppColors.textMain,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    species.commonName,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textMain,
                    ),
                  ),
                  Text(
                    species.scientificName,
                    style: const TextStyle(
                      fontSize: 13,
                      fontStyle: FontStyle.italic,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.secondary,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      species.category,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textMain,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
