class Inventory {
  Map<String, List<Product>> stock = {};


  void addProduct(String category, Product product) {
    if (!stock.containsKey(category)) {
      stock[category] = [];
    }
    stock[category]!.add(product);
    print("${product.name} added to category $category");
  }


  void showInventory() {
    print("\n------ INVENTORY ------");
    stock.forEach((category, products) {
      print("Category: $category");
      for (var p in products) {
        print("  ${p.name} - Price: ${p.price} - Qty: ${p.quantity}");
      }
    });
    print("-----------------------");
  }
}

class Product {
  String name;
  double price;
  int _quantity; // encapsulated
  int threshold = 5;

  Product(this.name, this.price, this._quantity);

  int get quantity => _quantity;

  // Add stock
  void addStock(int qty) {
    if (qty > 0) {
      _quantity += qty;
      print("Stock added for $name. New quantity: $_quantity");
    }
  }


  void reduceStock(int qty) {
    if (qty <= _quantity) {
      _quantity -= qty;
      print("Stock reduced for $name. New quantity: $_quantity");


      if (_quantity <= threshold) {
        print("⚠ Low stock alert for $name");
      }
    } else {
      print("❌ Not enough stock for $name");
    }
  }
}

void main() {
  Inventory inventory = Inventory();


  Product p1 = Product("Laptop", 60000, 10);
  Product p2 = Product("Mobile", 20000, 3);
  Product p3 = Product("Rice", 60, 20);
  Product p4 = Product("Milk", 40, 2);


  inventory.addProduct("Electronics", p1);
  inventory.addProduct("Electronics", p2);
  inventory.addProduct("Food", p3);
  inventory.addProduct("Food", p4);


  inventory.showInventory();


  p2.reduceStock(1);
  p4.reduceStock(1);


  p2.addStock(5);


  p4.reduceStock(10);


  inventory.showInventory();
}
