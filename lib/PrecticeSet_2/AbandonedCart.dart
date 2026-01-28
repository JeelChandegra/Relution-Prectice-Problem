import 'dart:async';

class Cart {
  final String userId;
  DateTime lastActivity;
  int reminderCount = 0;
  bool converted = false;

  Cart(this.userId) : lastActivity = DateTime.now();

  void touch() {
    lastActivity = DateTime.now();
  }
}

class AbandonedCartSystem {
  final Map<String, Cart> carts = {};
  final Duration inactivityThreshold = Duration(seconds: 10);
  final int maxReminders = 3;

  Timer? scheduler;

  void startScheduler() {
    scheduler = Timer.periodic(Duration(seconds: 5), (_) {
      _checkAbandonedCarts();
    });
  }

  void stopScheduler() {
    scheduler?.cancel();
  }

  // User adds item to cart
  void addToCart(String userId) {
    carts.putIfAbsent(userId, () => Cart(userId));
    carts[userId]!.touch();
    print('User $userId added item to cart');
  }

  // User completes purchase
  void completePurchase(String userId) {
    final cart = carts[userId];
    if (cart == null) return;

    cart.converted = true;
    print(
        'User $userId converted after ${cart.reminderCount} reminder(s)');
  }

  void _checkAbandonedCarts() {
    final now = DateTime.now();

    for (final cart in carts.values) {
      if (cart.converted) continue;

      final inactiveTime = now.difference(cart.lastActivity);

      if (inactiveTime >= inactivityThreshold &&
          cart.reminderCount < maxReminders) {
        cart.reminderCount++;
        _sendReminder(cart);
      }
    }
  }

  void _sendReminder(Cart cart) {
    print(
        'Reminder ${cart.reminderCount} sent to user ${cart.userId}');
  }
}

void main() async {
  final system = AbandonedCartSystem();
  system.startScheduler();

  // Simulate users
  system.addToCart('user1');
  system.addToCart('user2');


  Future.delayed(Duration(seconds: 25), () {
    system.completePurchase('user1');
  });

  // Keep CLI alive
  system._checkAbandonedCarts();
  await Future.delayed(Duration(seconds: 40));
  system.stopScheduler();
}
