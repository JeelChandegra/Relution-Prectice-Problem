class Saller {
  final String name;
  List<Item> items = [];
  List<Bought> bought = [];

  double profit = 0;
  double commissionRate; // vendor-specific slab

  Saller(this.name, this.items, this.commissionRate);

  void profit_total() {
    profit = 0;

    for (var b in bought) {
      Item? item = items.firstWhere(
            (i) => i.name == b.name,
        orElse: () => Item('', 0, 0),
      );

      if (item.name.isNotEmpty) {
        profit += item.price * b.quantity;
      }
    }
  }
}

class Bought {
  final String name;
  final int quantity;

  Bought(this.name, this.quantity);
}

class Item {
  final String name;
  final int quantity;
  final int price;

  Item(this.name, this.quantity, this.price);
}

class Engine {
  List<Saller> saller = [];

  double platformFee = 150;
  double taxRate = 0.18; // tax on commission

  void generateSettlementReport() {
    for (var seller in saller) {
      seller.profit_total();

      double gross = seller.profit;
      double commission = gross * seller.commissionRate;
      double taxOnCommission = commission * taxRate;

      double payout =
          gross - commission - taxOnCommission - platformFee;

      print('\n--- Settlement Report ---');
      print('Seller Name        : ${seller.name}');
      print('Gross Sales        : ₹$gross');
      print(
          'Commission (${(seller.commissionRate * 100).toInt()}%) : ₹${commission.toStringAsFixed(2)}');
      print('Tax on Commission  : ₹${taxOnCommission.toStringAsFixed(2)}');
      print('Platform Fee       : ₹$platformFee');
      print('-----------------------------');
      print('Final Payout       : ₹${payout.toStringAsFixed(2)}');
    }
  }
}

void main() {
  Saller sellerA = Saller(
    'Seller A',
    [
      Item('Shoes', 10, 2000),
      Item('Shirt', 20, 1000),
    ],
    0.10, // 10% commission slab
  );

  sellerA.bought.add(Bought('Shoes', 2));
  sellerA.bought.add(Bought('Shirt', 1));

  Saller sellerB = Saller(
    'Seller B',
    [
      Item('Phone', 5, 15000),
      Item('Cover', 30, 500),
    ],
    0.15, // 15% commission slab
  );

  sellerB.bought.add(Bought('Phone', 1));
  sellerB.bought.add(Bought('Cover', 2));

  Engine engine = Engine();
  engine.saller.add(sellerA);
  engine.saller.add(sellerB);

  engine.generateSettlementReport();
}
