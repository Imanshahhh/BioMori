
import 'package:material_ui/material_ui.dart';
import 'my_sightings_screens.dart';
import 'login_screen.dart';
import '../services/points_service.dart';
import '../services/session_service.dart';
import '../services/badge_service.dart';
import '../species.dart';

const Color _sage = Color(0xFFA8BFA3);
const Color _grey = Color(0xFF5F6B63);

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _loading = true;
  bool _loggedIn = false;
  String _name = 'Explorer';
  String _username = 'explorer';
  String _joined = '';
  HomeStats? _stats;
  List<BadgeInfo> _badges = [];

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    Session? s;
    HomeStats? stats;
    List<BadgeInfo> badges = [];

    try {
      s = await SessionService.current();
    } catch (e) {
      debugPrint('Session load failed: $e');
    }

    try {
      stats = await PointsService.load();
      badges = await BadgeService.load();
    } catch (e) {
      debugPrint('Stats load failed: $e');
    }

    if (!mounted) return;

    setState(() {
      if (s != null) {
        _loggedIn = true;
        _username = s.username;
        _name = s.name;
        _joined = s.joined;
      }

      _stats = stats;
      _badges = badges;
      _loading = false;
    });
  }

  Future<void> _login(String username) async {
    await SessionService.login(username);
    await _init();
  }

  Future<void> _logout() async {
    await SessionService.logout();

    if (!mounted) return;

    setState(() => _loggedIn = false);
  }

  void _editName() {
    final controller = TextEditingController(text: _name);

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Edit profile'),
          content: TextField(
            controller: controller,
            decoration: const InputDecoration(
              labelText: 'Display name',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                final newName = controller.text.trim();

                if (newName.isNotEmpty) {
                  await SessionService.saveName(newName);

                  if (!mounted) return;

                  setState(() {
                    _name = newName;
                  });
                }

                if (!dialogContext.mounted) return;

                Navigator.of(dialogContext).pop();
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  Widget buildStatCard(String value, String label) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            children: [
              Text(
                value,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: const TextStyle(color: _grey),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildBadge(
    IconData icon,
    String label,
    bool earned,
  ) {
    final green = Theme.of(context).colorScheme.primary;

    return SizedBox(
      width: 92,
      child: Column(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor:
                earned ? green : const Color(0xFFE3E6E1),
            child: Icon(
              icon,
              color: earned
                  ? Colors.white
                  : const Color(0xFF9AA39C),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: earned ? Colors.black87 : _grey,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (!_loggedIn) {
      return LoginScreen(onLogin: _login);
    }

    final stats = _stats ?? HomeStats(0, 0, 0, 0, []);

    final int points = stats.points;
    final int animals = stats.animals;
    final int plants = stats.plants;
    final int total = Species.samples.length;
    final int found = stats.speciesFound;

    final green = Theme.of(context).colorScheme.primary;

    final initial = _name.isEmpty
        ? '?'
        : _name[0].toUpperCase();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Column(
              children: [
                CircleAvatar(
                  radius: 44,
                  backgroundColor: green,
                  child: Text(
                    initial,
                    style: const TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  _name,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '@$_username · Joined $_joined',
                  style: const TextStyle(color: _grey),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          Row(
            children: [
              buildStatCard('$points', 'Points'),
              buildStatCard('$animals', 'Animals'),
              buildStatCard('$plants', 'Plants'),
            ],
          ),

          const SizedBox(height: 8),

          Text(
            'Collection  $found / $total',
            style: const TextStyle(
              fontWeight: FontWeight.w700,
            ),
          ),

          const SizedBox(height: 8),

          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: (found / total).clamp(0.0, 1.0),
              minHeight: 10,
              backgroundColor: _sage,
              color: green,
            ),
          ),

          const SizedBox(height: 20),

          Text(
            'Badges  ${_badges.where((b) => b.earned).length} / ${_badges.length}',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),

          const SizedBox(height: 12),

          Wrap(
            spacing: 8,
            runSpacing: 16,
            children: [
              for (final b in _badges)
                GestureDetector(
                  onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        b.earned
                            ? '${b.label}: earned!'
                            : '${b.label}: ${b.hint}',
                      ),
                    ),
                  ),
                  child: buildBadge(
                    b.icon,
                    b.label,
                    b.earned,
                  ),
                ),
            ],
          ),

          const SizedBox(height: 20),

          // My Sightings - refresh profile when returning.
          Card(
            child: ListTile(
              leading: Icon(
                Icons.list_alt,
                color: green,
              ),
              title: const Text('My Sightings'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () async {
                await Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const MySightingsScreen(),
                  ),
                );

                if (!mounted) return;

                await _init();
              },
            ),
          ),

          Card(
            child: ListTile(
              leading: Icon(
                Icons.edit,
                color: green,
              ),
              title: const Text('Edit profile'),
              trailing: const Icon(Icons.chevron_right),
              onTap: _editName,
            ),
          ),

          const SizedBox(height: 12),

          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _logout,
              icon: const Icon(Icons.logout),
              label: const Text('Logout'),
            ),
          ),
        ],
      ),
    );
  }
}
