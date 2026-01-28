import 'package:sqlite3/sqlite3.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._internal();
  late final Database _db;

  DatabaseHelper._internal() {
    _db = sqlite3.open('app.db');
    _createTables();
  }

  factory DatabaseHelper() => instance;


  void _createTables() {
    _db.execute('''
      CREATE TABLE IF NOT EXISTS seat (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        seat_number TEXT NOT NULL UNIQUE,
        lockedfor INTEGER,
        isbooked INTEGER NOT NULL DEFAULT 0
      )
    ''');
  }


  void createSeat(String seatNumber) {
    _db.execute(
      'INSERT OR IGNORE INTO seat (seat_number) VALUES (?)',
      [seatNumber],
    );
  }


  bool lockSeat(int seatId) {
    const lockDuration = 10 * 1000; // 10 seconds
    final now = DateTime.now().millisecondsSinceEpoch;
    final expiryTime = now + lockDuration;

    final result = _db.select(
      'SELECT lockedfor, isbooked FROM seat WHERE id = ?',
      [seatId],
    );

    if (result.isEmpty) return false;

    final row = result.first;
    final isBooked = row['isbooked'] == 1;
    final lockedFor = row['lockedfor'] as int?;


    if (isBooked) return false;


    if (lockedFor == null || lockedFor < now) {
      _db.execute('''
        UPDATE seat
        SET lockedfor = ?
        WHERE id = ?
      ''', [expiryTime, seatId]);

      return true;
    }


    print("Seat is not vailable for now");
    return false;
  }


  bool bookSeat(int seatId) {
    final now = DateTime.now().millisecondsSinceEpoch;

    final result = _db.select(
      'SELECT lockedfor FROM seat WHERE id = ? AND isbooked = 0',
      [seatId],
    );

    if (result.isEmpty) return false;

    final lockedFor = result.first['lockedfor'] as int?;


    if (lockedFor == null || lockedFor < now) {
      return false;
    }

    _db.execute('''
      UPDATE seat
      SET isbooked = 1,
          lockedfor = NULL
      WHERE id = ?
    ''', [seatId]);

    return true;
  }





  List<Map<String, Object?>> getAllSeats() {
    final result = _db.select('SELECT * FROM seat');
    return result.map((row) => row).toList();
  }


  void close() {
    _db.dispose();
  }
  void resetDatabase() {
    _db.execute('DELETE FROM seat');
    _db.execute('DELETE FROM sqlite_sequence WHERE name = "seat"');
  }


}
