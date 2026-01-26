class Student{
  final String name;
  final int roll_no;

  final Map<String,int>_marks={};

  Student({required this.name,required this.roll_no});

  void add_mark(String sub,int mark){

    if(mark>=0&&mark<=100){
      _marks[sub]=mark;

    }
    else{
      print("invalid mark");
    }
  }

  int getTotalMarks() {
    return _marks.values.fold(0, (sum, mark) => sum + mark);
  }

  double getPercentage() {
    if (_marks.isEmpty) return 0.0;
    int total = getTotalMarks();
    int maxMarks = _marks.length * 100;
    return (total / maxMarks) * 100;
  }

  String getGrade() {
    double percentage = getPercentage();

    if (percentage >= 90) return "A";
    if (percentage >= 75) return "B";
    if (percentage >= 60) return "C";
    if (percentage >= 40) return "D";
    return "Fail";
  }

  void displayResultCard() {
    print("=================================");
    print("         STUDENT RESULT          ");
    print("=================================");
    print("Name     : $name");
    print("Roll No  : $roll_no");
    print("---------------------------------");

    if (_marks.isEmpty) {
      print("No marks available.");
      return;
    }

    _marks.forEach((subject, mark) {
      print("${subject.padRight(15)} : $mark");
    });

    print("---------------------------------");
    print("Total Marks : ${getTotalMarks()}");
    print("Percentage  : ${getPercentage().toStringAsFixed(2)}%");
    print("Grade       : ${getGrade()}");
    print("=================================");
  }
}


void main(){
  Student st = new Student(name:"jeel",roll_no:22);
  st.add_mark("Math",90);
  st.add_mark("java",90);
  st.add_mark("philoshophy",90);
  st.getTotalMarks();
  st.getPercentage();
  st.getGrade();
  st.displayResultCard();

}





