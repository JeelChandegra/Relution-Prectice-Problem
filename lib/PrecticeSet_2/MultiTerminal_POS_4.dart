import 'dart:async';
import 'dart:math';

/// Represents a product in the inventory
class Product {
  final String id;
  final String name;
  final double price;
  int availableStock;
  int reservedStock;

  Product({
    required this.id,
    required this.name,
    required this.price,
    required this.availableStock,
    this.reservedStock = 0,
  });

  int get totalStock => availableStock + reservedStock;

  @override
  String toString() {
    return 'Product(id: $id, name: $name, available: $availableStock, reserved: $reservedStock)';
  }
}

/// Represents a reservation for inventory
class InventoryReservation {
  final String reservationId;
  final String productId;
  final int quantity;
  final String terminalId;
  final DateTime createdAt;
  final DateTime expiresAt;
  ReservationStatus status;

  InventoryReservation({
    required this.reservationId,
    required this.productId,
    required this.quantity,
    required this.terminalId,
    required this.createdAt,
    required this.expiresAt,
    this.status = ReservationStatus.active,
  });

  bool get isExpired => DateTime.now().isAfter(expiresAt);

  @override
  String toString() {
    return 'Reservation($reservationId: $quantity units of $productId, status: $status)';
  }
}

enum ReservationStatus {
  active,
  confirmed,
  expired,
  cancelled,
}

/// Result of an inventory operation
class InventoryResult {
  final bool success;
  final String message;
  final InventoryReservation? reservation;

  InventoryResult({
    required this.success,
    required this.message,
    this.reservation,
  });

  factory InventoryResult.success(String message, {InventoryReservation? reservation}) {
    return InventoryResult(
      success: true,
      message: message,
      reservation: reservation,
    );
  }

  factory InventoryResult.failure(String message) {
    return InventoryResult(
      success: false,
      message: message,
    );
  }
}

/// Thread-safe inventory management system for multi-terminal POS
class InventoryLockManager {
  // In-memory storage (in production, use a database with proper locking)
  final Map<String, Product> _products = {};
  final Map<String, InventoryReservation> _reservations = {};

  // Mutex-like locks for each product to ensure atomic operations
  final Map<String, Completer<void>> _productLocks = {};

  // Reservation timeout duration
  final Duration reservationTimeout;

  // Timer for cleaning up expired reservations
  Timer? _cleanupTimer;

  InventoryLockManager({
    this.reservationTimeout = const Duration(minutes: 5),
  }) {
    _startCleanupTimer();
  }

  /// Add a product to inventory
  void addProduct(Product product) {
    _products[product.id] = product;
  }

  /// Acquire lock for a product (ensures atomic operations)
  Future<void> _acquireLock(String productId) async {
    while (_productLocks.containsKey(productId)) {
      await _productLocks[productId]!.future;
    }
    _productLocks[productId] = Completer<void>();
  }

  /// Release lock for a product
  void _releaseLock(String productId) {
    if (_productLocks.containsKey(productId)) {
      _productLocks[productId]!.complete();
      _productLocks.remove(productId);
    }
  }

  /// Reserve inventory atomically (Step 1: Reserve before payment)
  Future<InventoryResult> reserveInventory({
    required String productId,
    required int quantity,
    required String terminalId,
  }) async {
    await _acquireLock(productId);

    try {
      final product = _products[productId];

      if (product == null) {
        return InventoryResult.failure('Product not found: $productId');
      }

      if (quantity <= 0) {
        return InventoryResult.failure('Invalid quantity: $quantity');
      }

      // Check if enough stock is available
      if (product.availableStock < quantity) {
        return InventoryResult.failure(
            'Insufficient stock. Available: ${product.availableStock}, Requested: $quantity'
        );
      }

      // Create reservation
      final reservationId = _generateReservationId();
      final now = DateTime.now();
      final reservation = InventoryReservation(
        reservationId: reservationId,
        productId: productId,
        quantity: quantity,
        terminalId: terminalId,
        createdAt: now,
        expiresAt: now.add(reservationTimeout),
      );

      // Atomically update stock
      product.availableStock -= quantity;
      product.reservedStock += quantity;
      _reservations[reservationId] = reservation;

      print('[${terminalId}] Reserved $quantity units of ${product.name}. '
          'Available: ${product.availableStock}, Reserved: ${product.reservedStock}');

      return InventoryResult.success(
        'Successfully reserved $quantity units',
        reservation: reservation,
      );
    } finally {
      _releaseLock(productId);
    }
  }

