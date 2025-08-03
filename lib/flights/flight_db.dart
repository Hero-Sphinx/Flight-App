import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class Flight {
  final int? id;
  final String departureCity;
  final String destinationCity;
  final String departureTime;
  final String arrivalTime;

  Flight({
    this.id,
    required this.departureCity,
    required this.destinationCity,
    required this.departureTime,
    required this.arrivalTime,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'departureCity': departureCity,
      'destinationCity': destinationCity,
      'departureTime': departureTime,
      'arrivalTime': arrivalTime,
    };
  }

  factory Flight.fromMap(Map<String, dynamic> map) {
    return Flight(
      id: map['id'],
      departureCity: map['departureCity'],
      destinationCity: map['destinationCity'],
      departureTime: map['departureTime'],
      arrivalTime: map['arrivalTime'],
    );
  }
}

class FlightDB {
  static final FlightDB instance = FlightDB._init();
  static Database? _database;

  FlightDB._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('flights.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);
    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE flights (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        departureCity TEXT,
        destinationCity TEXT,
        departureTime TEXT,
        arrivalTime TEXT
      )
    ''');
  }

  Future<int> insertFlight(Flight flight) async {
    final db = await instance.database;
    return await db.insert('flights', flight.toMap());
  }

  Future<List<Flight>> getAllFlights() async {
    final db = await instance.database;
    final result = await db.query('flights');
    return result.map((e) => Flight.fromMap(e)).toList();
  }

  Future<int> updateFlight(Flight flight) async {
    final db = await instance.database;
    return await db.update('flights', flight.toMap(), where: 'id = ?', whereArgs: [flight.id]);
  }

  Future<int> deleteFlight(int id) async {
    final db = await instance.database;
    return await db.delete('flights', where: 'id = ?', whereArgs: [id]);
  }
}
