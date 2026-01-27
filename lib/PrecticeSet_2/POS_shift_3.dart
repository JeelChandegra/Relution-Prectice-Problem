class Bank {
  int openingCash = 0;
  int closingCash = 0;

  int cashSales = 0;
  int cardSales = 0;

  List<Transaction> tran = [];

  // OPEN SHIFT
  void openShift(int cash) {
    openingCash = cash;
    cashSales = 0;
    cardSales = 0;
    tran.clear();
    print("Shift opened with cash: $openingCash");
  }

  // SELL / ADD TRANSACTION
  void sell(Transaction t) {
    tran.add(t);

    if (t.type == "CASH") {
      cashSales += t.amount;
    } else {
      cardSales += t.amount;
    }
  }

  // CLOSE SHIFT
  void closeShift(int cashCounted) {
    closingCash = cashCounted;
  }

  // SUMMARY PER SHIFT
  void summary() {
    int totalSales = cashSales + cardSales;
    int expectedCash = openingCash + cashSales;
    int cashDifference = closingCash - expectedCash;

    print("\n----- SHIFT SUMMARY -----");
    print("Opening Cash   : $openingCash");
    print("Cash Sales     : $cashSales");
    print("Card Sales     : $cardSales");
    print("Total Sales    : $totalSales");
    print("Closing Cash   : $closingCash");
    print("Expected Cash  : $expectedCash");
    print("Cash Difference: $cashDifference");

    if (cashDifference == 0) {
      print("Status         : Balanced");
    } else if (cashDifference > 0) {
      print("Status         : Excess Cash");
    } else {
      print("Status         : Short Cash");
    }
    print("--------------------------");
  }
}

class Transaction {
  final String type; // CASH / CARD
  final int amount;

  Transaction(this.type, this.amount);
}
void main() {
  Bank bank = Bank();

  // Opening shift
  bank.openShift(5000);


  bank.sell(Transaction("CASH", 1000));
  bank.sell(Transaction("CARD", 1500));
  bank.sell(Transaction("CASH", 500));


  bank.closeShift(6500);


  bank.summary();
}
