class Employee {
  final String name;
  final int id;

  double _basicSalary = 0.0;
  double _hra = 0.0;
  double _da = 0.0;
  double _grossSalary = 0.0;
  double _tax = 0.0;
  double _netSalary = 0.0;

  Employee({required this.name, required this.id});

  void setSalary(double salary) {
    _basicSalary = salary;
    _hra = 0.2 * _basicSalary;
    _da = 0.8 * _basicSalary;
  }

  void calculateGrossSalary() {
    _grossSalary = _basicSalary + _hra + _da;
  }

  void calculateTax() {
    if (_grossSalary <= 25000) {
      _tax = 0;
    } else if (_grossSalary <= 50000) {
      _tax = _grossSalary * 0.05;
    } else if (_grossSalary <= 100000) {
      _tax = _grossSalary * 0.10;
    } else {
      _tax = _grossSalary * 0.20;
    }
  }

  void calculateNetSalary() {
    _netSalary = _grossSalary - _tax;
  }

  @override
  String toString() {
    return "ID: $id, Name: $name, Gross: $_grossSalary, Tax: $_tax, Net: $_netSalary";
  }
}

class Data {
  Map<int, Employee> data = {};

  void addEmployee(Employee emp) {
    data[emp.id] = emp;
  }

  Employee? getEmployee(int id) {
    return data[id];
  }

  @override
  String toString() {
    String result = "Employee Records:\n";

    data.forEach((id, emp) {
      result += emp.toString() + "\n";
    });

    return result;
  }
}

void main() {
  Data d = Data();

  Employee emp1 = Employee(name: "Rahul", id: 101);

  d.addEmployee(emp1);

  emp1.setSalary(20000);
  emp1.calculateGrossSalary();
  emp1.calculateTax();
  emp1.calculateNetSalary();

  print(d.getEmployee(101)); // print one employee
  print(d);                  // print all employees
}
