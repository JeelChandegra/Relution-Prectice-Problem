class Hospital {
  List<Patient> pt = [];

  List<Map<String, String>> data = [
    {"name": "jeel", "status": "available"},
    {"name": "Raj", "status": "unavailable"}
  ];

  void addPatient(Patient p) {
    bool assigned = false;

    for (var d in data) {
      if (d["name"] == p.doctor && d["status"] == "available") {
        pt.add(p);
        d["status"] = "unavailable";
        print("Patient ${p.name} assigned to Dr. ${p.doctor}");
        assigned = true;
        break;
      }
    }

    if (!assigned) {
      print("Doctor ${p.doctor} is not available for patient ${p.name}");
    }
  }

  void freePatient(Patient p) {
    for (var d in data) {
      if (d["name"] == p.doctor) {
        d["status"] = "available";
        print("Doctor ${p.doctor} is now available");
        break;
      }
    }

    pt.remove(p);
    print("Patient ${p.name} discharged");
  }

  void dischargeSummary(Patient p) {
    double dailyCharge = 1000;
    double totalBill = (p.daysAdmitted * dailyCharge) + p.treatmentCharges;

    print("----- Discharge Summary -----");
    print("Patient Name : ${p.name}");
    print("Doctor       : ${p.doctor}");
    print("Days Admitted: ${p.daysAdmitted}");
    print("Treatment    : ${p.treatmentCharges}");
    print("Total Bill   : $totalBill");
    print("-----------------------------");
  }
}

class Patient {
  int id;
  String name;
  int age;
  int daysAdmitted;
  double treatmentCharges;
  String doctor;

  Patient(this.id, this.name, this.age, this.daysAdmitted, this.treatmentCharges, this.doctor);
}

void main() {
  Hospital h = Hospital();

  Patient p1 = Patient(1, "Rahul", 30, 5, 3000, "jeel");
  Patient p2 = Patient(2, "Anita", 25, 3, 2000, "Rajsdf");

  h.addPatient(p1); // assigned
  h.addPatient(p2); // not available

  h.dischargeSummary(p1);
  h.freePatient(p1);
}
