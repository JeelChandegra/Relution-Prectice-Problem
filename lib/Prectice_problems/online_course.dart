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

  // Register student
  void registerStudent(Student s) {
    if (enrolledStudents.length < seatLimit) {
      enrolledStudents.add(s);
      print("${s.name} enrolled in $courseName");
    } else {
      waitList.add(s);
      print("${s.name} added to WAITLIST for $courseName");
    }
  }

  // Remove student (seat becomes available)
  void removeStudent(Student s) {
    if (enrolledStudents.remove(s)) {
      print("${s.name} removed from $courseName");

      // Move first waitlisted student to enrolled
      if (waitList.isNotEmpty) {
        Student next = waitList.removeAt(0);
        enrolledStudents.add(next);
        print("${next.name} moved from WAITLIST to ENROLLED");
      }
    }
  }

  // Display status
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

class AllCourse{
  List<Course>cs=[];

  void addCourse(Course c){
    cs.add(c);
  }
  void showAllCourses(){
    print("-- All Courses ---");
    for (var c in cs){
      print(c.courseName);
    }
  }

}

void main() {
  Course dartCourse = Course("Dart Programming", 2);
  AllCourse c = new AllCourse();
  c.addCourse(dartCourse);
  c.showAllCourses();

  Student s1 = Student(1, "Rahul");
  Student s2 = Student(2, "Anita");
  Student s3 = Student(3, "Karan");
  Student s4 = Student(4, "Meena");

  dartCourse.registerStudent(s1);
  dartCourse.registerStudent(s2);
  dartCourse.registerStudent(s3); // goes to waitlist
  dartCourse.registerStudent(s4); // goes to waitlist

  dartCourse.showStatus();

  // Remove one enrolled student
  dartCourse.removeStudent(s1);

  dartCourse.showStatus();
}
