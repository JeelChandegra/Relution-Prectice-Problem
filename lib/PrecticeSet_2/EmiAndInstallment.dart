import 'dart:math';

class EmiCalculator {
  double principal;
  double annualInterestRate;
  int totalMonths;

  int paidMonths = 0;
  double remainingPrincipal;

  EmiCalculator({
    required this.principal,
    required this.annualInterestRate,
    required this.totalMonths,
  }) : remainingPrincipal = principal;


  double get _monthlyRate => annualInterestRate / 12 / 100;


  double calculateEmi({
    double? principalOverride,
    double? rateOverride,
    int? monthsOverride,
  }) {
    final p = principalOverride ?? remainingPrincipal;
    final r = (rateOverride ?? annualInterestRate) / 12 / 100;
    final n = monthsOverride ?? (totalMonths - paidMonths);

    final emi = p * r * pow(1 + r, n) / (pow(1 + r, n) - 1);
    return double.parse(emi.toStringAsFixed(2));
  }


  void payEmi() {
    final emi = calculateEmi();
    final interest = remainingPrincipal * _monthlyRate;
    final principalPaid = emi - interest;

    remainingPrincipal -= principalPaid;
    paidMonths++;

    print('EMI Paid: ₹$emi');
    print('Interest: ₹${interest.toStringAsFixed(2)}');
    print('Principal Paid: ₹${principalPaid.toStringAsFixed(2)}');
    print('Remaining Balance: ₹${remainingPrincipal.toStringAsFixed(2)}');
    print('------------------------------');
  }

  void earlyPayment(double amount) {
    remainingPrincipal -= amount;
    if (remainingPrincipal < 0) remainingPrincipal = 0;

    print('Early payment of ₹$amount done');
    print('New Remaining Balance: ₹${remainingPrincipal.toStringAsFixed(2)}');
  }

  void changeInterestRate(double newRate) {
    annualInterestRate = newRate;
    print('Interest rate updated to $newRate%');
  }

  /// Late payment penalty
  double calculatePenalty({double penaltyRate = 2}) {
    final emi = calculateEmi();
    final penalty = emi * penaltyRate / 100;
    return double.parse(penalty.toStringAsFixed(2));
  }
}

void main() {
  final emi = EmiCalculator(
    principal: 50000,
    annualInterestRate: 12,
    totalMonths: 12,
  );

  print('Initial EMI: ₹${emi.calculateEmi()}');
  print('==============================');


  emi.payEmi();
  emi.payEmi();
  emi.payEmi();


  emi.earlyPayment(5000);


  emi.changeInterestRate(14);

  print('New EMI: ₹${emi.calculateEmi()}');
  print('==============================');

  // Late payment penalty
  final penalty = emi.calculatePenalty();
  print('Late payment penalty: ₹$penalty');
}
