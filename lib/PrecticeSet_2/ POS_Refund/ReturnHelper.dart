import 'package:sqlite3/sqlite3.dart';

class ReturnHelper {
  static final ReturnHelper instance = ReturnHelper._internal();
  late final Database _db;

  factory ReturnHelper() => instance;

  ReturnHelper._internal() {
    _db = sqlite3.open('app.db');
    _createTables();
  }
  void resetInventoryTable() {
    _db.execute('DROP TABLE IF EXISTS inventory');
    _db.execute('DROP TABLE IF EXISTS purchase');
    _db.execute('DROP TABLE IF EXISTS refund_history');
    _createTables();
  }

  void _createTables() {
    _db.execute('''
      CREATE TABLE IF NOT EXISTS inventory (
        item TEXT PRIMARY KEY,
        stock INTEGER NOT NULL
      )
    ''');

    _db.execute('''
      CREATE TABLE IF NOT EXISTS purchase (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user TEXT NOT NULL,
        item TEXT NOT NULL,
        qty INTEGER NOT NULL,
        price INTEGER NOT NULL,
        tax_rate REAL NOT NULL
      )
    ''');

    _db.execute('''
      CREATE TABLE IF NOT EXISTS refund_history (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        purchase_id INTEGER NOT NULL,
        item TEXT NOT NULL,
        qty INTEGER NOT NULL,
        refund_amount INTEGER NOT NULL,
        refund_tax INTEGER NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');
  }

  // ---------------- INVENTORY ----------------

  void addInventory(String item, int stock) {
    _db.execute(
      '''
      INSERT OR REPLACE INTO inventory (item, stock)
      VALUES (?, ?)
      ''',
      [item, stock],
    );
  }

  // ---------------- PURCHASE ----------------

  void buyItem(
      String user,
      String item,
      int qty,
      int price,
      double taxRate,
      ) {
    final rows = _db.select(
      'SELECT stock FROM inventory WHERE item = ?',
      [item],
    );

    if (rows.isEmpty) {
      throw Exception('Item not found in inventory');
    }

    final int stock = rows.first['stock'];

    if (stock < qty) {
      throw Exception('Not enough stock');
    }

    // Reduce inventory
    _db.execute(
      'UPDATE inventory SET stock = stock - ? WHERE item = ?',
      [qty, item],
    );

    // Save purchase
    _db.execute(
      '''
      INSERT INTO purchase (user, item, qty, price, tax_rate)
      VALUES (?, ?, ?, ?, ?)
      ''',
      [user, item, qty, price, taxRate],
    );
  }

  // ---------------- RETURN ----------------

  void returnItem(int purchaseId, int returnQty) {
    // 1️⃣ Fetch purchase
    final purchaseRows = _db.select(
      '''
      SELECT item, qty, price, tax_rate
      FROM purchase
      WHERE id = ?
      ''',
      [purchaseId],
    );

    if (purchaseRows.isEmpty) {
      throw Exception('Purchase not found');
    }

    final purchase = purchaseRows.first;

    final String item = purchase['item'];
    final int purchasedQty = purchase['qty'];
    final int price = purchase['price'];
    final double taxRate = purchase['tax_rate'];

    // 2️⃣ Validate return quantity
    if (returnQty <= 0 || returnQty > purchasedQty) {
      throw Exception('Invalid return quantity');
    }

    // 3️⃣ Calculate refund
    final int refundAmount = returnQty * price;
    final int refundTax = (refundAmount * taxRate).round();

    // 4️⃣ Update purchase qty
    _db.execute(
      '''
      UPDATE purchase
      SET qty = qty - ?
      WHERE id = ?
      ''',
      [returnQty, purchaseId],
    );

    // 5️⃣ Restore inventory
    _db.execute(
      '''
      UPDATE inventory
      SET stock = stock + ?
      WHERE item = ?
      ''',
      [returnQty, item],
    );

    // 6️⃣ Save refund history
    _db.execute(
      '''
      INSERT INTO refund_history (
        purchase_id,
        item,
        qty,
        refund_amount,
        refund_tax,
        created_at
      )
      VALUES (?, ?, ?, ?, ?, datetime('now'))
      ''',
      [
        purchaseId,
        item,
        returnQty,
        refundAmount,
        refundTax,
      ],
    );
  }

  // ---------------- HELPERS ----------------

  void showInventory() {
    final rows = _db.select('SELECT * FROM inventory');
    print(rows);
  }

  void showPurchases() {
    final rows = _db.select('SELECT * FROM purchase');
    print(rows);
  }

  void showRefunds() {
    final rows = _db.select('SELECT * FROM refund_history');
    print(rows);
  }

  void close() {
    _db.dispose();
  }
}
