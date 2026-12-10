import 'dart:io';
import 'package:material_ui/material_ui.dart';
import '../data/sighting.dart';
import '../data/sighting_db.dart';

class SightingDetailScreen extends StatefulWidget {
  final Sighting sighting;
  const SightingDetailScreen({super.key, required this.sighting});

  @override
  State<SightingDetailScreen> createState() => _SightingDetailScreenState();
}

class _SightingDetailScreenState extends State<SightingDetailScreen> {
  late Sighting _s = widget.sighting;
  bool _changed = false;

  Future<void> _delete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete sighting?'),
        content: const Text('This cannot be undone.'),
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
    await SightingDb.instance.delete(_s.id!);
    if (!mounted) return;
    Navigator.of(context).pop(true);
  }

  Future<void> _edit() async {
    final nameCtrl = TextEditingController(text: _s.speciesName);
    final notesCtrl = TextEditingController(text: _s.notes);
    String type = _s.type;

    final saved = await showDialog<bool>(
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
                  decoration: const InputDecoration(
                    labelText: 'Species name',
                    border: OutlineInputBorder(),
                  ),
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
                  decoration: const InputDecoration(
                    labelText: 'Notes',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Cancel')),
            TextButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Save')),
          ],
        ),
      ),
    );

    final name = nameCtrl.text.trim();
    if (saved != true || name.isEmpty) return;

    final updated = Sighting(
      id: _s.id,
      speciesName: name,
      type: type,
      photoPath: _s.photoPath,
      latitude: _s.latitude,
      longitude: _s.longitude,
      notes: notesCtrl.text.trim(),
      date: _s.date,
    );
    await SightingDb.instance.update(updated);
    if (!mounted) return;
    setState(() {
      _s = updated;
      _changed = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) Navigator.of(context).pop(_changed);
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Sighting'),
          actions: [
            IconButton(icon: const Icon(Icons.edit), onPressed: _edit),
            IconButton(icon: const Icon(Icons.delete), onPressed: _delete),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.file(File(_s.photoPath),
                  height: 260, fit: BoxFit.cover),
            ),
            const SizedBox(height: 16),
            Text(_s.speciesName, style: text.headlineSmall),
            const SizedBox(height: 8),
            Chip(label: Text(_s.type)),
            const SizedBox(height: 8),
            ListTile(
              leading: const Icon(Icons.schedule),
              title: Text(_s.date.toLocal().toString().substring(0, 16)),
            ),
            ListTile(
              leading: const Icon(Icons.location_on),
              title: Text(_s.latitude == null
                  ? 'Location unavailable'
                  : '${_s.latitude!.toStringAsFixed(5)}, ${_s.longitude!.toStringAsFixed(5)}'),
            ),
            ListTile(
              leading: const Icon(Icons.notes),
              title: Text(_s.notes.isEmpty ? 'No notes' : _s.notes),
            ),
          ],
        ),
      ),
    );
  }
}