  /// Confirm reservation after successful payment (Step 2: Confirm)
  Future<InventoryResult> confirmReservation(String reservationId) async {
    final reservation = _reservations[reservationId];

    if (reservation == null) {
      return InventoryResult.failure('Reservation not found: $reservationId');
    }

    if (reservation.status != ReservationStatus.active) {
      return InventoryResult.failure(
          'Reservation is not active. Status: ${reservation.status}'
      );
    }

    if (reservation.isExpired) {
      // Automatically rollback expired reservation
      await rollbackReservation(reservationId);
      return InventoryResult.failure('Reservation has expired');
    }

    await _acquireLock(reservation.productId);

    try {
      final product = _products[reservation.productId]!;

      // Move from reserved to sold (remove from reserved stock)
      product.reservedStock -= reservation.quantity;
      reservation.status = ReservationStatus.confirmed;

      print('[${reservation.terminalId}] Confirmed sale of ${reservation.quantity} units '
          'of ${product.name}. Available: ${product.availableStock}, Reserved: ${product.reservedStock}');

      return InventoryResult.success(
        'Reservation confirmed. Sale completed.',
        reservation: reservation,
      );
    } finally {
      _releaseLock(reservation.productId);
    }
  }

  /// Rollback reservation on failed payment (Step 3: Rollback)
  Future<InventoryResult> rollbackReservation(String reservationId) async {
    final reservation = _reservations[reservationId];

    if (reservation == null) {
      return InventoryResult.failure('Reservation not found: $reservationId');
    }

    if (reservation.status == ReservationStatus.confirmed) {
      return InventoryResult.failure('Cannot rollback confirmed reservation');
    }

    if (reservation.status == ReservationStatus.cancelled) {
      return InventoryResult.failure('Reservation already cancelled');
    }

    await _acquireLock(reservation.productId);

    try {
      final product = _products[reservation.productId]!;

      // Return stock from reserved to available
      product.reservedStock -= reservation.quantity;
      product.availableStock += reservation.quantity;
      reservation.status = ReservationStatus.cancelled;

      print('[${reservation.terminalId}] Rolled back ${reservation.quantity} units '
          'of ${product.name}. Available: ${product.availableStock}, Reserved: ${product.reservedStock}');

      return InventoryResult.success(
        'Reservation rolled back successfully',
        reservation: reservation,
      );
    } finally {
      _releaseLock(reservation.productId);
    }
  }

  /// Get product information
  Product? getProduct(String productId) {
    return _products[productId];
  }

  /// Get reservation information
  InventoryReservation? getReservation(String reservationId) {
    return _reservations[reservationId];
  }

  /// Clean up expired reservations
  void _startCleanupTimer() {
    _cleanupTimer = Timer.periodic(const Duration(seconds: 30), (timer) {
      _cleanupExpiredReservations();
    });
  }

  Future<void> _cleanupExpiredReservations() async {
    final expiredReservations = _reservations.values
        .where((r) => r.isExpired && r.status == ReservationStatus.active)
        .toList();

    for (final reservation in expiredReservations) {
      print('[SYSTEM] Auto-rolling back expired reservation: ${reservation.reservationId}');
      await rollbackReservation(reservation.reservationId);
      reservation.status = ReservationStatus.expired;
    }
  }

  /// Generate unique reservation ID
  String _generateReservationId() {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final random = Random().nextInt(9999);
    return 'RES-$timestamp-$random';
  }

  /// Dispose resources
  void dispose() {
    _cleanupTimer?.cancel();
  }

  /// Print current inventory status
  void printInventoryStatus() {
    print('\n=== INVENTORY STATUS ===');
    for (final product in _products.values) {
      print(product);
    }
    print('========================\n');
  }
}

/// Simulates a POS terminal
class POSTerminal {
  final String terminalId;
  final InventoryLockManager inventoryManager;

  POSTerminal({
    required this.terminalId,
    required this.inventoryManager,
  });

