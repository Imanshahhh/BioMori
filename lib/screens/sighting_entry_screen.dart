import 'dart:io';
import 'package:material_ui/material_ui.dart';
import '../data/sighting.dart';
import '../data/sighting_db.dart';
import '../utils/date_text.dart';
import '../theme.dart';

class SightingEntryScreen extends StatefulWidget {
  final Sighting sighting;

  const SightingEntryScreen({super.key, required this.sighting});

  @override
  State<SightingEntryScreen> createState() =>
      _SightingEntryScreenState();
}

class _SightingEntryScreenState extends State<SightingEntryScreen> {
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

    await SightingDb.instance.delete(_s.id!);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Sighting deleted successfully!'),
      ),
    );

    Navigator.of(context).pop(true);
  }

  Future<void> _edit() async {
    final notesCtrl = TextEditingController(text: _s.notes);

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit notes'),
        content: TextField(
          controller: notesCtrl,
          maxLines: 4,
          decoration: const InputDecoration(
            labelText: 'Notes',
            border: OutlineInputBorder(),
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
    );

    if (saved != true) return;

    final updated = Sighting(
      id: _s.id,
      speciesName: _s.speciesName,
      scientificName: _s.scientificName,
      type: _s.type,
      photoPath: _s.photoPath,
      latitude: _s.latitude,
      longitude: _s.longitude,
      place: _s.place,
      notes: notesCtrl.text.trim(),
      date: _s.date,
    );

    await SightingDb.instance.update(updated);

    if (!mounted) return;

    setState(() {
      _s = updated;
      _changed = true;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Sighting updated successfully!'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          Navigator.of(context).pop(_changed);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Sighting'),
          actions: [
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: _edit,
            ),
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: _delete,
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Photo preview with fullscreen zoom
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: AspectRatio(
                aspectRatio: 4 / 3,
                child: GestureDetector(
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => Scaffold(
                        backgroundColor: Colors.black,
                        appBar: AppBar(),
                        body: Center(
                          child: InteractiveViewer(
                            child: Image.file(File(_s.photoPath)),
                          ),
                        ),
                      ),
                    ),
                  ),
                  child: Image.file(
                    File(_s.photoPath),
                    fit: BoxFit.cover,
                    alignment: Alignment.topCenter,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Species name and category
            Text(
              _s.speciesName,
              style: text.headlineMedium,
            ),

            const SizedBox(height: 8),

            Align(
              alignment: Alignment.centerLeft,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: AppColors.secondary,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  _s.type == 'plant' ? 'Plant' : 'Animal',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textMain,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 8),

            // Date
            ListTile(
              leading: const Icon(Icons.schedule),
              title: Text(formatDate(_s.date.toLocal())),
            ),

            // Location
            ListTile(
              leading: const Icon(Icons.location_on),
              title: Text(
                _s.latitude == null
                    ? 'Location unavailable'
                    : _s.place ??
                        '${_s.latitude!.toStringAsFixed(5)}, ${_s.longitude!.toStringAsFixed(5)}',
              ),
              subtitle: (_s.latitude != null && _s.place != null)
                  ? Text(
                      '${_s.latitude!.toStringAsFixed(5)}, ${_s.longitude!.toStringAsFixed(5)}',
                    )
                  : null,
            ),

            // Notes
            ListTile(
              leading: const Icon(Icons.notes),
              title: Text(
                _s.notes.isEmpty ? 'No notes' : _s.notes,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
