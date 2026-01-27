import 'dart:io';

class TaxiFareRules {
  static const double baseFare = 50.0;
  static const double perKmRate = 10.0;
  static const double waitingRatePerMinute = 2.0;
  static const double nightChargePercentage = 0.25;


  static bool isNightTrip(DateTime time) {
    int hour = time.hour;
    return hour >= 22 || hour <= 5;
  }

  static double calculateDistanceFare(double distanceKm) {
    return distanceKm * perKmRate;
  }
  
  static double calculateWaitingFare(int waitingMinutes) {
    return waitingMinutes * waitingRatePerMinute;
  }

  static double calculateNightFare(double subtotal, DateTime time) {
    return isNightTrip(time) ? subtotal * nightChargePercentage : 0.0;
  }
}

class TaxiTrip {
  double distanceKm;
  int waitingMinutes;
  DateTime tripTime;

  TaxiTrip(this.distanceKm, this.waitingMinutes, this.tripTime);

  void generateReceipt() {
    double distanceFare =
    TaxiFareRules.calculateDistanceFare(distanceKm);

    double waitingFare =
    TaxiFareRules.calculateWaitingFare(waitingMinutes);

    double subtotal =
        TaxiFareRules.baseFare + distanceFare + waitingFare;

    double nightFare =
    TaxiFareRules.calculateNightFare(subtotal, tripTime);

    double totalFare = subtotal + nightFare;

    print("\n------ Taxi Fare Receipt ------");
    print("Trip Time      : ${tripTime.hour.toString().padLeft(2, '0')}:"
        "${tripTime.minute.toString().padLeft(2, '0')}");
    print("Base Fare      : ₹${TaxiFareRules.baseFare}");
    print("Distance Fare  : ₹$distanceFare");
    print("Waiting Fare   : ₹$waitingFare");
    print("Night Fare     : ₹$nightFare");
    print("--------------------------------");
    print("Total Fare     : ₹${totalFare.toStringAsFixed(2)}");
  }
}

void main() {
  print("=== Taxi Fare Calculator ===");

  stdout.write("Enter distance (km): ");
  double distance = double.parse(stdin.readLineSync()!);

  stdout.write("Enter waiting time (minutes): ");
  int waiting = int.parse(stdin.readLineSync()!);

  DateTime currentTime = DateTime.now();

  TaxiTrip trip = TaxiTrip(distance, waiting, currentTime);
  trip.generateReceipt();
}
