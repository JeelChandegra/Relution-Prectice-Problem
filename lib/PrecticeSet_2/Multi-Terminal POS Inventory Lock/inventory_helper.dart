import 'package:sqlite3/sqlite3.dart';

class InventoryHelper {
  static final InventoryHelper instance = InventoryHelper._internal();
  late final Database _db;

  List<Map<String, int>> data = [];

  factory InventoryHelper() => instance;

  InventoryHelper._internal() {
    _db = sqlite3.open('app.db');
    _createTables();
    _loadDataFromDb();
  }

  void _createTables() {
    _db.execute('''
      CREATE TABLE IF NOT EXISTS inventory (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        item TEXT NOT NULL UNIQUE,
        total_qty INTEGER NOT NULL
      )
    ''');
  }

  void addData(String item, int qty) {
    _db.execute(
      'INSERT OR IGNORE INTO inventory (item, total_qty) VALUES (?, ?)',
      [item, qty],
    );

    final exists = data.any((map) => map.containsKey(item));
    if (!exists) {
      data.add({item: qty});
    }
  }

  bool initiatePayment(String item, int qty) {
    for (var map in data) {
      if (map.containsKey(item)) {
        final available = map[item]!;

        if (available < qty) {
          print("Only $available left for item $item");
          return false;
        }


        map[item] = available - qty;
        print("$qty reserved for $item");
        return true;
      }
    }

    print("Item $item not found");
    return false;
  }


  void confirmSale(String item) {
    for (var map in data) {
      if (map.containsKey(item)) {
        final remainingQty = map[item]!;

        _db.execute('''
          UPDATE inventory
          SET total_qty = ?
          WHERE item = ?
        ''', [remainingQty, item]);

        print("Sale confirmed for $item");
        return;
      }
    }

    print("Item $item not found in memory");
  }


  void _loadDataFromDb() {
    final rows = _db.select('SELECT item, total_qty FROM inventory');

    data.clear();

    for (final row in rows) {
      data.add({
        row['item'] as String: row['total_qty'] as int,
      });
    }
  }


  void showData() {
    print("========== INVENTORY (MEMORY) ==========");
    for (var map in data) {
      map.forEach((key, value) {
        print("$key : $value");
      });
    }
    print("========================================");
  }

  // ---------------- RESET ----------------
  void resetDatabase() {
    _db.execute('DELETE FROM inventory');
    _db.execute('DELETE FROM sqlite_sequence WHERE name = "inventory"');
    data.clear();
    print("Database reset");
  }

  void close() {
    _db.dispose();
  }
}
