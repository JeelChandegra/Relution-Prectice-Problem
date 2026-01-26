class ATM {
  final int _pin = 1234;
  double _balance = 10000;
  double _dailyLimit = 5000;
  double _withdrawnToday = 0;

  List<String> _miniStatement = [];


  bool verifyPin(int enteredPin) {
    return enteredPin == _pin;
  }


  void deposit(double amount) {
    if (amount <= 0) {
      print("Invalid deposit amount");
      return;
    }

    _balance += amount;
    _miniStatement.add("Deposited: $amount");
    print("Deposit successful. Balance: $_balance");
  }


  void withdraw(double amount) {
    if (amount <= 0) {
      print("Invalid withdrawal amount");
      return;
    }

    if (amount > _balance) {
      print("Insufficient balance");
      return;
    }

    if (_withdrawnToday + amount > _dailyLimit) {
      print("Daily withdrawal limit exceeded");
      return;
    }

    _balance -= amount;
    _withdrawnToday += amount;
    _miniStatement.add("Withdrawn: $amount");
    print("Withdrawal successful. Balance: $_balance");
  }


  void showMiniStatement() {
    print("------ Mini Statement ------");

    if (_miniStatement.isEmpty) {
      print("No transactions yet");
    } else {
      for (var t in _miniStatement) {
        print(t);
      }
    }

    print("----------------------------");
  }

  // Show balance
  void showBalance() {
    print("Current Balance: $_balance");
  }
}

void main() {
  ATM atm = ATM();

  int enteredPin = 1234;

  if (atm.verifyPin(enteredPin)) {
    print("PIN verified successfully");

    atm.deposit(2000);
    atm.withdraw(6000);
    atm.showBalance();
    atm.showMiniStatement();

  } else {
    print("Invalid PIN. Access denied.");
  }
}
