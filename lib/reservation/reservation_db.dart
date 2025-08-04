import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class Reservation {
  final int? id;
  final int customerId;
  final int flightId;
  final String date;
  final String name;

  Reservation({
    this.id,
    required this.customerId,
    required this.flightId,
    required this.date,
    required this.name,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'customerId': customerId,
      'flightId': flightId,
      'date': date,
      'name': name,
    };
  }

  factory Reservation.fromMap(Map<String, dynamic> map) {
    return Reservation(
      id: map['id'],
      customerId: map['customerId'],
      flightId: map['flightId'],
      date: map['date'],
      name: map['name'],
    );
  }
}

class ReservationDB {
  static final ReservationDB instance = ReservationDB._init();
  static Database? _database;

  ReservationDB._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('reservations.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);
    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE reservations (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        customerId INTEGER,
        flightId INTEGER,
        date TEXT,
        name TEXT
      )
    ''');
  }

  Future<int> insertReservation(Reservation reservation) async {
    final db = await instance.database;
    return await db.insert('reservations', reservation.toMap());
  }

  Future<List<Reservation>> getAllReservations() async {
    final db = await instance.database;
    final result = await db.query('reservations');
    return result.map((e) => Reservation.fromMap(e)).toList();
  }

  Future<int> updateReservation(Reservation reservation) async {
    final db = await instance.database;
    return await db.update('reservations', reservation.toMap(), where: 'id = ?', whereArgs: [reservation.id]);
  }

  Future<int> deleteReservation(int id) async {
    final db = await instance.database;
    return await db.delete('reservations', where: 'id = ?', whereArgs: [id]);
  }
}
