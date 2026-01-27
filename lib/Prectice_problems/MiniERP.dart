class Profile {
  int id;
  String name;

  Profile(this.id, this.name);

  @override
  String toString() {
    return "Profile(ID: $id, Name: $name)";
  }
}

// Base User class
abstract class User {
  String name;

  User(this.name);

  void viewProfiles(List<Profile> profiles);
  void deleteProfile(List<Profile> profiles, int id);
}

// Admin class
class Admin extends User {
  Admin(String name) : super(name);

  @override
  void viewProfiles(List<Profile> profiles) {
    print("Admin viewing all profiles:");
    for (var p in profiles) {
      print(p);
    }
  }

  @override
  void deleteProfile(List<Profile> profiles, int id) {
    profiles.removeWhere((p) => p.id == id);
    print("Admin deleted profile with ID $id");
  }
}

// Manager class
class Manager extends User {
  Manager(String name) : super(name);

  @override
  void viewProfiles(List<Profile> profiles) {
    print("Manager viewing all profiles:");
    for (var p in profiles) {
      print(p);
    }
  }

  @override
  void deleteProfile(List<Profile> profiles, int id) {
    print("Manager is NOT allowed to delete profiles.");
  }
}

// Employee class
class Employee extends User {
  int myId;

  Employee(String name, this.myId) : super(name);

  @override
  void viewProfiles(List<Profile> profiles) {
    print("Employee viewing own profile:");
    for (var p in profiles) {
      if (p.id == myId) {
        print(p);
      }
    }
  }

  @override
  void deleteProfile(List<Profile> profiles, int id) {
    print("Employee is NOT allowed to delete profiles.");
  }
}

void main() {
  // Profile storage
  List<Profile> profiles = [
    Profile(1, "Rahul"),
    Profile(2, "Anita"),
    Profile(3, "Karan"),
  ];

  // Users
  User admin = Admin("AdminUser");
  User manager = Manager("ManagerUser");
  User employee = Employee("EmployeeUser", 2);

  // Admin actions
  admin.viewProfiles(profiles);
  admin.deleteProfile(profiles, 1);
  admin.viewProfiles(profiles);

  print("");

  // Manager actions
  manager.viewProfiles(profiles);
  manager.deleteProfile(profiles, 2);

  print("");

  // Employee actions
  employee.viewProfiles(profiles);
  employee.deleteProfile(profiles, 3);
}
