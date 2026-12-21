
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
      version: 3,

      onCreate: (db, v) => db.execute('''
        CREATE TABLE sightings(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          speciesName TEXT NOT NULL,
          scientificName TEXT,
          type TEXT NOT NULL,
          photoPath TEXT NOT NULL,
          latitude REAL,
          longitude REAL,
          notes TEXT,
          place TEXT,
          date TEXT NOT NULL
        )
      '''),

      onUpgrade: (db, oldV, newV) async {
        if (oldV < 2) {
          await db.execute(
            'ALTER TABLE sightings ADD COLUMN scientificName TEXT',
          );
        }

        if (oldV < 3) {
          await db.execute(
            'ALTER TABLE sightings ADD COLUMN place TEXT',
          );
        }
      },
    );

    return _db!;
  }

  Future<int> insert(Sighting s) async =>
      (await _database).insert(
        'sightings',
        s.toMap()..remove('id'),
      );

  Future<List<Sighting>> getAll() async {
    final rows = await (await _database).query(
      'sightings',
      orderBy: 'date DESC',
    );

    return rows.map(Sighting.fromMap).toList();
  }

  Future<int> delete(int id) async =>
      (await _database).delete(
        'sightings',
        where: 'id = ?',
        whereArgs: [id],
      );

  Future<int> update(Sighting s) async =>
      (await _database).update(
        'sightings',
        s.toMap()..remove('id'),
        where: 'id = ?',
        whereArgs: [s.id],
      );

  Future<int> countByType(String type) async {
    final rows = await (await _database).rawQuery(
      'SELECT COUNT(*) AS c FROM sightings WHERE type = ?',
      [type],
    );

    return Sqflite.firstIntValue(rows) ?? 0;
  }

  Future<List<Sighting>> getLatest(int limit) async {
    final rows = await (await _database).query(
      'sightings',
      orderBy: 'date DESC',
      limit: limit,
    );

    return rows.map(Sighting.fromMap).toList();
  }
}
