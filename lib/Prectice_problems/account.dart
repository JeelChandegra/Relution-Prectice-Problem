class Transaction {
  final String type;
  final double amount;
  final DateTime date;

  Transaction(this.type, this.amount) : date = DateTime.now();

  @override
  String toString() {
    return "$type of ₹$amount on ${date.toLocal()}";
  }
}

class Account{
  final String name;
  final int no;

  double _balance=0.0;
  List<Transaction>tran=[];

  Account({required this.name,required this.no});

  double get balance => _balance;

  void deposite(double val){
    if(val<0){
      print("invalid Value");
      return;
    }
    else{
      _balance+=val;
      tran.add(Transaction("Deposite",val));

    }

  }
  void withdraw(double val){
    if(val<0){
      print("invalid Value");
      return;
    }
    if(val>_balance){
      print("Amount not availble");
      return;
    }
    else{
      _balance-=val;
      tran.add(Transaction("Withdraw",val));

    }

  }
  @override
  String toString() {
    return "Account No: $no, Name: $name, Balance: $_balance";
  }


  void statement(){

    for (var n in tran) {
      print(n);
    }
    print("Current Amount $_balance");


  }
}
class Bank {
  Map<int, Account> accounts = {};

  Account createAccount(int accNo, String name) {
    if (accounts.containsKey(accNo)) {
        print("alredy exist");
    }

    Account acc = Account(no: accNo,name:  name);
    accounts[accNo] = acc;
    return acc;
  }

  Account? getAccount(int accNo) {
    return accounts[accNo];
  }
  void allAccount(){
    for (var n in accounts.values) {
      print(n);
    }
  }
}

void main(){
  Bank b= new Bank();
  Account acc1 = b.createAccount(101, "Aman Sharma");
  Account acc2 = b.createAccount(102, "jeel");
  Account? acc3 = b.getAccount(101);
  print(acc3);
  Account acc4 = b.createAccount(101, "Amansdf Sharma");


  acc1.deposite(5000);
  acc1.deposite(1000);
  acc1.withdraw(2000);
  acc1.statement();
  b.allAccount();




}