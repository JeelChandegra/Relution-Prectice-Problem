class Order {
  final String food;
  final int quantity;
  final int price;

  Order(this.food, this.quantity, this.price);
}

class Restaurant {
  final List<Order> orders = [];

  double total = 0;
  double service = 0.2; // 20%
  double tax = 0.3;     // 30%

  void generateBill() {
    total = 0;

    // Calculate subtotal
    for (var n in orders) {
      total += n.price * n.quantity;
    }

    double taxAmount = total * tax;
    double serviceAmount = total * service;
    double finalTotal = total + taxAmount + serviceAmount;

    // Print invoice
    print("------ BILL ------");
    for (var n in orders) {
      print("${n.food}  ${n.quantity} x ${n.price} = ${n.quantity * n.price}");
    }

    print("------------------");
    print("Subtotal : $total");
    print("Tax      : $taxAmount");
    print("Service  : $serviceAmount");
    print("------------------");
    print("Final Total : $finalTotal");
  }
}

void main() {
  Restaurant r = Restaurant();

  r.orders.add(Order("Pizza", 2, 200));
  r.orders.add(Order("Burger", 1, 150));
  r.orders.add(Order("Pasta", 1, 180));

  r.generateBill();
}
