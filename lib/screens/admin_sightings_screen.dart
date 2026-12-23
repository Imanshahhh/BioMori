import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../data/sighting.dart';
import '../data/sighting_db.dart';
import '../utils/date_text.dart';

const Color _errorRed = Color(0xFFB3261E);

class AdminSightingsScreen extends StatefulWidget {
  const AdminSightingsScreen({super.key});

  @override
  State<AdminSightingsScreen> createState() => _AdminSightingsScreenState();
}

class _AdminSightingsScreenState extends State<AdminSightingsScreen> {
  late Future<List<Map<String, Object?>>> _future = SightingDb.instance
      .getEverythingWithOwner();

  void _reload() =>
      setState(() => _future = SightingDb.instance.getEverythingWithOwner());

  void _msg(String text, {bool error = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text), backgroundColor: error ? _errorRed : null),
    );
  }

  Future<void> _edit(Sighting s) async {
    final nameCtrl = TextEditingController(text: s.speciesName);
    final notesCtrl = TextEditingController(text: s.notes);
    String type = s.type;

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialog) => AlertDialog(
          title: const Text('Edit sighting'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'Species name'),
                ),
                const SizedBox(height: 12),
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: 'animal', label: Text('Animal')),
                    ButtonSegment(value: 'plant', label: Text('Plant')),
                  ],
                  selected: {type},
                  onSelectionChanged: (v) => setDialog(() => type = v.first),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: notesCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(labelText: 'Notes'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
    if (ok != true) return;

    final name = nameCtrl.text.trim();
    if (name.isEmpty) {
      _msg('Species name cannot be empty', error: true);
      return;
    }
    await SightingDb.instance.update(
      Sighting(
        id: s.id,
        speciesName: name,
        scientificName: name == s.speciesName ? s.scientificName : null,
        type: type,
        photoPath: s.photoPath,
        latitude: s.latitude,
        longitude: s.longitude,
        place: s.place,
        notes: notesCtrl.text.trim(),
        date: s.date,
      ),
    );
    if (!mounted) return;
    _msg('Sighting updated');
    _reload();
  }

  Future<void> _delete(Sighting s, String owner) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete sighting?'),
        content: Text(
          'Remove ${s.speciesName} logged by @$owner? '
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
    if (ok != true) return;
    await SightingDb.instance.delete(s.id!);
    if (!mounted) return;
    _msg('Sighting deleted');
    _reload();
  }

  Widget _thumb(Sighting s) {
    final fallback = CircleAvatar(
      radius: 22,
      backgroundColor: Theme.of(context).colorScheme.primary,
      child: Icon(
        s.type == 'plant' ? Icons.eco : Icons.pets,
        color: Colors.white,
      ),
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
      appBar: AppBar(title: const Text('All sightings')),
      body: FutureBuilder<List<Map<String, Object?>>>(
        future: _future,
        builder: (context, snap) {
          if (snap.hasError) {
            return const Center(child: Text('Could not load sightings'));
          }
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final rows = snap.data!;
          if (rows.isEmpty) {
            return const Center(child: Text('No sightings yet'));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: rows.length,
            itemBuilder: (_, i) {
              final r = rows[i];
              final s = Sighting.fromMap(r);
              final owner = (r['ownerName'] as String?) ?? 'guest';
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: _thumb(s),
                  title: Text(
                    s.speciesName,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    '@$owner · ${formatDate(s.date.toLocal())}'
                    '${s.notes.isEmpty ? '' : '\n${s.notes}'}',
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                  isThreeLine: s.notes.isNotEmpty,
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit),
                        onPressed: () => _edit(s),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: _errorRed),
                        onPressed: () => _delete(s, owner),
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
