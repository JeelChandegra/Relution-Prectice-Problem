class Delivery {
  final String orderId;
  final DateTime orderTime;
  final Duration sla;
  final DateTime deliveredAt;

  Delivery(this.orderId, this.orderTime, this.sla, this.deliveredAt);
}

class SlaResult {
  final String orderId;
  final bool breached;
  final Duration delay;
  final String delayType;
  final double penalty;

  SlaResult(
      this.orderId, this.breached, this.delay, this.delayType, this.penalty);
}

class SlaAnalyzer {
  SlaResult analyze(Delivery delivery) {
    final expectedTime = delivery.orderTime.add(delivery.sla);
    final delay = delivery.deliveredAt.difference(expectedTime);

    // If delivered on time
    if (delay.inMinutes <= 0) {
      return SlaResult(
        delivery.orderId,
        false,
        Duration.zero,
        "On Time",
        0,
      );
    }

    // Delay classification
    String delayType;
    double penalty;

    if (delay.inHours <= 2) {
      delayType = "Minor";
      penalty = 0;
    } else if (delay.inHours <= 24) {
      delayType = "Major";
      penalty = 50;
    } else {
      delayType = "Critical";
      penalty = 200;
    }

    return SlaResult(
      delivery.orderId,
      true,
      delay,
      delayType,
      penalty,
    );
  }
}

void main() {
  final analyzer = SlaAnalyzer();

  final deliveries = [
    Delivery(
      "ORD-1",
      DateTime.now().subtract(Duration(hours: 26)),
      Duration(hours: 24),
      DateTime.now().subtract(Duration(hours: 23)),
    ),
    Delivery(
      "ORD-2",
      DateTime.now().subtract(Duration(hours: 30)),
      Duration(hours: 24),
      DateTime.now(),
    ),
    Delivery(
      "ORD-3",
      DateTime.now().subtract(Duration(hours: 60)),
      Duration(hours: 24),
      DateTime.now(),
    ),
  ];

  for (final d in deliveries) {
    final result = analyzer.analyze(d);

    print(
        "Order: ${result.orderId}, Breached: ${result.breached}, "
            "Delay: ${result.delay.inHours}h, "
            "Type: ${result.delayType}, "
            "Penalty: ₹${result.penalty}");
  }
}
