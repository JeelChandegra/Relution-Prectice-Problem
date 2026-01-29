enum TransactionType {
  credit,
  debit,
  cashbackCredit,
  cashbackUsed,
  cashbackExpired,
}

class Transaction {
  final int amount;
  final TransactionType type;
  final String reason;
  final DateTime date;

  Transaction(this.amount, this.type, this.reason, this.date);
}

class Cashback {
  int amount;
  final DateTime expiryDate;

  Cashback(this.amount, this.expiryDate);
}

class Wallet {
  final List<Transaction> transactions = [];
  final List<Cashback> activeCashbacks = [];

  int get walletBalance {
    int total = 0;
    for (var t in transactions) {
      if (t.type == TransactionType.credit) {
        total += t.amount;
      } else if (t.type == TransactionType.debit) {
        total -= t.amount;
      }

    }
    return total;
  }


  int get cashbackBalance {
    _expireCashbacks();
    int total = 0;
    for (var cb in activeCashbacks) {
      total += cb.amount;
    }
    return total;
  }


  int get totalBalance => walletBalance + cashbackBalance;

  void addCredit(int amount, String reason) {
    if (amount <= 0) {
      throw Exception("Credit amount must be positive");
    }

    transactions.add(
      Transaction(amount, TransactionType.credit, reason, DateTime.now()),
    );
  }


  void addCashback(int amount, int validSeconds) {
    if (amount <= 0) {
      throw Exception("Cashback amount must be positive");
    }

    final expiry = DateTime.now().add(Duration(seconds: validSeconds));
    activeCashbacks.add(Cashback(amount, expiry));

    transactions.add(
      Transaction(
        amount,
        TransactionType.cashbackCredit,
        "Cashback credited (valid till ${_formatDate(expiry)})",
        DateTime.now(),
      ),
    );
  }


  void addDebit(int amount, String reason) {
    if (amount <= 0) {
      throw Exception("Debit amount must be positive");
    }

    _expireCashbacks();

    int remaining = amount;


    for (var cb in List<Cashback>.from(activeCashbacks)) {
      if (remaining <= 0) break;

      int used = remaining > cb.amount ? cb.amount : remaining;
      cb.amount -= used;
      remaining -= used;

      transactions.add(
        Transaction(
          used,
          TransactionType.cashbackUsed,
          "Cashback used for: $reason",
          DateTime.now(),
        ),
      );

      if (cb.amount == 0) {
        activeCashbacks.remove(cb);
      }
    }

    // Step 2: Use wallet balance for remaining amount
    if (remaining > 0) {
      if (walletBalance < remaining) {
        throw Exception(
            "Insufficient balance!\n"
                "Required: $amount\n"
                "Available: Wallet = $walletBalance, Cashback = ${amount - remaining}\n"
                "Shortfall: $remaining"
        );
      }

      transactions.add(
        Transaction(remaining, TransactionType.debit, reason, DateTime.now()),
      );
    }
  }

  // ---------------- CASHBACK EXPIRY ----------------
  void _expireCashbacks() {
    final now = DateTime.now();

    for (var cb in List<Cashback>.from(activeCashbacks)) {
      if (cb.expiryDate.isBefore(now) || cb.expiryDate.isAtSameMomentAs(now)) {
        activeCashbacks.remove(cb);
        transactions.add(
          Transaction(
            cb.amount,
            TransactionType.cashbackExpired,
            "Cashback expired",
            now,
          ),
        );
      }
    }
  }

  // ---------------- WALLET STATEMENT ----------------
  void printStatement() {
    print("\n" + "=" * 70);
    print("${" " * 25}WALLET STATEMENT");
    print("=" * 70);
    print("${"Date & Time".padRight(20)} | ${"Type".padRight(18)} | ${"Amount".padRight(8)} | Reason");
    print("-" * 70);

    for (var t in transactions) {
      String dateStr = _formatDate(t.date).padRight(20);
      String typeStr = _formatType(t.type).padRight(18);
      String amountStr = t.amount.toString().padRight(8);

      print("$dateStr | $typeStr | $amountStr | ${t.reason}");
    }

    print("-" * 70);
    print("Wallet Balance:     ₹${walletBalance}");
    print("Cashback Balance:   ₹${cashbackBalance}");
    print("Total Balance:      ₹${totalBalance}");
    print("Active Cashbacks:   ${activeCashbacks.length}");

    if (activeCashbacks.isNotEmpty) {
      print("\nActive Cashback Details:");
      for (int i = 0; i < activeCashbacks.length; i++) {
        var cb = activeCashbacks[i];
        print("  ${i + 1}. Amount: ₹${cb.amount}, Expires: ${_formatDate(cb.expiryDate)}");
      }
    }

    print("=" * 70 + "\n");
  }

  // Helper method to format dates
  String _formatDate(DateTime date) {
    return "${date.day.toString().padLeft(2, '0')}-${date.month.toString().padLeft(2, '0')}-${date.year} "
        "${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}:${date.second.toString().padLeft(2, '0')}";
  }

  // Helper method to format transaction types
  String _formatType(TransactionType type) {
    switch (type) {
      case TransactionType.credit:
        return "Credit";
      case TransactionType.debit:
        return "Debit";
      case TransactionType.cashbackCredit:
        return "Cashback Credit";
      case TransactionType.cashbackUsed:
        return "Cashback Used";
      case TransactionType.cashbackExpired:
        return "Cashback Expired";
    }
  }
}

void main() {
  final wallet = Wallet();

  print("📱 Digital Wallet Demo\n");

  // Scenario 1: Add money to wallet
  print("1️⃣ Adding ₹1000 to wallet...");
  wallet.addCredit(1000, "Initial wallet top-up");
  wallet.printStatement();


  print("2️⃣ Spending ₹200 (send to friend)...");
  wallet.addDebit(200, "Send to friend");
  wallet.printStatement();

  // Scenario 3: Receive cashback
  print("3️⃣ Receiving ₹200 cashback (valid for 10 seconds)...");
  wallet.addCashback(200, 10);
  wallet.printStatement();

  // Scenario 4: Make purchase using cashback
  print("4️⃣ Ordering food for ₹150 (will use cashback first)...");
  wallet.addDebit(150, "Food order");
  wallet.printStatement();

  // Scenario 5: Another purchase
  print("5️⃣ Buying coffee for ₹50 (will use remaining cashback)...");
  wallet.addDebit(50, "Coffee");
  wallet.printStatement();

  // Scenario 6: Try to spend more than available
  print("6️⃣ Trying to spend ₹1000 (more than wallet balance)...");
  try {
    wallet.addDebit(1000, "Expensive purchase");
  } catch (e) {
    print(" Error: $e\n");
  }

  // Scenario 7: Wait for cashback to expire (simulation)
  print("7️⃣ Simulating cashback expiry...");

  wallet.addCashback(100, 0);
  Future.delayed(Duration(milliseconds: 100), () {
    wallet.addDebit(10, "Small purchase after expiry");
    wallet.printStatement();
  });
}