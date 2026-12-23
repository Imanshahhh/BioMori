import 'dart:convert';
import 'dart:math';

import 'package:cryptography/cryptography.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/app_user.dart';
import '../data/sighting_db.dart';

class AuthService {
  static const _kUserId = 'userId';
  static const _iterations = 50000; // raise for a real release
  static final _pbkdf2 = Pbkdf2.hmacSha256(iterations: _iterations, bits: 256);

  // Demo admin account, created the first time the app runs
  static const adminUsername = 'admin';
  static const _adminPassword = 'Admin@12345';

  static AppUser? current;

  static final SightingDb _db = SightingDb.instance;

  static List<int> _newSalt() {
    final r = Random.secure();
    return List<int>.generate(16, (_) => r.nextInt(256));
  }

  static Future<String> _hash(String password, List<int> salt) async {
    final key = await _pbkdf2.deriveKeyFromPassword(
      password: password,
      nonce: salt,
    );
    return base64Encode(await key.extractBytes());
  }

  // Compares in constant time
  static bool _same(String a, String b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
    }
    return diff == 0;
  }

  static void _setCurrent(AppUser? u) {
    current = u;
    _db.userId = u?.id;
  }

  static Future<void> _ensureAdmin() async {
    if (await _db.userByUsername(adminUsername) != null) return;
    final salt = _newSalt();
    await _db.insertUser({
      'username': adminUsername,
      'displayName': 'Administrator',
      'salt': base64Encode(salt),
      'passwordHash': await _hash(_adminPassword, salt),
      'role': 'admin',
      'createdAt': DateTime.now().toIso8601String(),
    });
  }

  /// Call once at app start.
  static Future<void> restore() async {
    await _ensureAdmin();
    final p = await SharedPreferences.getInstance();
    final id = p.getInt(_kUserId);
    if (id != null) {
      final row = await _db.userById(id);
      if (row != null) {
        _setCurrent(AppUser.fromMap(row));
        return;
      }
      await p.remove(_kUserId);
    }
    _setCurrent(null);
  }

  /// Returns an error message, or null when the account was created.
  static Future<String?> register(
    String name,
    String username,
    String password,
  ) async {
    final n = name.trim();
    final u = username.trim();
    if (n.isEmpty || u.isEmpty || password.isEmpty) {
      return 'Please fill in all fields';
    }
    if (u.length < 3) return 'Username must be at least 3 characters';
    if (!RegExp(r'^[A-Za-z0-9_.]+$').hasMatch(u)) {
      return 'Username can only use letters, numbers, _ and .';
    }
    if (password.length < 8) return 'Password must be at least 8 characters';
    if (await _db.userByUsername(u) != null) {
      return 'That username is already taken';
    }
    final salt = _newSalt();
    final id = await _db.insertUser({
      'username': u,
      'displayName': n,
      'salt': base64Encode(salt),
      'passwordHash': await _hash(password, salt),
      'role': 'user',
      'createdAt': DateTime.now().toIso8601String(),
    });
    await _db.adoptGuestSightings(id);
    return null;
  }

  /// Returns an error message, or null when logged in.
  static Future<String?> login(String username, String password) async {
    const failed = 'Wrong username or password';
    final row = await _db.userByUsername(username.trim());
    if (row == null) {
      await _hash(password, _newSalt()); // same delay as a real check
      return failed;
    }
    final salt = base64Decode(row['salt'] as String);
    final hash = await _hash(password, salt);
    if (!_same(hash, row['passwordHash'] as String)) return failed;

    final user = AppUser.fromMap(row);
    final p = await SharedPreferences.getInstance();
    await p.setInt(_kUserId, user.id);
    _setCurrent(user);
    return null;
  }

  static Future<void> logout() async {
    final p = await SharedPreferences.getInstance();
    await p.remove(_kUserId);
    _setCurrent(null);
  }

  static Future<void> updateDisplayName(String name) async {
    final u = current;
    if (u == null) return;
    await _db.updateDisplayName(u.id, name);
    final row = await _db.userById(u.id);
    if (row != null) _setCurrent(AppUser.fromMap(row));
  }
}
