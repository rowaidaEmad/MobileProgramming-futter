// Task 3
// Each validator returns null if the value is fine,
// or an error message String if it isn't.
class Validators {
  static String? validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Name is required';
    }
    if (value.trim().length > 80) return 'Use 80 characters or fewer';
    return null;
  }

  static String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty || !value.contains('@')) {
      return 'Enter a valid email';
    }
    return null;
  }

  static String? validatePhone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Phone number is required';
    }
    return null;
  }

  static String? validateTravelStyle(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Tell us your travel style';
    }
    return null;
  }

  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) return 'Password is required';
    if (value.length < 6) return 'Use at least 6 characters';
    return null;
  }

  static String? validateMessage(String? value) {
    if (value == null || value.trim().isEmpty) return 'Enter a message';
    if (value.trim().length > 500) return 'Use 500 characters or fewer';
    return null;
  }
}
