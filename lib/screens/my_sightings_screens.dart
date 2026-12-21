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

  void _reload() => setState(() => _future = SightingDb.instance.getAll());

  // Pencil: opens the entry screen (edit notes, delete)
  Future<void> _open(Sighting s) async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => SightingEntryScreen(sighting: s)),
    );
    if (changed == true) _reload();
  }

  // Bin: confirm, then delete
  Future<void> _delete(Sighting s) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete sighting?'),
        content: Text('Remove your ${s.speciesName} sighting? This cannot be undone.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Delete')),
        ],
      ),
    );
    if (ok != true) return;
    await SightingDb.instance.delete(s.id!);
    if (!mounted) return;
    _reload();
  }

  Widget _thumb(Sighting s) {
    final green = Theme.of(context).colorScheme.primary;
    final fallback = CircleAvatar(
      radius: 22,
      backgroundColor: green,
      child: Icon(s.type == 'plant' ? Icons.eco : Icons.pets,
          color: Colors.white),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: Image.file(
        File(s.photoPath),
        width: 44,
        height: 44,
        fit: BoxFit.cover,
        errorBuilder: (c, e, st) => fallback,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Sightings')),
      body: FutureBuilder<List<Sighting>>(
        future: _future,
        builder: (context, snap) {
          if (snap.hasError) {
            return const Center(child: Text('Could not load your sightings'));
          }
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final items = snap.data!;
          if (items.isEmpty) {
            return const Center(
                child: Text('No sightings yet. Log your first one!'));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: items.length,
            itemBuilder: (_, i) {
              final s = items[i];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: _thumb(s),
                  title: Text(s.speciesName,
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text(
                    '${formatDate(s.date.toLocal())}'
                    '${s.notes.isEmpty ? '' : '\n${s.notes}'}',
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                  isThreeLine: s.notes.isNotEmpty,
                  onTap: () => _open(s),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit),
                        onPressed: () => _open(s),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Color(0xFFB3261E)),
                        onPressed: () => _delete(s),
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