
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'sighting.dart';

class SightingDb {
  SightingDb._();

  static final SightingDb instance = SightingDb._();

  Database? _db;

  Future<Database> get _database async {
    _db ??= await openDatabase(
      join(await getDatabasesPath(), 'biomori.db'),
      version: 1,
      onCreate: (db, v) => db.execute('''
        CREATE TABLE sightings(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          speciesName TEXT NOT NULL,
          type TEXT NOT NULL,
          photoPath TEXT NOT NULL,
          latitude REAL,
          longitude REAL,
          notes TEXT,
          date TEXT NOT NULL
        )
      '''),
    );

    return _db!;
  }

  // Insert a sighting
  Future<int> insert(Sighting s) async =>
      (await _database).insert(
        'sightings',
        s.toMap()..remove('id'),
      );

  // Get all sightings
  Future<List<Sighting>> getAll() async {
    final rows = await (await _database).query(
      'sightings',
      orderBy: 'date DESC',
    );

    return rows.map(Sighting.fromMap).toList();
  }

  // Delete a sighting
  Future<int> delete(int id) async =>
      (await _database).delete(
        'sightings',
        where: 'id = ?',
        whereArgs: [id],
      );

  // Update a sighting
  Future<int> update(Sighting s) async =>
      (await _database).update(
        'sightings',
        s.toMap()..remove('id'),
        where: 'id = ?',
        whereArgs: [s.id],
      );

  // Count sightings by type
  Future<int> countByType(String type) async {
    final rows = await (await _database).rawQuery(
      'SELECT COUNT(*) AS c FROM sightings WHERE type = ?',
      [type],
    );

    return Sqflite.firstIntValue(rows) ?? 0;
  }

  // Get latest sightings
  Future<List<Sighting>> getLatest(int limit) async {
    final rows = await (await _database).query(
      'sightings',
      orderBy: 'date DESC',
      limit: limit,
    );

    return rows.map(Sighting.fromMap).toList();
  }
}
