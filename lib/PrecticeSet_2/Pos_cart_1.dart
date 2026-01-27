class Item {
  final String name;
  final double price;
  final int quantity;
  final String category;

  Item(this.name, this.price, this.quantity, this.category);
}

class CartEngine {
  final List<Item> items = [];

  final Map<String, double> taxRates = {
    'electronic': 0.10,
    'grocery': 0.05,
    'clothing': 0.12,
  };


  final Map<String, double> categoryDiscounts = {
    'electronic': 0.05, // 5% off
    'grocery': 0.02,    // 2% off
    'clothing': 0.10,   // 10% off
  };

  final double flatDiscount = 100; // ₹100 flat discount if eligible

  void addItem(Item item) {
    items.add(item);
  }


  double calculateSubtotal() {
    double subtotal = 0;
    for (var item in items) {
      subtotal += item.price * item.quantity;
    }
    return subtotal;
  }


  double calculateDiscount() {
    double totalDiscount = 0;

    for (var item in items) {
      double itemTotal = item.price * item.quantity;

      // Category-based percentage discount
      double categoryRate = categoryDiscounts[item.category] ?? 0;
      double categoryDiscount = itemTotal * categoryRate;


      double quantityDiscount = item.quantity >= 3 ? flatDiscount : 0;


      double itemDiscount =
      (categoryDiscount + quantityDiscount).clamp(0, itemTotal);

      totalDiscount += itemDiscount;
    }

    return totalDiscount;
  }


  double calculateTax() {
    double totalTax = 0;

    for (var item in items) {
      double itemTotal = item.price * item.quantity;


      double discountRate = categoryDiscounts[item.category] ?? 0;
      double categoryDiscount = itemTotal * discountRate;
      double quantityDiscount = item.quantity >= 3 ? flatDiscount : 0;

      double itemDiscount =
      (categoryDiscount + quantityDiscount).clamp(0, itemTotal);


      double taxableAmount = itemTotal - itemDiscount;


      double taxRate = taxRates[item.category] ?? 0;

      totalTax += taxableAmount * taxRate;
    }

    return totalTax;
  }



  double calculateNetPayable() {
    double subtotal = calculateSubtotal();
    double discount = calculateDiscount();
    double tax = calculateTax();

    double netPayable = subtotal - discount + tax;

    return netPayable.roundToDouble();
  }


  void showBill() {
    double subtotal = calculateSubtotal();
    double discount = calculateDiscount();
    double tax = calculateTax();
    double netPayable = calculateNetPayable();

    print('--------- BILL ---------');
    print('Subtotal  : ₹${subtotal.toStringAsFixed(2)}');
    print('Discount  : -₹${discount.toStringAsFixed(2)}');
    print('Tax       : ₹${tax.toStringAsFixed(2)}');
    print('------------------------');
    print('Net Pay   : ₹${netPayable.toStringAsFixed(2)}');
  }
}

void main() {
  CartEngine cart = CartEngine();

  cart.addItem(Item('Phone', 10000, 2, 'electronic'));
  cart.addItem(Item('Cola', 50, 3, 'grocery'));
  cart.addItem(Item('Shirt', 1500, 1, 'clothing'));

  cart.showBill();
}
