import 'dart:io';

abstract class Shape {
  double area();
}

class Circle extends Shape {
  double radius;

  Circle(this.radius);

  @override
  double area() {
    return 3.14 * radius * radius;
  }
}

class Rectangle extends Shape {
  double length;
  double width;

  Rectangle(this.length, this.width);

  @override
  double area() {
    return length * width;
  }
}

class Triangle extends Shape {
  double base;
  double height;

  Triangle(this.base, this.height);

  @override
  double area() {
    return 0.5 * base * height;
  }
}

void main() {
  while (true) {
    print("""
Choose Shape:
1. Circle
2. Rectangle
3. Triangle
4. Exit
Enter choice:
""");

    int choice = int.parse(stdin.readLineSync()!);

    if (choice == 1) {
      print("Enter radius:");
      double r = double.parse(stdin.readLineSync()!);

      Shape c = Circle(r);
      print("Area of Circle = ${c.area()}");
    }

    else if (choice == 2) {
      print("Enter length:");
      double l = double.parse(stdin.readLineSync()!);

      print("Enter width:");
      double w = double.parse(stdin.readLineSync()!);

      Shape r = Rectangle(l, w);
      print("Area of Rectangle = ${r.area()}");
    }

    else if (choice == 3) {
      print("Enter base:");
      double b = double.parse(stdin.readLineSync()!);

      print("Enter height:");
      double h = double.parse(stdin.readLineSync()!);

      Shape t = Triangle(b, h);
      print("Area of Triangle = ${t.area()}");
    }

    else if (choice == 4) {
      print("Exiting...");
      break;
    }

    else {
      print("Invalid choice!");
    }
  }
}
