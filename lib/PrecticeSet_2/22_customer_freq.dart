class Order {
  final DateTime date;
  final double amount;

  Order({required this.date, required this.amount});
}
class CLVCalculator {
  final List<Order> orders;

  CLVCalculator(this.orders);


  double purchaseFrequency() {
    if (orders.isEmpty) return 0;

    orders.sort((a, b) => a.date.compareTo(b.date));

    final first = orders.first.date;
    final last = orders.last.date;

    final days = last.difference(first).inDays + 1;
    final years = days / 365;

    return orders.length / years;
  }


  double averageOrderValue() {
    if (orders.isEmpty) return 0;

    final totalRevenue =
    orders.fold(0.0, (sum, order) => sum + order.amount);

    return totalRevenue / orders.length;
  }


  double retentionScore(
      {required int customersAtStart, required int customersAtEnd}) {
    if (customersAtStart == 0) return 0;
    return customersAtEnd / customersAtStart;
  }


  double calculateCLV({
    required double retention,
  }) {
    final frequency = purchaseFrequency();
    final aov = averageOrderValue();

    return frequency * aov * retention;
  }
}
void main() {
  final orders = [
    Order(date: DateTime(2023, 1, 10), amount: 2000),
    Order(date: DateTime(2023, 2, 15), amount: 1500),
    Order(date: DateTime(2023, 3, 20), amount: 2500),
    Order(date: DateTime(2023, 5, 5), amount: 3000),
    Order(date: DateTime(2023, 7, 12), amount: 1800),
  ];

  final calculator = CLVCalculator(orders);

  final frequency = calculator.purchaseFrequency();
  final aov = calculator.averageOrderValue();

  final retention =
  calculator.retentionScore(customersAtStart: 100, customersAtEnd: 80);

  final clv = calculator.calculateCLV(retention: retention);

  print("📊 Customer Lifetime Value Report");
  print("--------------------------------");
  print("Purchase Frequency : ${frequency.toStringAsFixed(2)} orders/year");
  print("Average Order Value: ₹${aov.toStringAsFixed(2)}");
  print("Retention Score    : ${retention.toStringAsFixed(2)}");
  print("CLV                : ₹${clv.toStringAsFixed(2)}");
}
