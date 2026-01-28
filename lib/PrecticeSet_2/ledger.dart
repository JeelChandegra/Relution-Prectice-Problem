class Entry {
  final String account;
  final int debit;
  final int credit;

  Entry(this.account, {this.debit = 0, this.credit = 0});
}

class Transaction {
  final String description;
  final List<Entry> entries;

  Transaction(this.description, this.entries);
}

class AccountingSystem {
  final List<Transaction> _transactions = [];

  // Add a transaction (must be balanced)
  void addTransaction(String description, List<Entry> entries) {
    int totalDebit = 0;
    int totalCredit = 0;

    for (var e in entries) {
      totalDebit += e.debit;
      totalCredit += e.credit;
    }

    if (totalDebit != totalCredit) {
      throw Exception('Transaction not balanced');
    }

    _transactions.add(Transaction(description, entries));
  }

  // Ledger balances
  Map<String, int> getLedgerBalances() {
    final Map<String, int> balances = {};

    for (var txn in _transactions) {
      for (var e in txn.entries) {
        balances[e.account] =
            (balances[e.account] ?? 0) + e.debit - e.credit;
      }
    }
    return balances;
  }

  // Pretty ledger print
  void printLedger() {
    final balances = getLedgerBalances();

    print('\nACCOUNT           BALANCE');
    print('-------------------------');

    balances.forEach((account, balance) {
      print(
        account.padRight(18) +
            balance.toString().padLeft(7),
      );
    });
  }

  // Pretty trial balance print
  void printTrialBalance() {
    final balances = getLedgerBalances();

    int totalDebit = 0;
    int totalCredit = 0;

    print('\nACCOUNT           DEBIT      CREDIT');
    print('-----------------------------------');

    balances.forEach((account, balance) {
      String debit = '';
      String credit = '';

      if (balance >= 0) {
        debit = balance.toString();
        totalDebit += balance;
      } else {
        credit = (-balance).toString();
        totalCredit += -balance;
      }

      print(
        account.padRight(18) +
            debit.padLeft(8) +
            credit.padLeft(12),
      );
    });

    print('-----------------------------------');
    print(
      'TOTAL'.padRight(18) +
          totalDebit.toString().padLeft(8) +
          totalCredit.toString().padLeft(12),
    );

    print(
      totalDebit == totalCredit
          ? 'STATUS: BALANCED'
          : 'STATUS: ERROR',
    );
  }
}

void main() {
  final system = AccountingSystem();

  // Example transactions

  system.addTransaction(
    'Owner invested cash',
    [
      Entry('Cash', debit: 2000),
      Entry('Capital', credit: 2000),
    ],
  );

  system.addTransaction(
    'Owner invested cash',
    [
      Entry('Cash', debit: 2000),
      Entry('Capital', credit: 2000),
    ],
  );

  system.addTransaction(
    'Bought inventory',
    [
      Entry('Inventory', debit: 500),
      Entry('Cash', credit: 500),
    ],
  );

  system.addTransaction(
    'Sold goods',
    [
      Entry('Cash', debit: 1500),
      Entry('Sales', credit: 1500),
    ],
  );

  system.printLedger();
  system.printTrialBalance();
}
