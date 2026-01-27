
class Product {
  final String name;
  final String category;
  final int price;

  Product(this.name, this.category, this.price);
}


class User {
  final String userId;
  final bool isNewUser;
  final bool isVip;

  User(this.userId, this.isNewUser, this.isVip);
}


enum DiscountType { percentage, flat }

class Coupon {
  final String name;
  final bool expired;
  final int minValue;
  final bool stackable;
  final DiscountType discountType;
  final double discountValue;
  final List<String> excludedCategories;
  final bool vipOnly;

  Coupon(
      this.name,
      this.expired,
      this.minValue,
      this.stackable,
      this.discountType,
      this.discountValue,
      this.excludedCategories,
      this.vipOnly,
      );
}


class Cart {
  List<Product> products = [];
  List<Coupon> appliedCoupons = [];

  int get totalAmount {
    return products.fold(0, (sum, p) => sum + p.price);
  }
}

class CouponEngine {
  double applyCoupon({
    required Cart cart,
    required User user,
    required Coupon coupon,
  }) {

    if (coupon.expired) {
      throw 'Coupon expired';
    }

    if (cart.totalAmount < coupon.minValue) {
      throw 'Minimum cart value not met';
    }


    if (coupon.vipOnly && !user.isVip) {
      throw 'Coupon is VIP only';
    }


    if (!coupon.stackable && cart.appliedCoupons.isNotEmpty) {
      throw 'Coupon is not stackable';
    }

    if (coupon.discountType == DiscountType.percentage) {
      bool alreadyHasPercentage = cart.appliedCoupons.any(
            (c) => c.discountType == DiscountType.percentage,
      );
      if (alreadyHasPercentage) {
        throw 'Only one percentage coupon allowed';
      }
    }


    int eligibleAmount = cart.products
        .where(
          (p) => !coupon.excludedCategories.contains(p.category),
    )
        .fold(0, (sum, p) => sum + p.price);

    if (eligibleAmount == 0) {
      throw 'No eligible items for this coupon';
    }


    double discount;
    if (coupon.discountType == DiscountType.percentage) {
      discount = eligibleAmount * coupon.discountValue;
    } else {
      discount = coupon.discountValue;
    }


    if (discount > cart.totalAmount) {
      discount = cart.totalAmount.toDouble();
    }


    cart.appliedCoupons.add(coupon);
    return discount;
  }
}


void main() {
  // User
  User user = User('U001', true, true);

  // Cart
  Cart cart = Cart();
  cart.products.add(Product('Shoes', 'fashion', 5000));
  cart.products.add(Product('Phone', 'electronic', 8000));
  cart.products.add(Product('Watch', 'fashion', 3000));

  // Coupons
  Coupon coupon1 = Coupon(
    'JEEL101',
    false,
    10000,
    false,
    DiscountType.percentage,
    0.20,
    ['electronic'],
    true,
  );

  Coupon coupon2 = Coupon(
    'JEEL102',
    false,
    5000,
    true,
    DiscountType.flat,
    1000,
    [],
    false,
  );

  CouponEngine engine = CouponEngine();

  try {
    double d1 = engine.applyCoupon(
      cart: cart,
      user: user,
      coupon: coupon1,
    );
    print('Applied JEEL101 → Discount ₹$d1');
  } catch (e) {
    print('JEEL101 failed → $e');
  }

  try {
    double d2 = engine.applyCoupon(
      cart: cart,
      user: user,
      coupon: coupon2,
    );
    print('Applied JEEL102 → Discount ₹$d2');
  } catch (e) {
    print('JEEL102 failed → $e');
  }

  print('\nFinal Cart Amount: ₹${cart.totalAmount}');
  print(
    'Applied Coupons: ${cart.appliedCoupons.map((c) => c.name).toList()}',
  );
}
