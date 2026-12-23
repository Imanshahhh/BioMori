import 'package:material_ui/material_ui.dart';

import '../data/sighting_db.dart';
import '../services/auth_service.dart';
import 'admin_sightings_screen.dart';
import 'map_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  final VoidCallback onLogout;
  const AdminDashboardScreen({super.key, required this.onLogout});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  int _users = 0;
  int _sightings = 0;
  int _species = 0;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    int u = 0, s = 0, sp = 0;
    try {
      u = await SightingDb.instance.countUsers();
      s = await SightingDb.instance.countAllSightings();
      sp = await SightingDb.instance.countDistinctSpecies();
    } catch (e) {
      debugPrint('Admin load failed: $e');
    }
    if (!mounted) return;
    setState(() {
      _users = u;
      _sightings = s;
      _species = sp;
      _loading = false;
    });
  }

  Widget _stat(IconData icon, String value, String label) {
    final green = Theme.of(context).colorScheme.primary;
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            children: [
              Icon(icon, color: green),
              const SizedBox(height: 8),
              Text(
                value,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: green,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'Admin dashboard',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 4),
        Text(
          'Signed in as @${AuthService.current?.username ?? ''}',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            _stat(Icons.people, '$_users', 'Users'),
            _stat(Icons.visibility, '$_sightings', 'Total sightings'),
            _stat(Icons.eco, '$_species', 'Different species'),
          ],
        ),
        const SizedBox(height: 16),
        ElevatedButton.icon(
          onPressed: () async {
            await Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const AdminSightingsScreen()),
            );
            _load();
          },
          icon: const Icon(Icons.list_alt),
          label: const Text('View, update and delete all sightings'),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => Scaffold(
                  appBar: AppBar(title: const Text('All sightings map')),
                  body: const MapScreen(showAll: true),
                ),
              ),
            );
          },
          icon: const Icon(Icons.map),
          label: const Text('Map of all sightings'),
        ),
        const SizedBox(height: 24),
        OutlinedButton.icon(
          onPressed: widget.onLogout,
          icon: const Icon(Icons.logout),
          label: const Text('Logout'),
        ),
      ],
    );
  }
}
