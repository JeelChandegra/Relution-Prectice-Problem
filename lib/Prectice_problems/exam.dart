import 'dart:async';
import 'dart:io';

class MCQ {
  String question;
  String opt1;
  String opt2;
  String opt3;
  String opt4;
  String answer;

  MCQ(this.question, this.opt1, this.opt2, this.opt3, this.opt4, this.answer);
}

class OnlineExam {
  List<MCQ> questions = [
    MCQ("Which keyword is used to create an object in Dart?",
        "class", "new", "object", "create", "new"),

    MCQ("Which concept allows one class to acquire properties of another class?",
        "Encapsulation", "Inheritance", "Polymorphism", "Abstraction", "Inheritance"),

    MCQ("Which is the entry point of Dart program?",
        "start()", "run()", "main()", "init()", "main()"),

    MCQ("Which collection stores key-value pairs?",
        "List", "Set", "Map", "Queue", "Map"),

    MCQ("What does final mean?",
        "Value can change", "Value cannot change", "Loop only", "Method only",
        "Value cannot change"),
  ];

  int correct = 0;
  int wrong = 0;
  bool timeUp = false;

  void startExam(int timeInSeconds) {
    print("Exam started. Duration: $timeInSeconds seconds");

    // Background timer
    Timer(Duration(seconds: timeInSeconds), () {
      timeUp = true;
      print("\n⏰ Time Over! Exam submitted automatically.");
      showResult();
      exit(0);
    });

    int qNo = 1;

    for (var q in questions) {
      if (timeUp) break;

      print("\nQ$qNo. ${q.question}");
      print("A. ${q.opt1}");
      print("B. ${q.opt2}");
      print("C. ${q.opt3}");
      print("D. ${q.opt4}");
      print("Enter your answer (A/B/C/D): ");

      String userAns = stdin.readLineSync()!.toUpperCase();
      String selected;

      if (userAns == "A") selected = q.opt1;
      else if (userAns == "B") selected = q.opt2;
      else if (userAns == "C") selected = q.opt3;
      else if (userAns == "D") selected = q.opt4;
      else {
        print("Invalid answer!");
        wrong++;
        continue;
      }

      if (selected == q.answer) {
        correct++;
      } else {
        wrong++;
      }

      qNo++;
    }

    showResult();
  }

  void showResult() {
    int total = questions.length;
    double percentage = (correct / total) * 100;

    print("\n------ RESULT ------");
    print("Total Questions : $total");
    print("Correct Answers : $correct");
    print("Wrong Answers   : $wrong");
    print("Score           : $correct / $total");
    print("Percentage      : ${percentage.toStringAsFixed(2)}%");
    print("--------------------");
  }
}

void main() {
  OnlineExam exam = OnlineExam();


  print("Press Enter to start exam...");
  stdin.readLineSync();

  exam.startExam(30);
}
