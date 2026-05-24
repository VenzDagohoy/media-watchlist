import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'database.dart'; // we still use MediaEntry as our data model

class DBHelper {
  // This makes DBHelper a singleton — only one instance ever exists
  static final DBHelper instance = DBHelper._internal();
  factory DBHelper() => instance;
  DBHelper._internal();

  // The actual database object
  static Database? _database;

  // Returns the database, creating it if it doesn't exist yet
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB();
    return _database!;
  }

  // Creates the database file and the table
  Future<Database> _initDB() async {
    // Get the default database folder on the device
    final dbPath = await getDatabasesPath();

    // Full path to our database file
    final path = join(dbPath, 'watchlist.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createTable,
    );
  }

  // This runs once when the database is first created
  Future<void> _createTable(Database db, int version) async {
    await db.execute('''
      CREATE TABLE media (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        type TEXT NOT NULL,
        status TEXT NOT NULL,
        rating REAL NOT NULL,
        review TEXT NOT NULL
      )
    ''');
  }

  // READ — get all items from the database
  Future<List<MediaEntry>> getAllMedia() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('media');

    return maps.map((map) => MediaEntry.fromJson(map)).toList();
  }

  // CREATE — add a new item
  Future<void> insertMedia(MediaEntry entry) async {
    final db = await database;
    await db.insert(
      'media',
      entry.toJson(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // UPDATE — save changes to an existing item
  Future<void> updateMedia(MediaEntry entry) async {
    final db = await database;
    await db.update(
      'media',
      entry.toJson(),
      where: 'id = ?',
      whereArgs: [entry.id],
    );
  }

  // DELETE — remove an item by its id
  Future<void> deleteMedia(String id) async {
    final db = await database;
    await db.delete(
      'media',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}