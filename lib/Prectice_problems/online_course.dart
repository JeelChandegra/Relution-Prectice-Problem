import 'dart:io';

class Student {
  int id;
  String name;

  Student(this.id, this.name);

  @override
  String toString() {
    return "$name (ID: $id)";
  }
}

class Course {
  String courseName;
  int seatLimit;

  List<Student> enrolledStudents = [];
  List<Student> waitList = [];

  Course(this.courseName, this.seatLimit);

  void registerStudent(Student s) {
    if (enrolledStudents.length < seatLimit) {
      enrolledStudents.add(s);
      print("${s.name} enrolled in $courseName");
    } else {
      waitList.add(s);
      print("${s.name} added to WAITLIST for $courseName");
    }
  }

  void removeStudent(Student s) {
    if (enrolledStudents.remove(s)) {
      print("${s.name} removed from $courseName");

      if (waitList.isNotEmpty) {
        Student next = waitList.removeAt(0);
        enrolledStudents.add(next);
        print("${next.name} moved from WAITLIST to ENROLLED");
      }
    }
  }

  void showStatus() {
    print("\n--- Course: $courseName ---");

    print("Enrolled Students:");
    for (var s in enrolledStudents) {
      print("  $s");
    }

    print("Waitlisted Students:");
    for (var s in waitList) {
      print("  $s");
    }

    print("Seats Available: ${seatLimit - enrolledStudents.length}");
  }
}

class AllCourse {
  List<Course> cs = [];

  void addCourse(Course c) {
    cs.add(c);
  }

  void showAllCourses() {
    print("-- All Courses ---");
    for (var c in cs) {
      print(c.courseName);
    }
  }
}

void main() {
  // take course details dynamically
  print("Enter course name:");
  String courseName = stdin.readLineSync()!;

  print("Enter seat limit:");
  int seatLimit = int.parse(stdin.readLineSync()!);

  Course dartCourse = Course(courseName, seatLimit);
  AllCourse c = AllCourse();
  c.addCourse(dartCourse);

  while (true) {
    print("""
===== Menu =====
1. Register Student
2. Remove Student
3. Show Status
4. Show All Courses
5. Exit
Enter choice:
""");

    int choice = int.parse(stdin.readLineSync()!);

    if (choice == 1) {
      print("Enter student id:");
      int id = int.parse(stdin.readLineSync()!);

      print("Enter student name:");
      String name = stdin.readLineSync()!;

      Student s = Student(id, name);
      dartCourse.registerStudent(s);
    }

    else if (choice == 2) {
      print("Enter student id to remove:");
      int id = int.parse(stdin.readLineSync()!);

      // find student object from enrolled list
      Student? toRemove;
      for (var s in dartCourse.enrolledStudents) {
        if (s.id == id) {
          toRemove = s;
          break;
        }
      }

      if (toRemove != null) {
        dartCourse.removeStudent(toRemove);
      } else {
        print("Student not found in enrolled list");
      }
    }

    else if (choice == 3) {
      dartCourse.showStatus();
    }

    else if (choice == 4) {
      c.showAllCourses();
    }

    else if (choice == 5) {
      print("Exiting...");
      break;
    }

    else {
      print("Invalid choice!");
    }
  }
}