  /// Process a sale (reserve -> payment -> confirm/rollback)
  Future<bool> processSale({
    required String productId,
    required int quantity,
    required bool paymentSucceeds,
  }) async {
    print('\n[$terminalId] Starting sale process...');

    // Step 1: Reserve inventory
    final reserveResult = await inventoryManager.reserveInventory(
      productId: productId,
      quantity: quantity,
      terminalId: terminalId,
    );

    if (!reserveResult.success) {
      print('[$terminalId] ❌ Reservation failed: ${reserveResult.message}');
      return false;
    }

    final reservation = reserveResult.reservation!;
    print('[$terminalId] ✓ Inventory reserved: ${reservation.reservationId}');

    // Step 2: Simulate payment processing
    await Future.delayed(Duration(milliseconds: Random().nextInt(1000) + 500));

    if (paymentSucceeds) {
      // Step 3a: Payment succeeded - confirm reservation
      final confirmResult = await inventoryManager.confirmReservation(
        reservation.reservationId,
      );

      if (confirmResult.success) {
        print('[$terminalId] ✓ Payment successful! Sale confirmed.');
        return true;
      } else {
        print('[$terminalId] ❌ Confirmation failed: ${confirmResult.message}');
        return false;
      }
    } else {
      // Step 3b: Payment failed - rollback reservation
      print('[$terminalId] ⚠ Payment failed. Rolling back...');
      final rollbackResult = await inventoryManager.rollbackReservation(
        reservation.reservationId,
      );

      if (rollbackResult.success) {
        print('[$terminalId] ✓ Rollback successful. Stock returned.');
      } else {
        print('[$terminalId] ❌ Rollback failed: ${rollbackResult.message}');
      }
      return false;
    }
  }
}

/// Demo: Multi-terminal concurrent sales
Future<void> main() async {
  print('🏪 Multi-Terminal POS Inventory Lock System Demo\n');

  // Initialize inventory manager
  final inventoryManager = InventoryLockManager(
    reservationTimeout: const Duration(seconds: 30),
  );

  // Add products to inventory
  inventoryManager.addProduct(Product(
    id: 'PROD001',
    name: 'Laptop',
    price: 999.99,
    availableStock: 5,
  ));

  inventoryManager.addProduct(Product(
    id: 'PROD002',
    name: 'Mouse',
    price: 29.99,
    availableStock: 20,
  ));

  inventoryManager.printInventoryStatus();

  // Create multiple POS terminals
  final terminal1 = POSTerminal(
    terminalId: 'TERMINAL-1',
    inventoryManager: inventoryManager,
  );

  final terminal2 = POSTerminal(
    terminalId: 'TERMINAL-2',
    inventoryManager: inventoryManager,
  );

  final terminal3 = POSTerminal(
    terminalId: 'TERMINAL-3',
    inventoryManager: inventoryManager,
  );

  print('📱 Simulating concurrent sales from multiple terminals...\n');

  // Simulate concurrent sales of the same product
  final futures = [
    terminal1.processSale(
      productId: 'PROD001',
      quantity: 2,
      paymentSucceeds: true,
    ),
    terminal2.processSale(
      productId: 'PROD001',
      quantity: 2,
      paymentSucceeds: true,
    ),
    terminal3.processSale(
      productId: 'PROD001',
      quantity: 2,
      paymentSucceeds: false, // This payment will fail and rollback
    ),
  ];

  final results = await Future.wait(futures);

  print('\n📊 Sales Results:');
  print('Terminal 1: ${results[0] ? "✓ Success" : "✗ Failed"}');
  print('Terminal 2: ${results[1] ? "✓ Success" : "✗ Failed"}');
  print('Terminal 3: ${results[2] ? "✓ Success" : "✗ Failed"}');

  inventoryManager.printInventoryStatus();

  // Test overselling prevention
  print('\n🚫 Testing overselling prevention...');
  print('Attempting to sell remaining stock + 1...\n');

  final terminal4 = POSTerminal(
    terminalId: 'TERMINAL-4',
    inventoryManager: inventoryManager,
  );

  final product = inventoryManager.getProduct('PROD001')!;
  await terminal4.processSale(
    productId: 'PROD001',
    quantity: product.availableStock + 1, // Try to oversell
    paymentSucceeds: true,
  );

  inventoryManager.printInventoryStatus();

  // Test reservation timeout
  print('🕐 Testing reservation timeout (will auto-rollback)...\n');

  inventoryManager.addProduct(Product(
    id: 'PROD003',
    name: 'Keyboard',
    price: 49.99,
    availableStock: 10,
  ));

  // Create a reservation but don't confirm it (simulating abandoned cart)
  final timeoutReservation = await inventoryManager.reserveInventory(
    productId: 'PROD003',
    quantity: 3,
    terminalId: 'TERMINAL-5',
  );

  print('Created reservation: ${timeoutReservation.reservation?.reservationId}');
  print('Waiting for auto-cleanup... (this would normally take 30 seconds, but check logs)');

  inventoryManager.printInventoryStatus();

  // Clean up
  await Future.delayed(const Duration(seconds: 2));
  inventoryManager.dispose();

  print('\n✅ Demo completed!');
}