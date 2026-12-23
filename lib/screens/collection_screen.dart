
import 'package:material_ui/material_ui.dart';

import '../data/sighting.dart';
import '../data/sighting_db.dart';
import '../species.dart';
import '../theme.dart';
import 'sighting_detail_screen.dart';

class CollectionScreen extends StatefulWidget {
  const CollectionScreen({super.key});

  @override
  State<CollectionScreen> createState() => _CollectionScreenState();
}

class _CollectionScreenState extends State<CollectionScreen> {
  final TextEditingController _searchController =
      TextEditingController();

  String _searchText = '';
  String _selectedCategory = 'All';
  List<Sighting> _sightings = [];

  @override
  void initState() {
    super.initState();
    _loadSightings();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // Reads all saved sightings from the database.
  Future<void> _loadSightings() async {
    final data = await SightingDb.instance.getAll();

    if (!mounted) return;

    setState(() {
      _sightings = data;
    });
  }

  // A species is discovered if there is a saved sighting with its name.
  bool isDiscovered(Species species) {
    for (Sighting s in _sightings) {
      if (s.speciesName == species.commonName) {
        return true;
      }
    }

    return false;
  }

  // Returns seed species matching the search and category.
  // Discovered species appear first, newest discovery first.
  List<Species> getFilteredSpecies() {
    List<Species> result = [];

    for (Species s in Species.samples) {
      bool matchCategory =
          _selectedCategory == 'All' ||
          s.category == _selectedCategory;

      bool matchSearch =
          s.commonName.toLowerCase().contains(
                _searchText.toLowerCase(),
              );

      if (matchCategory && matchSearch) {
        result.add(s);
      }
    }

    // Discovered species first, newest find first.
    final Map<String, int> rank = {};

    for (int i = 0; i < _sightings.length; i++) {
      rank.putIfAbsent(_sightings[i].speciesName, () => i);
    }

    result.sort((a, b) {
      final ra = rank[a.commonName];
      final rb = rank[b.commonName];

      if (ra != null && rb != null) {
        return ra.compareTo(rb);
      }

      if (ra != null) return -1;
      if (rb != null) return 1;

      return a.id.compareTo(b.id);
    });

    return result;
  }

  // Species logged from iNaturalist (not in the 20 seed species).
  // Built from sightings, newest first, and filtered like the main grid.
  List<Species> getOtherSpecies() {
    final seedNames =
        Species.samples.map((e) => e.commonName).toSet();

    final Map<String, Species> found = {};

    for (final Sighting s in _sightings) {
      if (seedNames.contains(s.speciesName)) continue;
      if (found.containsKey(s.speciesName)) continue;

      found[s.speciesName] = Species(
        0,
        s.speciesName,
        s.scientificName ?? '',
        s.type == 'plant' ? 'Plant' : 'Animal',
        '',
        '',
        '',
        '',
        'Not Evaluated',
      );
    }

    return found.values.where((sp) {
      final matchCategory =
          _selectedCategory == 'All' ||
          sp.category == _selectedCategory;

      final matchSearch =
          sp.commonName.toLowerCase().contains(
                _searchText.toLowerCase(),
              );

      return matchCategory && matchSearch;
    }).toList();
  }

  // Counts only discovered seed species.
  int countDiscovered() {
    int count = 0;

    for (Species s in Species.samples) {
      if (isDiscovered(s)) {
        count++;
      }
    }

    return count;
  }

  @override
  Widget build(BuildContext context) {
    final List<Species> filtered = getFilteredSpecies();
    final List<Species> others = getOtherSpecies();

    final int discovered = countDiscovered();
    final int total = Species.samples.length;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Search box.
          TextField(
            controller: _searchController,
            onChanged: (value) {
              setState(() {
                _searchText = value;
              });
            },
            decoration: const InputDecoration(
              hintText: 'Search species...',
              prefixIcon: Icon(Icons.search),
            ),
          ),

          const SizedBox(height: 12),

          // Category chips.
          Row(
            children: [
              buildChip('All'),
              const SizedBox(width: 8),
              buildChip('Animal'),
              const SizedBox(width: 8),
              buildChip('Plant'),
            ],
          ),

          const SizedBox(height: 16),

          // Collection progress (seed species only).
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Your collection',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              Text(
                '$discovered / $total',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          LinearProgressIndicator(
            value: total == 0 ? 0 : discovered / total,
            minHeight: 10,
            color: AppColors.primary,
            backgroundColor: AppColors.secondary,
            borderRadius: BorderRadius.circular(8),
          ),

          const SizedBox(height: 8),

          // Seed species and other discoveries.
          Expanded(
            child: CustomScrollView(
              slivers: [
                // Empty state only when BOTH lists are empty.
                if (filtered.isEmpty && others.isEmpty)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: 40,
                      ),
                      child: Center(
                        child: Column(
                          children: [
                            Icon(
                              Icons.search_off,
                              size: 56,
                              color: Theme.of(context)
                                  .colorScheme
                                  .secondary,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              _searchText.isEmpty
                                  ? 'No species in this category'
                                  : 'No matching species found',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              'Try another search or category.',
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                else if (filtered.isNotEmpty)
                  SliverGrid(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.95,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (context, index) =>
                          buildSpeciesCard(filtered[index]),
                      childCount: filtered.length,
                    ),
                  ),

                // Other custom discoveries.
                if (others.isNotEmpty) ...[
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.only(
                        top: 16,
                        bottom: 8,
                      ),
                      child: Text(
                        'Other discoveries (${others.length})',
                        style:
                            Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                  ),

                  SliverGrid(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.95,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (context, index) =>
                          buildSpeciesCard(others[index]),
                      childCount: others.length,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  // One filter chip.
  Widget buildChip(String name) {
    final bool selected = _selectedCategory == name;

    return ChoiceChip(
      label: Text(name),
      selected: selected,
      selectedColor: AppColors.primary,
      labelStyle: TextStyle(
        color: selected ? Colors.white : AppColors.textMain,
        fontWeight: FontWeight.w700,
      ),
      onSelected: (bool value) {
        setState(() {
          _selectedCategory = name;
        });
      },
    );
  }

  // One card in the grid: discovered or not discovered yet.
  Widget buildSpeciesCard(Species species) {
    if (isDiscovered(species)) {
      return GestureDetector(
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => SightingDetailScreen(
                species: species,
              ),
            ),
          );
        },
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: AppColors.secondary,
                  child: Icon(
                    species.category == 'Animal'
                        ? Icons.pets
                        : Icons.eco,
                    size: 30,
                    color: AppColors.textMain,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  species.commonName,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  species.category,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ),
      );
    }

    // Not discovered yet: greyed-out card.
    return GestureDetector(
      onTap: () {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Not discovered yet'),
          ),
        );
      },
      child: Card(
        color: const Color(0xFFE9EBE4),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircleAvatar(
                radius: 30,
                backgroundColor: Color(0xFFD5D9CF),
                child: Icon(
                  Icons.lock_outline,
                  size: 28,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                '???',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Not discovered yet',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
