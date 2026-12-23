import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import 'sighting.dart';

class SightingDb {
  SightingDb._();
  static final SightingDb instance = SightingDb._();
  Database? _db;

  /// Id of the logged-in user. null means guest (sightings with no owner).
  int? userId;

  static Future<void> _createUsers(Database db) => db.execute('''
    CREATE TABLE users(
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      username TEXT NOT NULL UNIQUE,
      displayName TEXT NOT NULL,
      salt TEXT NOT NULL,
      passwordHash TEXT NOT NULL,
      role TEXT NOT NULL DEFAULT 'user',
      createdAt TEXT NOT NULL
    )
  ''');

  Future<Database> get _database async {
    _db ??= await openDatabase(
      join(await getDatabasesPath(), 'biomori.db'),
      version: 4,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (db, v) async {
        await _createUsers(db);
        await db.execute('''
          CREATE TABLE sightings(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            userId INTEGER,
            speciesName TEXT NOT NULL,
            scientificName TEXT,
            type TEXT NOT NULL,
            photoPath TEXT NOT NULL,
            latitude REAL,
            longitude REAL,
            place TEXT,
            notes TEXT,
            date TEXT NOT NULL,
            FOREIGN KEY (userId) REFERENCES users(id)
          )
        ''');
      },
      onUpgrade: (db, oldV, newV) async {
        if (oldV < 2) {
          await db.execute(
            'ALTER TABLE sightings ADD COLUMN scientificName TEXT',
          );
        }
        if (oldV < 3) {
          await db.execute('ALTER TABLE sightings ADD COLUMN place TEXT');
        }
        if (oldV < 4) {
          await _createUsers(db);
          await db.execute(
            'ALTER TABLE sightings ADD COLUMN userId INTEGER REFERENCES users(id)',
          );
        }
      },
    );
    return _db!;
  }

  // Only the sightings of the current user (or the guest ones)
  String get _where => userId == null ? 'userId IS NULL' : 'userId = ?';
  List<Object?> get _args => userId == null ? [] : [userId];

  // ---- Sightings (scoped to the current user) ----

  Future<int> insert(Sighting s) async {
    final m = s.toMap()..remove('id');
    m['userId'] = s.userId ?? userId;
    return (await _database).insert('sightings', m);
  }

  Future<List<Sighting>> getAll() async {
    final rows = await (await _database).query(
      'sightings',
      where: _where,
      whereArgs: _args,
      orderBy: 'date DESC',
    );
    return rows.map(Sighting.fromMap).toList();
  }

  Future<List<Sighting>> getLatest(int limit) async {
    final rows = await (await _database).query(
      'sightings',
      where: _where,
      whereArgs: _args,
      orderBy: 'date DESC',
      limit: limit,
    );
    return rows.map(Sighting.fromMap).toList();
  }

  Future<int> countByType(String type) async {
    final rows = await (await _database).rawQuery(
      'SELECT COUNT(*) AS c FROM sightings WHERE type = ? AND $_where',
      [type, ..._args],
    );
    return Sqflite.firstIntValue(rows) ?? 0;
  }

  // The owner is never changed by an update
  Future<int> update(Sighting s) async => (await _database).update(
    'sightings',
    s.toMap()
      ..remove('id')
      ..remove('userId'),
    where: 'id = ?',
    whereArgs: [s.id],
  );

  Future<int> delete(int id) async =>
      (await _database).delete('sightings', where: 'id = ?', whereArgs: [id]);

  // ---- Admin: everything, from every user ----

  Future<List<Sighting>> getEverything() async {
    final rows = await (await _database).query(
      'sightings',
      orderBy: 'date DESC',
    );
    return rows.map(Sighting.fromMap).toList();
  }

  Future<List<Map<String, Object?>>> getEverythingWithOwner() async {
    return (await _database).rawQuery('''
      SELECT s.*, u.username AS ownerName
      FROM sightings s
      LEFT JOIN users u ON u.id = s.userId
      ORDER BY s.date DESC
    ''');
  }

  Future<int> countAllSightings() async {
    final r = await (await _database).rawQuery(
      'SELECT COUNT(*) AS c FROM sightings',
    );
    return Sqflite.firstIntValue(r) ?? 0;
  }

  Future<int> countDistinctSpecies() async {
    final r = await (await _database).rawQuery(
      'SELECT COUNT(DISTINCT speciesName) AS c FROM sightings',
    );
    return Sqflite.firstIntValue(r) ?? 0;
  }

  // ---- Users ----

  Future<int> insertUser(Map<String, Object?> row) async =>
      (await _database).insert('users', row);

  Future<Map<String, Object?>?> userByUsername(String username) async {
    final rows = await (await _database).query(
      'users',
      where: 'LOWER(username) = LOWER(?)',
      whereArgs: [username],
      limit: 1,
    );
    return rows.isEmpty ? null : rows.first;
  }

  Future<Map<String, Object?>?> userById(int id) async {
    final rows = await (await _database).query(
      'users',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    return rows.isEmpty ? null : rows.first;
  }

  Future<int> countUsers() async {
    final r = await (await _database).rawQuery(
      "SELECT COUNT(*) AS c FROM users WHERE role = 'user'",
    );
    return Sqflite.firstIntValue(r) ?? 0;
  }

  Future<int> updateDisplayName(int id, String name) async => (await _database)
      .update('users', {'displayName': name}, where: 'id = ?', whereArgs: [id]);

  // Guest sightings become the new account's sightings
  Future<int> adoptGuestSightings(int uid) async => (await _database).rawUpdate(
    'UPDATE sightings SET userId = ? WHERE userId IS NULL',
    [uid],
  );
}
