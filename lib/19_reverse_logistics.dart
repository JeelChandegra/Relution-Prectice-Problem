enum ReturnReason {
  damaged,
  wrongItem,
  notLiked,
  expired,
}

enum ItemCondition {
  newItem,
  used,
  broken,
}

class ReturnResult {
  final bool restock;
  final double refundAmount;

  ReturnResult({required this.restock, required this.refundAmount});

  @override
  String toString() {
    return "Restock: $restock | Refund: ₹$refundAmount";
  }
}

class ReturnProcessor {
  ReturnResult processReturn({
    required ReturnReason reason,
    required ItemCondition condition,
    required double itemPrice,
  }) {
    bool restock = false;
    double refund = 0;

    // Step 1: Restock vs Scrap logic
    if (condition == ItemCondition.newItem &&
        reason != ReturnReason.expired) {
      restock = true;
    }

    // Step 2: Refund processing
    switch (reason) {
      case ReturnReason.wrongItem:
        refund = itemPrice; // full refund
        break;

      case ReturnReason.damaged:
        refund = itemPrice * 0.8; // partial refund
        break;

      case ReturnReason.notLiked:
        refund = itemPrice * 0.5; // partial refund
        break;

      case ReturnReason.expired:
        refund = 0; // no refund
        break;
    }

    return ReturnResult(restock: restock, refundAmount: refund);
  }
}

void main() {
  final processor = ReturnProcessor();

  final result1 = processor.processReturn(
    reason: ReturnReason.wrongItem,
    condition: ItemCondition.newItem,
    itemPrice: 1000,
  );

  final result2 = processor.processReturn(
    reason: ReturnReason.damaged,
    condition: ItemCondition.broken,
    itemPrice: 2000,
  );

  print(result1);
  print(result2);
}
