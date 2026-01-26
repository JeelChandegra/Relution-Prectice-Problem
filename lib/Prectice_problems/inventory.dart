import 'dart:io';

class Inventory {
  Map<String, List<Product>> stock = {};

  void addProduct(String category, Product product) {
    if (!stock.containsKey(category)) {
      stock[category] = [];
    }
    stock[category]!.add(product);
    print("Product added successfully!");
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

  Product? findProduct(String category, String name) {
    if (!stock.containsKey(category)) return null;

    for (var p in stock[category]!) {
      if (p.name == name) return p;
    }
    return null;
  }
}

class Product {
  String name;
  double price;
  int _quantity;
  int threshold = 5;

  Product(this.name, this.price, this._quantity);

  int get quantity => _quantity;

  void addStock(int qty) {
    if (qty > 0) {
      _quantity += qty;
      print("Stock added. New quantity: $_quantity");
    }
  }

  void reduceStock(int qty) {
    if (qty <= _quantity) {
      _quantity -= qty;
      print("Stock reduced. New quantity: $_quantity");

      if (_quantity <= threshold) {
        print("⚠ Low stock alert for $name");
      }
    } else {
      print("❌ Not enough stock available");
    }
  }
}

void main() {
  Inventory inventory = Inventory();

  while (true) {
    print("""
===== Inventory Menu =====
1. Add Product
2. Add Stock
3. Reduce Stock
4. Show Inventory
5. Exit
Enter choice:
""");

    int choice = int.parse(stdin.readLineSync()!);

    if (choice == 1) {
      print("Enter category:");
      String category = stdin.readLineSync()!;

      print("Enter product name:");
      String name = stdin.readLineSync()!;

      print("Enter price:");
      double price = double.parse(stdin.readLineSync()!);

      print("Enter quantity:");
      int qty = int.parse(stdin.readLineSync()!);

      inventory.addProduct(category, Product(name, price, qty));
    }

    else if (choice == 2) {
      print("Enter category:");
      String category = stdin.readLineSync()!;

      print("Enter product name:");
      String name = stdin.readLineSync()!;

      Product? p = inventory.findProduct(category, name);

      if (p == null) {
        print("Product not found!");
      } else {
        print("Enter quantity to add:");
        int qty = int.parse(stdin.readLineSync()!);
        p.addStock(qty);
      }
    }

    else if (choice == 3) {
      print("Enter category:");
      String category = stdin.readLineSync()!;

      print("Enter product name:");
      String name = stdin.readLineSync()!;

      Product? p = inventory.findProduct(category, name);

      if (p == null) {
        print("Product not found!");
      } else {
        print("Enter quantity to reduce:");
        int qty = int.parse(stdin.readLineSync()!);
        p.reduceStock(qty);
      }
    }

    else if (choice == 4) {
      inventory.showInventory();
    }

    else if (choice == 5) {
      print("Exiting...");
      break;
    }

    else {
      print("Invalid choice!");
    }
  }
}
