class Product {
  String name;
  double price;
  int quantity;

  Product(this.name, this.price, this.quantity);
}

class ShoppingCart {
  List<Product> cart = [];


  void addProduct(Product product) {
    cart.add(product);
  }


  void removeProduct(String name) {
    cart.removeWhere((product) => product.name == name);
  }

  // Calculate Subtotal
  double calculateSubtotal() {
    double subtotal = 0;
    for (var product in cart) {
      subtotal += product.price * product.quantity;
    }
    return subtotal;
  }


  double calculateDiscount(double subtotal) {
    if (subtotal >= 10000) {
      return subtotal * 0.20; // 20% discount
    } else if (subtotal >= 5000) {
      return subtotal * 0.10; // 10% discount
    } else {
      return 0;
    }
  }

  double calculateGST(double amountAfterDiscount) {
    return amountAfterDiscount * 0.18;
  }


  void generateInvoice() {
    print("-------- INVOICE --------");

    for (var product in cart) {
      double total = product.price * product.quantity;
      print("${product.name}  ${product.price} x ${product.quantity} = $total");
    }

    double subtotal = calculateSubtotal();
    double discount = calculateDiscount(subtotal);
    double afterDiscount = subtotal - discount;
    double gst = calculateGST(afterDiscount);
    double finalAmount = afterDiscount + gst;

    print("-------------------------");
    print("Subtotal : $subtotal");
    print("Discount : $discount");
    print("GST (18%): $gst");
    print("-------------------------");
    print("Final Amount : $finalAmount");
    print("-------------------------");
  }
}

void main() {
  ShoppingCart cart = ShoppingCart();

  // Static products
  Product p1 = Product("Shoes", 2000, 2);
  Product p2 = Product("Shirt", 1000, 1);
  Product p3 = Product("Watch", 5000, 1);

  // Add products to cart
  cart.addProduct(p1);
  cart.addProduct(p2);
  cart.addProduct(p3);

  // Remove one product
  cart.removeProduct("Shirt");

  // Generate invoice
  cart.generateInvoice();
}
