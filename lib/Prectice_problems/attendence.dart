class Attendance {
  List<Student> students = [];

  void addStudent(Student s) {
    students.add(s);
  }

  void monthlyReport() {
    for (var s in students) {
      s.report();
      print("---------------------------");
    }
  }
}

class Student {
  final String name;
  int totalDays = 30;

  int presentDays = 0;
  int currentDay = 0;

  Map<int, String> attendanceRecord = {};

  Student(this.name);

  void markPresent() {
    currentDay++;
    presentDays++;
    attendanceRecord[currentDay] = "Present";
  }

  void markAbsent() {
    currentDay++;
    attendanceRecord[currentDay] = "Absent";
  }

  double percentage() {
    return (presentDays / totalDays) * 100;
  }

  void eligibility() {
    if (percentage() >= 75) {
      print("Exam Eligible: Yes");
    } else {
      print("Exam Eligible: No");
    }
  }

  void report() {
    print("Student Name: $name");
    print("Total Days: $totalDays");
    print("Present Days: $presentDays");
    print("Attendance %: ${percentage().toStringAsFixed(2)}%");
    eligibility();
    print("Attendance Record: $attendanceRecord");
  }
}

void main() {
  Attendance a = Attendance();

  Student s1 = Student("Jeel");

  a.addStudent(s1);

  s1.markPresent();
  s1.markPresent();
  s1.markAbsent();
  s1.markPresent();
  s1.markPresent();
  s1.markAbsent();
  s1.markPresent();
  s1.markPresent();
  s1.markPresent();
  s1.markPresent();


  a.monthlyReport();
}
