import 'package:material_ui/material_ui.dart';
import 'register_screen.dart';

const Color _errorRed = Color(0xFFB3261E);
const Color _grey = Color(0xFF5F6B63);

class LoginScreen extends StatefulWidget {
  final void Function(String username) onLogin;

  const LoginScreen({super.key, required this.onLogin});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _hidePassword = true;
  String _error = '';

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _tryLogin() {
    final username = _usernameController.text.trim();
    final password = _passwordController.text;
    if (username.isEmpty || password.isEmpty) {
      setState(() {
        _error = 'Please enter your username and password';
      });
      return;
    }
    setState(() {
      _error = '';
    });
    widget.onLogin(username);
  }

  Future<void> _openRegister() async {
    final newUsername = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => RegisterScreen()),
    );
    if (newUsername != null && mounted) {
      _usernameController.text = newUsername;
      _passwordController.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Account created. Please log in.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final green = Theme.of(context).colorScheme.primary;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const SizedBox(height: 24),
          CircleAvatar(
            radius: 44,
            backgroundColor: green,
            child: const Icon(Icons.eco, size: 44, color: Colors.white),
          ),
          const SizedBox(height: 16),
          Text(
            'Welcome to BioMori',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: green,
            ),
          ),
          const SizedBox(height: 4),
          const Text('Log in to see your profile',
              style: TextStyle(color: _grey)),
          const SizedBox(height: 28),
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
          if (_error.isNotEmpty) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(Icons.error, color: _errorRed, size: 18),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(_error,
                      style: const TextStyle(color: _errorRed)),
                ),
              ],
            ),
          ],
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _tryLogin,
              child: const Text('Login'),
            ),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: _openRegister,
            child: const Text('Create account'),
          ),
        ],
      ),
    );
  }
}