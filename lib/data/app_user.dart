class AppUser {
  final int id;
  final String username;
  final String displayName;
  final String role; // 'user' or 'admin'
  final String createdAt;

  AppUser({
    required this.id,
    required this.username,
    required this.displayName,
    required this.role,
    required this.createdAt,
  });

  bool get isAdmin => role == 'admin';

  factory AppUser.fromMap(Map<String, dynamic> m) => AppUser(
        id: m['id'] as int,
        username: m['username'] as String,
        displayName: m['displayName'] as String,
        role: m['role'] as String,
        createdAt: m['createdAt'] as String,
      );
}