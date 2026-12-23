import 'dart:math' as math;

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
  List<Species> _dailySpecies = [];

  final List<Map<String, Object>> _natureTips = [
    {
      'title': 'Observe from a distance',
      'description': 'Watch wildlife without getting too close. Give animals space to behave naturally.',
      'icon': Icons.visibility,
    },
    {
      'title': 'Never feed wild animals',
      'description': 'Human food can harm wildlife and change their natural feeding habits.',
      'icon': Icons.no_food,
    },
    {
      'title': 'Protect plant life',
      'description': 'Avoid picking wildflowers or removing plants from their natural habitats.',
      'icon': Icons.local_florist,
    },
    {
      'title': 'Keep nature clean',
      'description': 'Always bring your rubbish home and never leave litter in natural areas.',
      'icon': Icons.delete_outline,
    },
    {
      'title': 'Take photos responsibly',
      'description': 'Capture wildlife through photography without touching or disturbing it.',
      'icon': Icons.camera_alt_outlined,
    },
    {
      'title': 'Listen to the birds',
      'description':
          'Bird calls can help you notice different species living nearby.',
      'icon': Icons.music_note,
    },
    {
      'title': 'Look up at the trees',
      'description': 'Some animals and birds spend most of their time high above the ground.',
      'icon': Icons.park,
    },
    {
      'title': 'Leave wildflowers growing',
      'description': 'Wildflowers provide food and shelter for butterflies, bees and other insects.',
      'icon': Icons.local_florist,
    },
    {
      'title': 'Respect fallen logs',
      'description': 'Fallen trees provide shelter for insects, fungi and other small creatures.',
      'icon': Icons.forest,
    },
    {
      'title': 'Grow native plants',
      'description': 'Native plants support local wildlife and help maintain healthy ecosystems.',
      'icon': Icons.eco,
    },
    {
      'title': 'Butterflies are pollinators',
      'description': 'Butterflies help transfer pollen between flowers while searching for nectar.',
      'icon': Icons.flutter_dash,
    },
    {
      'title': 'Protect the bees',
      'description':
          'Bees play an important role in pollinating many flowering plants.',
      'icon': Icons.bug_report,
    },
    {
      'title': 'Wetlands matter',
      'description': 'Wetlands provide food, shelter and breeding grounds for many species.',
      'icon': Icons.water,
    },
    {
      'title': 'Discover mangroves',
      'description': 'Mangrove forests protect coastlines and provide habitats for marine wildlife.',
      'icon': Icons.forest,
    },
    {
      'title': 'Forests support life',
      'description': 'Forests provide food, shelter and important resources for countless species.',
      'icon': Icons.park,
    },
    {
      'title': 'Explore after sunset',
      'description':
          'Some wildlife is nocturnal and becomes active during the night.',
      'icon': Icons.nightlight_round,
    },
    {
      'title': 'Record your discoveries',
      'description': 'Keeping a nature diary helps you remember and learn from your observations.',
      'icon': Icons.menu_book,
    },
    {
      'title': 'Avoid camera flash',
      'description':
          'Bright flashes may disturb sensitive wildlife, especially at night.',
      'icon': Icons.flash_off,
    },
    {
      'title': 'Wildlife belongs in the wild',
      'description':
          'Never capture or remove wild animals from their natural habitats.',
      'icon': Icons.pets,
    },
    {
      'title': 'Notice different bird calls',
      'description': 'Birds use different sounds to communicate, attract mates and warn others.',
      'icon': Icons.flutter_dash,
    },
    {
      'title': 'Support native flowers',
      'description': 'Native flowering plants provide food for local insects and other wildlife.',
      'icon': Icons.spa,
    },
    {
      'title': 'Small gardens matter',
      'description': 'Even a small garden can become a useful habitat for insects and birds.',
      'icon': Icons.yard,
    },
    {
      'title': 'Respect animal homes',
      'description': 'Avoid disturbing nests, burrows and other places where animals live.',
      'icon': Icons.home_outlined,
    },
    {
      'title': 'Reduce plastic waste',
      'description': 'Less plastic pollution means safer habitats for land and marine animals.',
      'icon': Icons.recycling,
    },
    {
      'title': 'Follow conservation signs',
      'description': 'Respect protected areas and follow rules designed to protect wildlife.',
      'icon': Icons.signpost,
    },
    {
      'title': 'Fungi help ecosystems',
      'description': 'Fungi break down dead organic matter and return nutrients to the soil.',
      'icon': Icons.grass,
    },
    {
      'title': 'Every species matters',
      'description':
          'Each species plays a role in keeping its ecosystem balanced.',
      'icon': Icons.public,
    },
    {
      'title': 'Notice the little creatures',
      'description': 'Insects and other small organisms are essential parts of biodiversity.',
      'icon': Icons.bug_report,
    },
    {
      'title': 'Share your discoveries',
      'description': 'Responsible wildlife observations can encourage others to appreciate nature.',
      'icon': Icons.share,
    },
    {
      'title': 'Make a difference',
      'description': 'Small everyday actions can help protect biodiversity for future generations.',
      'icon': Icons.volunteer_activism,
    },
  ];

  void _selectDailySpecies() {
    final now = DateTime.now();
    final seed = now.year * 10000 + now.month * 100 + now.day;

    final species = List<Species>.from(Species.samples);
    species.shuffle(math.Random(seed));

    _dailySpecies = species.take(3).toList();
  }

  @override
  void initState() {
    super.initState();
    _selectDailySpecies();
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
                  '$collected / $totalSpecies local species discovered',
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
                MaterialPageRoute(builder: (_) => const LogSightingScreen()),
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
                  itemBuilder: (context, index) {
                    return buildSpeciesCard(stats.recent[index]);
                  },
                ),
              ),
        const SizedBox(height: 24),

        // Today's Discoveries
        Text(
          "Today's Discoveries",
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 4),
        Text(
          'Three species worth looking out for in nature.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 150,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _dailySpecies.length,
            separatorBuilder: (context, index) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              return SizedBox(
                width: 280,
                child: buildFeaturedCard(_dailySpecies[index]),
              );
            },
          ),
        ),
        const SizedBox(height: 24),

        // Nature Tip of the Day
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Nature Tip of the Day',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            Text('Daily', style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
        const SizedBox(height: 10),
        buildNatureTipCard(),
        const SizedBox(height: 16),
      ],
    );
  }

  // Recently discovered species card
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
                  species.category == 'Animal' ? Icons.pets : Icons.eco,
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

  // Daily discovery species card
  Widget buildFeaturedCard(Species species) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.asset(
                species.imageUrl,
                width: 80,
                height: 80,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    width: 80,
                    height: 80,
                    color: AppColors.secondary,
                    child: const Icon(Icons.image_not_supported),
                  );
                },
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    species.commonName,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textMain,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    species.scientificName,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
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

  // Nature Tip of the Day card
  Widget buildNatureTipCard() {
    final today = DateTime.now();
    final startDate = DateTime(2026, 1, 1);

    final dayNumber = today.difference(startDate).inDays;
    final tipIndex = dayNumber % _natureTips.length;
    final tip = _natureTips[tipIndex];

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: AppColors.secondary,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                tip['icon'] as IconData,
                size: 28,
                color: AppColors.textMain,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'TIP ${(tipIndex + 1).toString().padLeft(2, '0')} OF 30',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primary,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    tip['title'] as String,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textMain,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    tip['description'] as String,
                    style: Theme.of(context).textTheme.bodyMedium,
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
