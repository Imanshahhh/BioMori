import 'package:material_ui/material_ui.dart';

const Color _errorRed = Color(0xFFB3261E);
const Color _grey = Color(0xFF5F6B63);

// One sample sighting (UI only, kept in memory)
class SampleSighting {
  final String name;
  final String type;
  final String date;
  String notes;

  SampleSighting(this.name, this.type, this.date, this.notes);
}

// Shared delete confirmation. Returns true if the user taps Delete.
Future<bool> showDeleteDialog(BuildContext context, String name) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        title: const Text('Delete sighting?'),
        content: Text('Your $name sighting will be removed. '
            'This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete',
                style: TextStyle(color: _errorRed)),
          ),
        ],
      );
    },
  );
  return result == true;
}

// ---------------------------------------------------------------
// My Sightings (list)
// ---------------------------------------------------------------
class MySightingsScreen extends StatefulWidget {
  const MySightingsScreen({super.key});

  @override
  State<MySightingsScreen> createState() => _MySightingsScreenState();
}

class _MySightingsScreenState extends State<MySightingsScreen> {
  final List<SampleSighting> _sightings = [
    SampleSighting('Long-tailed Macaque', 'Animal', '12 Dec 2026',
        'Seen near the park entrance'),
    SampleSighting('Oriental Magpie-Robin', 'Animal', '14 Dec 2026',
        'Singing on a fence'),
    SampleSighting('Hibiscus', 'Plant', '15 Dec 2026',
        'Red flowers beside the path'),
    SampleSighting('Common Myna', 'Animal', '18 Dec 2026',
        'Group of three near the cafe'),
  ];

  void _showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text)),
    );
  }

  Future<void> _openEdit(SampleSighting sighting) async {
    final result = await Navigator.of(context).push<Map<String, String>>(
      MaterialPageRoute(
        builder: (_) => EditSightingScreen(sighting: sighting),
      ),
    );
    if (result == null || !mounted) return;

    if (result['action'] == 'save') {
      setState(() {
        sighting.notes = result['notes'] ?? '';
      });
      _showMessage('Changes saved');
    } else if (result['action'] == 'delete') {
      setState(() {
        _sightings.remove(sighting);
      });
      _showMessage('Sighting deleted');
    }
  }

  Future<void> _delete(SampleSighting sighting) async {
    final confirmed = await showDeleteDialog(context, sighting.name);
    if (confirmed && mounted) {
      setState(() {
        _sightings.remove(sighting);
      });
      _showMessage('Sighting deleted');
    }
  }

  @override
  Widget build(BuildContext context) {
    final green = Theme.of(context).colorScheme.primary;

    return Scaffold(
      appBar: AppBar(title: const Text('My Sightings')),
      body: _sightings.isEmpty
          ? const Center(
              child: Text(
                'No sightings yet.\nLog your first one from Home!',
                textAlign: TextAlign.center,
                style: TextStyle(color: _grey, fontSize: 16),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _sightings.length,
              itemBuilder: (context, index) {
                final s = _sightings[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    isThreeLine: true,
                    leading: CircleAvatar(
                      backgroundColor: green,
                      child: Icon(
                        s.type == 'Animal' ? Icons.pets : Icons.local_florist,
                        color: Colors.white,
                      ),
                    ),
                    title: Text(s.name,
                        style:
                            const TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: Text('${s.date}\n${s.notes}'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: Icon(Icons.edit, color: green),
                          tooltip: 'Edit',
                          onPressed: () => _openEdit(s),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: _errorRed),
                          tooltip: 'Delete',
                          onPressed: () => _delete(s),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}

// ---------------------------------------------------------------
// Edit Sighting
// ---------------------------------------------------------------
class EditSightingScreen extends StatefulWidget {
  final SampleSighting sighting;

  const EditSightingScreen({super.key, required this.sighting});

  @override
  State<EditSightingScreen> createState() => _EditSightingScreenState();
}

class _EditSightingScreenState extends State<EditSightingScreen> {
  late final TextEditingController _notesController;

  @override
  void initState() {
    super.initState();
    _notesController = TextEditingController(text: widget.sighting.notes);
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _confirmDelete() async {
    final confirmed =
        await showDeleteDialog(context, widget.sighting.name);
    if (confirmed && mounted) {
      Navigator.of(context).pop({'action': 'delete'});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit sighting')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            TextFormField(
              initialValue: widget.sighting.name,
              readOnly: true,
              decoration: const InputDecoration(
                labelText: 'Species',
                prefixIcon: Icon(Icons.eco),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              initialValue: widget.sighting.date,
              readOnly: true,
              decoration: const InputDecoration(
                labelText: 'Date',
                prefixIcon: Icon(Icons.calendar_today),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _notesController,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Notes',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pop({
                    'action': 'save',
                    'notes': _notesController.text.trim(),
                  });
                },
                child: const Text('Save changes'),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _confirmDelete,
                icon: const Icon(Icons.delete, color: _errorRed),
                label: const Text('Delete sighting',
                    style: TextStyle(color: _errorRed)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}