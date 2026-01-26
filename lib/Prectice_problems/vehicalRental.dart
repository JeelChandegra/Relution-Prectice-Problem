class Vehicle {
  String name;
  double baseRate; // rent per day

  Vehicle(this.name, this.baseRate);

  double calculateRent(int days) {
    return baseRate * days;
  }
}


class Bike extends Vehicle {
  Bike(String name, double rate) : super(name, rate);

  @override
  double calculateRent(int days) {

    return baseRate * days;
  }
}

class Car extends Vehicle {
  Car(String name, double rate) : super(name, rate);

  @override
  double calculateRent(int days) {

    double insurance = 200;
    return (baseRate + insurance) * days;
  }
}

void main() {

  Vehicle v1 = Bike("Bike 1", 500);
  Vehicle v2 = Car("Car 2", 1500);

  int days = 3;

  print("Vehicle: ${v1.name}");
  print("Total Rent for $days days: ${v1.calculateRent(days)}");

  print("----------------------");

  print("Vehicle: ${v2.name}");
  print("Total Rent for $days days: ${v2.calculateRent(days)}");
}
