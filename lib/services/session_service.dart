import 'package:shared_preferences/shared_preferences.dart';

class Session {
  final String username;
  final String name;
  final String joined;
  Session(this.username, this.name, this.joined);
}

class SessionService {
  static Future<Session?> current() async {
    final p = await SharedPreferences.getInstance();
    final u = p.getString('username');
    if (u == null) return null;
    return Session(
      u,
      p.getString('displayName') ?? u,
      p.getString('joined') ?? '',
    );
  }

  static Future<void> login(String username) async {
    final p = await SharedPreferences.getInstance();
    await p.setString('username', username);
    // Keep the name and join date if this user was here before
    if (p.getString('displayName') == null) {
      await p.setString('displayName', username);
    }
    if (p.getString('joined') == null) {
      final d = DateTime.now();
      const m = [
        'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
      ];
      await p.setString('joined', '${m[d.month - 1]} ${d.year}');
    }
  }

  static Future<void> saveName(String name) async {
    final p = await SharedPreferences.getInstance();
    await p.setString('displayName', name);
  }

  static Future<void> logout() async {
    final p = await SharedPreferences.getInstance();
    await p.remove('username'); // keeps the display name and join date
  }
}