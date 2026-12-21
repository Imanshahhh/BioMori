
import 'dart:io';
import 'package:material_ui/material_ui.dart';
import '../data/sighting.dart';
import '../data/sighting_db.dart';
import '../species.dart';
import '../theme.dart';
import 'sighting_entry_screen.dart';
import '../services/points_service.dart';

class SightingDetailScreen extends StatefulWidget {
  final Species species;

  const SightingDetailScreen({super.key, required this.species});

  @override
  State<SightingDetailScreen> createState() =>
      _SightingDetailScreenState();
}

class _SightingDetailScreenState extends State<SightingDetailScreen> {
  List<Sighting> _mySightings = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSightings();
  }

  Future<void> _loadSightings() async {
    final all = await SightingDb.instance.getAll();
    List<Sighting> mine = [];

    for (Sighting s in all) {
      if (s.speciesName == widget.species.commonName) {
        mine.add(s);
      }
    }

    if (!mounted) return;

    setState(() {
      _mySightings = mine;
      _isLoading = false;
    });
  }

  String getDateText(DateTime d) {
    List<String> months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];

    int hour12 = d.hour % 12 == 0 ? 12 : d.hour % 12;
    String minute = d.minute.toString().padLeft(2, '0');
    String ampm = d.hour >= 12 ? 'PM' : 'AM';

    return '${d.day} ${months[d.month - 1]} ${d.year}, $hour12:$minute $ampm';
  }

  @override
  Widget build(BuildContext context) {
    final Species species = widget.species;

    return Scaffold(
      appBar: AppBar(title: Text(species.commonName)),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Photo
                buildPhoto(),
                const SizedBox(height: 16),

                // Names
                Text(
                  species.commonName,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                if (species.scientificName.isNotEmpty)
                  Text(
                    species.scientificName,
                    style: const TextStyle(
                      fontSize: 15,
                      fontStyle: FontStyle.italic,
                      color: AppColors.textSecondary,
                    ),
                  ),
                const SizedBox(height: 12),

                // Chips: category and conservation status
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    buildTag(species.category, AppColors.secondary),
                    if (species.conservationStatus != 'To be verified' &&
                        species.id != 0)
                      buildTag(
                        species.conservationStatus,
                        const Color(0xFFEFE3D6),
                      ),
                  ],
                ),
                const SizedBox(height: 20),

                // About
                if (species.description.isNotEmpty) ...[
                  Text(
                    'About',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    species.description,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 16),
                ],

                // Habitat
                if (species.habitat.isNotEmpty) ...[
                  Text(
                    'Habitat',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    species.habitat,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 16),
                ],

                // Did you know?
                if (species.fact.isNotEmpty) ...[
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.secondary,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.lightbulb_outline,
                          color: AppColors.textMain,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Did you know?',
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textMain,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                species.fact,
                                style: const TextStyle(
                                  color: AppColors.textMain,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                ],

                // Your sighting
                Text(
                  'Your sighting',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                buildSightingInfo(),

                // All sightings
                if (_mySightings.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  Text(
                    'All sightings (${_mySightings.length})',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  buildSightingList(),
                ],
              ],
            ),
    );
  }

  Widget buildPhoto() {
    final Widget placeholder = Container(
      color: AppColors.secondary,
      child: Center(
        child: Icon(
          widget.species.category == 'Animal' ? Icons.pets : Icons.eco,
          size: 64,
          color: AppColors.textMain,
        ),
      ),
    );

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: AspectRatio(
        aspectRatio: 4 / 3,
        child: _mySightings.isEmpty
            ? placeholder
            : GestureDetector(
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => Scaffold(
                      backgroundColor: Colors.black,
                      appBar: AppBar(),
                      body: Center(
                        child: InteractiveViewer(
                          child: Image.file(
                            File(_mySightings.first.photoPath),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                child: Image.file(
                  File(_mySightings.first.photoPath),
                  fit: BoxFit.cover,
                  alignment: Alignment.topCenter,
                  errorBuilder: (context, error, stackTrace) => placeholder,
                ),
              ),
      ),
    );
  }

  Widget buildTag(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: AppColors.textMain,
        ),
      ),
    );
  }

  // One row per sighting; tap to edit or delete
  Widget buildSightingList() {
    return Card(
      margin: EdgeInsets.zero,
      child: Column(
        children: [
          for (final Sighting s in _mySightings)
            ListTile(
              leading: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.file(
                  File(s.photoPath),
                  width: 48,
                  height: 48,
                  fit: BoxFit.cover,
                  errorBuilder: (c, e, st) =>
                      const Icon(Icons.image_not_supported),
                ),
              ),
              title: Text(getDateText(s.date)),
              subtitle: Text(
                s.notes.isEmpty ? 'No notes' : s.notes,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () async {
                final changed = await Navigator.of(context).push<bool>(
                  MaterialPageRoute(
                    builder: (_) => SightingEntryScreen(sighting: s),
                  ),
                );
                if (changed == true) _loadSightings();
              },
            ),
        ],
      ),
    );
  }

  // Date, location, notes and points of this species
  Widget buildSightingInfo() {
    if (_mySightings.isEmpty) {
      return const Text('No sighting saved yet.');
    }

    final Sighting latest = _mySightings.first;
    final int count = _mySightings.length;
    final int points =
        PointsService.speciesPoints(widget.species.commonName, count);

    return Card(
      margin: EdgeInsets.zero,
      child: Column(
        children: [
          ListTile(
            leading: const Icon(
              Icons.access_time,
              color: AppColors.primary,
            ),
            title: Text(getDateText(latest.date)),
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(
              Icons.location_on,
              color: AppColors.primary,
            ),
            title: Text(
              latest.latitude == null || latest.longitude == null
                  ? 'No location saved'
                  : '${latest.latitude!.toStringAsFixed(5)}, ${latest.longitude!.toStringAsFixed(5)}',
            ),
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(
              Icons.notes,
              color: AppColors.primary,
            ),
            title: Text(
              latest.notes.isEmpty ? 'No notes' : latest.notes,
            ),
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(
              Icons.emoji_events,
              color: AppColors.accent,
            ),
            title: const Text('Points earned'),
            subtitle: Text(
              count == 1 ? 'Seen 1 time' : 'Seen $count times',
            ),
            trailing: Text(
              '+$points',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
