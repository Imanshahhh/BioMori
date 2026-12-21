import 'package:material_ui/material_ui.dart';
import 'my_sightings_screens.dart';
import 'login_screen.dart';

const Color _sage = Color(0xFFA8BFA3);
const Color _grey = Color(0xFF5F6B63);

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _loggedIn = false;
  String _name = 'Explorer';
  String _username = 'explorer';

  // Sample numbers (UI only)
  final int points = 120;
  final int animals = 3;
  final int plants = 1;
  final int total = 20;

  void _login(String username) {
    setState(() {
      _loggedIn = true;
      _username = username;
      _name = username;
    });
  }

  void _logout() {
    setState(() {
      _loggedIn = false;
    });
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
            decoration: const InputDecoration(labelText: 'Display name'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                final newName = controller.text.trim();
                if (newName.isNotEmpty) {
                  setState(() {
                    _name = newName;
                  });
                }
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
              Text(label, style: const TextStyle(color: _grey)),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildBadge(IconData icon, String label, bool earned) {
    final green = Theme.of(context).colorScheme.primary;
    return Expanded(
      child: Column(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: earned ? green : const Color(0xFFE3E6E1),
            child: Icon(
              icon,
              color: earned ? Colors.white : const Color(0xFF9AA39C),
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
    if (!_loggedIn) {
      return LoginScreen(onLogin: _login);
    }

    final green = Theme.of(context).colorScheme.primary;
    final found = animals + plants;
    final initial = _name.isEmpty ? '?' : _name[0].toUpperCase();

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
                      fontSize: 22, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 4),
                Text('@$_username · Joined Dec 2026',
                    style: const TextStyle(color: _grey)),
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
          Text('Collection  $found / $total',
              style: const TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: found / total,
              minHeight: 10,
              backgroundColor: _sage,
              color: green,
            ),
          ),
          const SizedBox(height: 20),
          const Text('Badges',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
          const SizedBox(height: 12),
          Row(
            children: [
              buildBadge(Icons.camera_alt, 'First sighting', true),
              buildBadge(Icons.emoji_nature, '5 species', false),
              buildBadge(Icons.local_florist, 'Plant lover', false),
            ],
          ),
          const SizedBox(height: 20),
          Card(
            child: ListTile(
              leading: Icon(Icons.list_alt, color: green),
              title: const Text('My Sightings'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const MySightingsScreen(),
                  ),
                );
              },
            ),
          ),
          Card(
            child: ListTile(
              leading: Icon(Icons.edit, color: green),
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