import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import 'models/destination.dart';

// Lab 4 · Task 4
// Caches every fetched destination in a local SQLite table,
// so the Directory still has data when the phone is offline.
class DBHelper {
  static Database? _db;

  // Opens (or creates) destinations.db the first time it is needed
  static Future<Database> get db async {
    _db ??= await initDB();
    return _db!;
  }

  static Future<Database> initDB() async {
    final path = join(await getDatabasesPath(), 'destinations.db');
    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) {
        return db.execute(
          'CREATE TABLE destinations(name TEXT PRIMARY KEY, capital TEXT, '
          'region TEXT, population INTEGER, flagUrl TEXT)',
        );
      },
    );
  }

  static Future<void> cacheDestinations(List<Destination> destinations) async {
    final database = await db;
    // A batch sends all ~250 inserts in one go
    final batch = database.batch();
    for (final d in destinations) {
      batch.insert(
        'destinations',
        d.toMap(),
        // Re-fetching updates the row instead of failing on the same name
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }

  static Future<List<Destination>> getCachedDestinations() async {
    final database = await db;
    final rows = await database.query('destinations');
    return rows.map((row) => Destination.fromMap(row)).toList();
  }
}
