import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../data/sighting.dart';
import '../data/sighting_db.dart';
import '../utils/date_text.dart';
import 'sighting_entry_screen.dart';

class MySightingsScreen extends StatefulWidget {
  const MySightingsScreen({super.key});

  @override
  State<MySightingsScreen> createState() => _MySightingsScreenState();
}

class _MySightingsScreenState extends State<MySightingsScreen> {
  late Future<List<Sighting>> _future = SightingDb.instance.getAll();

  void _reload() {
    setState(() {
      _future = SightingDb.instance.getAll();
    });
  }

  // Opens the entry screen to edit or manage a sighting.
  Future<void> _open(Sighting sighting) async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => SightingEntryScreen(sighting: sighting),
      ),
    );

    if (changed == true) {
      _reload();
    }
  }

  // Confirms and deletes a sighting.
  Future<void> _delete(Sighting sighting) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete sighting?'),
        content: Text(
          'Remove your ${sighting.speciesName} sighting? '
          'This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    await SightingDb.instance.delete(sighting.id!);

    if (!mounted) return;

    _reload();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Sighting deleted successfully!'),
      ),
    );
  }

  // Displays the sighting photo or a fallback icon.
  Widget _thumb(Sighting sighting) {
    final primaryColor = Theme.of(context).colorScheme.primary;

    final fallback = CircleAvatar(
      radius: 22,
      backgroundColor: primaryColor,
      child: Icon(
        sighting.type == 'plant' ? Icons.eco : Icons.pets,
        color: Colors.white,
      ),
    );

    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: Image.file(
        File(sighting.photoPath),
        width: 44,
        height: 44,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => fallback,
      ),
    );
  }

  // Empty state for users with no recorded sightings.
  Widget _emptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.nature_outlined,
              size: 64,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 16),
            const Text(
              'Your nature diary is empty',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Start documenting the animals and plants '
              'you encounter around you.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Sightings'),
      ),
      body: FutureBuilder<List<Sighting>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(
              child: Text('Could not load your sightings'),
            );
          }

          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          final items = snapshot.data!;

          if (items.isEmpty) {
            return _emptyState();
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final sighting = items[index];

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: _thumb(sighting),
                  title: Text(
                    sighting.speciesName,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  subtitle: Text(
                    '${formatDate(sighting.date.toLocal())}'
                    '${sighting.notes.isEmpty ? '' : '\n${sighting.notes}'}',
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                  isThreeLine: sighting.notes.isNotEmpty,
                  onTap: () => _open(sighting),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: 'Edit sighting',
                        icon: const Icon(Icons.edit),
                        onPressed: () => _open(sighting),
                      ),
                      IconButton(
                        tooltip: 'Delete sighting',
                        icon: const Icon(
                          Icons.delete,
                          color: Color(0xFFB3261E),
                        ),
                        onPressed: () => _delete(sighting),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
