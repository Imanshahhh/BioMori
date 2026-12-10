import 'dart:io';
import 'package:material_ui/material_ui.dart';
import '../data/sighting.dart';
import '../data/sighting_db.dart';
import 'log_sighting_screen.dart';

class SightingsListScreen extends StatefulWidget {
  const SightingsListScreen({super.key});

  @override
  State<SightingsListScreen> createState() => _SightingsListScreenState();
}

class _SightingsListScreenState extends State<SightingsListScreen> {
  late Future<List<Sighting>> _future = SightingDb.instance.getAll();

  void _reload() => setState(() => _future = SightingDb.instance.getAll());

  Future<void> _openLog() async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const LogSightingScreen()),
    );
    _reload();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sightings')),
      floatingActionButton: FloatingActionButton(
        onPressed: _openLog,
        child: const Icon(Icons.add),
      ),
      body: FutureBuilder<List<Sighting>>(
        future: _future,
        builder: (context, snap) {
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final items = snap.data!;
          if (items.isEmpty) {
            return const Center(child: Text('No sightings yet'));
          }
          return ListView.builder(
            itemCount: items.length,
            itemBuilder: (_, i) {
              final s = items[i];
              return ListTile(
                leading: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.file(File(s.photoPath),
                      width: 56, height: 56, fit: BoxFit.cover),
                ),
                title: Text(s.speciesName),
                subtitle: Text(
                    '${s.type} • ${s.date.toLocal().toString().substring(0, 16)}'),
              );
            },
          );
        },
      ),
    );
  }
}