import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseService {
  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await initDB();
    return _database!;
  }

  Future<Database> initDB() async {
    String path = join(await getDatabasesPath(), 'steps.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE steps(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            date TEXT,
            steps INTEGER
          )
        ''');
      },
    );
  }

  Future<void> insertSteps(String date, int steps) async {
    final db = await database;

    await db.insert(
      'steps',
      {'date': date, 'steps': steps},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<int>> getAllSteps() async {
    final db = await database;

    final List<Map<String, dynamic>> maps =
    await db.query('steps', orderBy: 'date ASC');

    return maps.map((e) => e['steps'] as int).toList();
  }
}