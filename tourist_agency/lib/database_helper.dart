import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

// class handling all the database operations
class DatabaseHelper {
  // single shared instance of this class
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  // this private constructor prevents creating new instances from outside
  DatabaseHelper._init();

  // get returns the open database, opening it first if needed
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('trips.db');
    return _database!;
  }

  // opening the database file on the device
  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath(); // finds the right folder
    final path = join(dbPath, filePath); // builds the full file path
    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  // run once creates the trips table with its columns
  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE trips (
        id          INTEGER PRIMARY KEY AUTOINCREMENT,
        name        TEXT NOT NULL,
        destination TEXT NOT NULL,
        date        TEXT NOT NULL,
        price       REAL NOT NULL
      )
    ''');
  }

  // CREATE that adds a new trip to the database, returning its id
  Future<int> insertTrip(Map<String, dynamic> trip) async {
    final db = await database;
    return await db.insert('trips', trip);
  }

  // read returns all trips as a list of maps
  Future<List<Map<String, dynamic>>> getAllTrips() async {
    final db = await database;
    return await db.query('trips');
  }

  // updates an existing trip (uses id to find it)
  Future<int> updateTrip(Map<String, dynamic> trip) async {
    final db = await database;
    return await db.update(
      'trips',
      trip,
      where: 'id = ?',
      whereArgs: [trip['id']],
    );
  }

  //  removes a trip by its id
  Future<int> deleteTrip(int id) async {
    final db = await database;
    return await db.delete('trips', where: 'id = ?', whereArgs: [id]);
  }
}
