class Validate {
  final String password;
  List<String> errors = [];
  int strength = 0;

  Validate(this.password);

  void validate() {
    bool hasUppercase = password.contains(RegExp(r'[A-Z]'));
    bool hasLowercase = password.contains(RegExp(r'[a-z]'));
    bool hasNumber = password.contains(RegExp(r'[0-9]'));
    bool hasSpecial =
    password.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'));
    bool hasMinLength = password.length >= 8;

    // Strength calculation
    if (hasUppercase) strength++;
    if (hasLowercase) strength++;
    if (hasNumber) strength++;
    if (hasSpecial) strength++;
    if (hasMinLength) strength++;

    // Error messages
    if (!hasUppercase) {
      errors.add("Password must contain uppercase letters");
    }
    if (!hasLowercase) {
      errors.add("Password must contain lowercase letters");
    }
    if (!hasNumber) {
      errors.add("Password must contain numbers");
    }
    if (!hasSpecial) {
      errors.add("Password must contain special characters");
    }
    if (!hasMinLength) {
      errors.add("Password must be at least 8 characters long");
    }
  }

  void show() {
    if (errors.isEmpty) {
      print("Password is valid");
    } else {
      print("Password is not valid");
      for (var error in errors) {
        print("- $error");
      }
    }

    if (strength <= 2) {
      print("Strength: Weak");
    } else if (strength == 3 || strength == 4) {
      print("Strength: Medium");
    } else {
      print("Strength: Strong");
    }
  }
}

void main() {
  Validate v = Validate("passw@DAord123");
  v.validate();
  v.show();
}
