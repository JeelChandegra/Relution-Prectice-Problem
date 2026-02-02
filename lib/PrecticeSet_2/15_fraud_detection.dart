class Transaction {
  final String userId;
  final double amount;
  final DateTime time;
  final String location;

  Transaction(this.userId, this.amount, this.time, this.location);
}

class FraudResult {
  final Transaction transaction;
  final int riskScore;
  final List<String> reasons;

  FraudResult(this.transaction, this.riskScore, this.reasons);
}

class FraudDetector {
  final List<Transaction> history = [];

  FraudResult analyze(Transaction tx) {
    int risk = 0;
    List<String> reasons = [];

    // ---- Rule 1: Rapid purchases ----
    final recentTxs = history.where((t) =>
    t.userId == tx.userId &&
        tx.time.difference(t.time).inMinutes <= 2);

    if (recentTxs.length >= 3) {
      risk += 30;
      reasons.add("Rapid purchases detected");
    }

    // ---- Rule 2: High-value anomaly ----
    final userTxs =
    history.where((t) => t.userId == tx.userId).toList();

    if (userTxs.isNotEmpty) {
      final avgAmount = userTxs
          .map((t) => t.amount)
          .reduce((a, b) => a + b) /
          userTxs.length;

      if (tx.amount > avgAmount * 5) {
        risk += 40;
        reasons.add("High-value anomaly");
      }
    }

    // ---- Rule 3: Geo mismatch ----
    final lastTx = history
        .where((t) => t.userId == tx.userId)
        .toList()
        .lastOrNull;

    if (lastTx != null &&
        lastTx.location != tx.location &&
        tx.time.difference(lastTx.time).inMinutes < 60) {
      risk += 50;
      reasons.add("Geo location mismatch");
    }

    history.add(tx);

    return FraudResult(tx, risk, reasons);
  }
}

// Helper extension
extension LastOrNull<T> on List<T> {
  T? get lastOrNull => isEmpty ? null : last;
}

void main() {
  final detector = FraudDetector();

  final transactions = [
    Transaction("user1", 500, DateTime.now().subtract(Duration(minutes: 10)), "India"),
    Transaction("user1", 600, DateTime.now().subtract(Duration(minutes: 8)), "India"),
    Transaction("user1", 550, DateTime.now().subtract(Duration(minutes: 6)), "India"),
    Transaction("user1", 30000, DateTime.now(), "USA"),
  ];

  for (final tx in transactions) {
    final result = detector.analyze(tx);

    print(
        "Amount: ₹${tx.amount}, Risk: ${result.riskScore}, Reasons: ${result.reasons}");
  }
}
