class Sale {
  final DateTime time;
  final double amount;

  Sale({required this.time, required this.amount});
}
class SalesTrendAnalyzer {
  final List<Sale> sales;

  SalesTrendAnalyzer(this.sales);

  /// DAILY TOTALS
  Map<String, double> dailyTrend() {
    final Map<String, double> result = {};

    for (var sale in sales) {
      final key =
          "${sale.time.year}-${sale.time.month.toString().padLeft(2, '0')}-${sale.time.day.toString().padLeft(2, '0')}";

      result[key] = (result[key] ?? 0) + sale.amount;
    }
    return result;
  }

  /// MONTHLY TOTALS
  Map<String, double> monthlyTrend() {
    final Map<String, double> result = {};

    for (var sale in sales) {
      final key =
          "${sale.time.year}-${sale.time.month.toString().padLeft(2, '0')}";

      result[key] = (result[key] ?? 0) + sale.amount;
    }
    return result;
  }

  /// PEAK HOUR
  int peakHour() {
    final Map<int, double> hourlySales = {};

    for (var sale in sales) {
      final hour = sale.time.hour;
      hourlySales[hour] = (hourlySales[hour] ?? 0) + sale.amount;
    }

    int peakHour = -1;
    double maxSales = 0;

    hourlySales.forEach((hour, total) {
      if (total > maxSales) {
        maxSales = total;
        peakHour = hour;
      }
    });

    return peakHour;
  }

  /// GROWTH %
  double growthPercentage(double previous, double current) {
    if (previous == 0) {
      return double.infinity; // industry-style handling
    }
    return ((current - previous) / previous) * 100;
  }
}
void main() {
  final sales = [
    Sale(time: DateTime(2024, 1, 1, 10, 15), amount: 500),
    Sale(time: DateTime(2024, 1, 1, 14, 40), amount: 1200),
    Sale(time: DateTime(2024, 1, 2, 11, 00), amount: 800),
    Sale(time: DateTime(2024, 2, 1, 10, 30), amount: 1500),
    Sale(time: DateTime(2024, 2, 1, 18, 45), amount: 700),
  ];

  final analyzer = SalesTrendAnalyzer(sales);

  print("📅 Daily Trend:");
  analyzer.dailyTrend().forEach((day, total) {
    print("$day → ₹$total");
  });

  print("\n📆 Monthly Trend:");
  analyzer.monthlyTrend().forEach((month, total) {
    print("$month → ₹$total");
  });

  final peak = analyzer.peakHour();
  print("\n⏰ Peak Sales Hour: $peak:00");

  final growth = analyzer.growthPercentage(1700, 2200);
  print("\n📈 Growth Percentage: ${growth.toStringAsFixed(2)}%");
}
