import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class Airplane {
  final int? id;
  final String type;
  final int passengers;
  final double speed;
  final double range;

  Airplane({
    this.id,
    required this.type,
    required this.passengers,
    required this.speed,
    required this.range,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'type': type,
      'passengers': passengers,
      'speed': speed,
      'range': range,
    };
  }

  factory Airplane.fromMap(Map<String, dynamic> map) {
    return Airplane(
      id: map['id'],
      type: map['type'],
      passengers: map['passengers'],
      speed: map['speed'],
      range: map['range'],
    );
  }
}

class AirplaneDB {
  static final AirplaneDB instance = AirplaneDB._init();
  static Database? _database;

  AirplaneDB._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('airplanes.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);
    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE airplanes (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        type TEXT,
        passengers INTEGER,
        speed REAL,
        range REAL
      )
    ''');
  }

  Future<int> insertAirplane(Airplane airplane) async {
    final db = await instance.database;
    return await db.insert('airplanes', airplane.toMap());
  }

  Future<List<Airplane>> getAllAirplanes() async {
    final db = await instance.database;
    final result = await db.query('airplanes');
    return result.map((e) => Airplane.fromMap(e)).toList();
  }

  Future<int> updateAirplane(Airplane airplane) async {
    final db = await instance.database;
    return await db.update('airplanes', airplane.toMap(), where: 'id = ?', whereArgs: [airplane.id]);
  }

  Future<int> deleteAirplane(int id) async {
    final db = await instance.database;
    return await db.delete('airplanes', where: 'id = ?', whereArgs: [id]);
  }
}
