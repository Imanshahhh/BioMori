import 'package:material_ui/material_ui.dart';
import '../theme.dart';

const Color errorRed = Color(0xFFB3261E);

// Sample data for the demo screens (no database)
const List<String> sampleNames = [
  'Smooth-coated Otter',
  'Common Myna',
  'Rain Tree',
  'Asian Water Monitor',
  'Hibiscus',
];
const List<String> sampleTypes = ['Animal', 'Animal', 'Plant', 'Animal', 'Plant'];
const List<String> sampleDates = [
  '10 Dec 2026',
  '9 Dec 2026',
  '9 Dec 2026',
  '8 Dec 2026',
  '7 Dec 2026',
];
const List<String> sampleNotes = [
  'Swimming near the lake',
  'Sitting on a fence',
  'Big tree beside the road',
  'Crossing the drain',
  'Red flowers in the garden',
];

// A confirmation window shared by two screens
void showDeleteDialog(
    BuildContext context, String name, VoidCallback onConfirm) {
  showDialog(
    context: context,
    builder: (BuildContext dialogContext) {
      return AlertDialog(
        title: const Text('Delete this sighting?'),
        content: Text('$name will be removed. This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
            },
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              onConfirm();
            },
            child: const Text('Delete', style: TextStyle(color: errorRed)),
          ),
        ],
      );
    },
  );
}

// ---------------------------------------------------------------
// Screen 1: Admin Login
// ---------------------------------------------------------------
class AdminLoginScreen extends StatefulWidget {
  const AdminLoginScreen({super.key});

  @override
  State<AdminLoginScreen> createState() => _AdminLoginScreenState();
}

class _AdminLoginScreenState extends State<AdminLoginScreen> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _hidePassword = true;
  String _errorText = '';

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void login() {
    // UI only: just checks that both boxes are filled
    if (_usernameController.text.isEmpty ||
        _passwordController.text.isEmpty) {
      setState(() {
        _errorText = 'Please enter your username and password';
      });
      return;
    }
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const AdminDashboardScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Admin Login')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const CircleAvatar(
                radius: 40,
                backgroundColor: AppColors.secondary,
                child: Icon(
                  Icons.admin_panel_settings,
                  size: 44,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'BioMori Admin',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 24),
              TextField(
                controller: _usernameController,
                decoration: const InputDecoration(
                  labelText: 'Username',
                  prefixIcon: Icon(Icons.person),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _passwordController,
                obscureText: _hidePassword,
                decoration: InputDecoration(
                  labelText: 'Password',
                  prefixIcon: const Icon(Icons.lock),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _hidePassword ? Icons.visibility : Icons.visibility_off,
                    ),
                    onPressed: () {
                      setState(() {
                        _hidePassword = !_hidePassword;
                      });
                    },
                  ),
                ),
              ),
              const SizedBox(height: 12),
              if (_errorText.isNotEmpty)
                Text(
                  _errorText,
                  style: const TextStyle(
                    color: errorRed,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: login,
                  child: const Text('Login'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------
// Screen 2: Admin Dashboard
// ---------------------------------------------------------------
class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false, // no back arrow, use Logout
        title: const Text('Admin Dashboard'),
        actions: [
          TextButton.icon(
            onPressed: () {
              // Go back to the first screen of the app
              Navigator.popUntil(context, (route) => route.isFirst);
            },
            icon: const Icon(Icons.logout, color: Colors.white),
            label: const Text('Logout', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Overview',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: buildStatCard(
                    context, 'Total sightings', '12', Icons.visibility),
              ),
              Expanded(
                child: buildStatCard(
                    context, 'Species found', '7 / 20', Icons.eco),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const AdminSightingsScreen(),
                  ),
                );
              },
              icon: const Icon(Icons.list_alt),
              label: const Text('View all sightings'),
            ),
          ),
        ],
      ),
    );
  }

  // A small summary card
  Widget buildStatCard(
      BuildContext context, String title, String value, IconData icon) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, color: AppColors.accent, size: 30),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 4),
            Text(title, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------
// Screen 3: All Sightings (view, edit and delete buttons)
// ---------------------------------------------------------------
class AdminSightingsScreen extends StatelessWidget {
  const AdminSightingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('All Sightings')),
      body: ListView.builder(
        padding: const EdgeInsets.all(8),
        itemCount: sampleNames.length,
        itemBuilder: (BuildContext context, int index) {
          return Card(
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: AppColors.secondary,
                child: Icon(
                  sampleTypes[index] == 'Animal' ? Icons.pets : Icons.eco,
                  color: AppColors.textMain,
                ),
              ),
              title: Text(
                sampleNames[index],
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text('${sampleDates[index]} - ${sampleNotes[index]}'),
              trailing: SizedBox(
                width: 96,
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit, color: AppColors.primary),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => AdminEditScreen(
                              speciesName: sampleNames[index],
                              date: sampleDates[index],
                              notes: sampleNotes[index],
                            ),
                          ),
                        );
                      },
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete, color: errorRed),
                      onPressed: () {
                        showDeleteDialog(context, sampleNames[index], () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Sighting deleted'),
                              backgroundColor: AppColors.primary,
                            ),
                          );
                        });
                      },
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

// ---------------------------------------------------------------
// Screen 4: Edit Sighting
// ---------------------------------------------------------------
class AdminEditScreen extends StatefulWidget {
  final String speciesName;
  final String date;
  final String notes;

  const AdminEditScreen({
    super.key,
    required this.speciesName,
    required this.date,
    required this.notes,
  });

  @override
  State<AdminEditScreen> createState() => _AdminEditScreenState();
}

class _AdminEditScreenState extends State<AdminEditScreen> {
  late TextEditingController _notesController;

  @override
  void initState() {
    super.initState();
    _notesController = TextEditingController(text: widget.notes);
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Sighting')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Species (read only)
          TextFormField(
            initialValue: widget.speciesName,
            readOnly: true,
            decoration: const InputDecoration(
              labelText: 'Species',
              prefixIcon: Icon(Icons.eco),
            ),
          ),
          const SizedBox(height: 16),

          // Date (read only)
          TextFormField(
            initialValue: widget.date,
            readOnly: true,
            decoration: const InputDecoration(
              labelText: 'Date',
              prefixIcon: Icon(Icons.access_time),
            ),
          ),
          const SizedBox(height: 16),

          // Notes (editable)
          TextField(
            controller: _notesController,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Notes',
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 24),

          // Save button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Changes saved'),
                    backgroundColor: AppColors.primary,
                  ),
                );
                Navigator.pop(context);
              },
              child: const Text('Save changes'),
            ),
          ),
          const SizedBox(height: 12),

          // Delete button
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () {
                showDeleteDialog(context, widget.speciesName, () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Sighting deleted'),
                      backgroundColor: AppColors.primary,
                    ),
                  );
                  Navigator.pop(context);
                });
              },
              icon: const Icon(Icons.delete, color: errorRed),
              label: const Text(
                'Delete sighting',
                style: TextStyle(color: errorRed),
              ),
            ),
          ),
        ],
      ),
    );
  }
}