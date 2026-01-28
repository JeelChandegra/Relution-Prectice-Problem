import 'package:sqlite3/sqlite3.dart';

class DynamicHelper {
  static final DynamicHelper instance = DynamicHelper._internal();
  late final Database _db;

  factory DynamicHelper() => instance;

  DynamicHelper._internal() {
    _db = sqlite3.open('app.db');
    _createTables();
  }

  void resetDatabase() {
    _db.execute('DROP TABLE IF EXISTS inventory');
    _db.execute('DROP TABLE IF EXISTS price_history');

  }

  void _createTables() {
    _db.execute('''
      CREATE TABLE IF NOT EXISTS inventory (
        item TEXT PRIMARY KEY,
        stock INTEGER NOT NULL,
        views INTEGER NOT NULL,
        demand INTEGER NOT NULL,
        base_price INTEGER NOT NULL,
        price INTEGER NOT NULL
      )
    ''');

    _db.execute('''
      CREATE TABLE IF NOT EXISTS price_history (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        item TEXT,
        old_price INTEGER,
        new_price INTEGER,
        reason TEXT,
        changed_at TEXT
      )
    ''');
  }

  void addItem(String item, int stock, int price) {
    _db.execute(
      '''
      INSERT OR IGNORE INTO inventory
      (item, stock, views, demand, base_price, price)
      VALUES (?, ?, 0, 0, ?, ?)
      ''',
      [item, stock, price, price],
    );
  }

  void increaseDemand(String item) {
    final rows = _db.select(
      'SELECT * FROM inventory WHERE item = ?',
      [item],
    );

    if (rows.isEmpty) return;

    final row = rows.first;

    int stock = row['stock'];
    int views = row['views'] + 1;
    int demand = row['demand'];
    int basePrice = row['base_price'];
    int oldPrice = row['price'];

    // Demand logic
    if (views % 5 == 0) {
      demand++;
    }

    double multiplier = 1.0;
    String reason = '';


    if (stock <= 2) {
      multiplier = 1.5;
      reason = 'Low stock emergency pricing';
    } else {

      multiplier += demand * 0.05;
      reason += 'Demand ';


      if (stock < 5) {
        multiplier += 0.25;
        reason += '+ Low stock ';
      } else if (stock < 10) {
        multiplier += 0.10;
        reason += '+ Medium stock ';
      }


      final hour = DateTime.now().hour;
      if (hour >= 12 && hour < 18) {
        multiplier += 0.10;
        reason += '+ Peak hours ';
      }
    }

    int newPrice = (basePrice * multiplier).round();


    _db.execute(
      '''
      UPDATE inventory
      SET views = ?, demand = ?, price = ?
      WHERE item = ?
      ''',
      [views, demand, newPrice, item],
    );


    if (newPrice != oldPrice) {
      _db.execute(
        '''
        INSERT INTO price_history
        (item, old_price, new_price, reason, changed_at)
        VALUES (?, ?, ?, ?, datetime('now'))
        ''',
        [item, oldPrice, newPrice, reason.trim()],
      );
    }
  }
  void buyItem(String item, int qty) {
    final rows = _db.select(
      'SELECT stock FROM inventory WHERE item = ?',
      [item],
    );

    if (rows.isEmpty || rows.first['stock'] < qty) {
      throw Exception('Not enough stock');
    }

    _db.execute(
      'UPDATE inventory SET stock = stock - ? WHERE item = ?',
      [qty, item],
    );
  }

  void showInventory() {
    print(_db.select('SELECT * FROM inventory'));
  }

  void showPriceHistory() {
    print(_db.select('SELECT * FROM price_history'));
  }

  void close() {
    _db.dispose();
  }
}

















