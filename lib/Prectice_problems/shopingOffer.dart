import 'dart:io';

class CartItem {
  final String name;
  final double price;
  final int quantity;

  CartItem(this.name, this.price, this.quantity);
}

class OfferResult {
  final String offerName;
  final double finalPrice;

  OfferResult(this.offerName, this.finalPrice);
}

class ShoppingOfferEngine {
  final List<CartItem> cart;

  ShoppingOfferEngine(this.cart);

  double calculateCartTotal() {
    return cart.fold(
        0, (sum, item) => sum + item.price * item.quantity);
  }

  OfferResult buyTwoGetOneFree() {
    double total = calculateCartTotal();
    double discount = 0;

    for (var item in cart) {
      int freeItems = item.quantity ~/ 3;
      discount += freeItems * item.price;
    }

    return OfferResult("Buy 2 Get 1 Free", total - discount);
  }

  OfferResult percentageDiscount(double percent) {
    double total = calculateCartTotal();
    double discount = total * percent / 100;
    return OfferResult("$percent% Off", total - discount);
  }

  OfferResult fixedDiscount(double amount) {
    double total = calculateCartTotal();
    double finalPrice = total - amount;
    return OfferResult(
        "\$${amount} Off", finalPrice < 0 ? 0 : finalPrice);
  }

  OfferResult applyBestOffer(double percent, double fixed) {
    List<OfferResult> offers = [
      buyTwoGetOneFree(),
      percentageDiscount(percent),
      fixedDiscount(fixed),
    ];

    offers.sort((a, b) => a.finalPrice.compareTo(b.finalPrice));
    return offers.first;
  }
}

void main() {
  List<CartItem> cart = [];

  print("How many items do you want to add?");
  int itemCount = int.parse(stdin.readLineSync()!);

  for (int i = 0; i < itemCount; i++) {
    print("\nEnter item name:");
    String name = stdin.readLineSync()!;

    print("Enter item price:");
    double price = double.parse(stdin.readLineSync()!);

    print("Enter item quantity:");
    int quantity = int.parse(stdin.readLineSync()!);

    cart.add(CartItem(name, price, quantity));
  }

  print("\nEnter percentage discount:");
  double percent = double.parse(stdin.readLineSync()!);

  print("Enter fixed discount amount:");
  double fixed = double.parse(stdin.readLineSync()!);

  ShoppingOfferEngine engine = ShoppingOfferEngine(cart);

  double originalTotal = engine.calculateCartTotal();
  OfferResult bestOffer = engine.applyBestOffer(percent, fixed);

  print("\n--- BILL SUMMARY ---");
  print("Original Total: \$${originalTotal}");
  print("Best Offer Applied: ${bestOffer.offerName}");
  print("Final Payable Price: \$${bestOffer.finalPrice}");
}
