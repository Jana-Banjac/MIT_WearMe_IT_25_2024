class MyValidators {
  static String? displayNamevalidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Display name is required';
    }
    final length = value.trim().length;
    if (length < 3 || length > 20) {
      return 'Display name must be 3–20 characters';
    }
    return null;
  }

  static String? emailValidator(String? value) {
    if (value == null || value.trim().isEmpty) return 'Email is required';
    final email = value.trim();
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      return 'Enter a valid email';
    }
    return null;
  }

  static String? passwordValidator(String? value) {
    if (value == null || value.isEmpty) return 'Password is required';
    if (value.length < 6) return 'Password must be at least 6 characters';
    return null;
  }

  static String? repeatPasswordValidator(String? value, String? password) {
    if (value == null || value.isEmpty) return 'Please repeat the password';
    if (value != password) return 'Passwords do not match';
    return null;
  }

  static String? uploadProdTexts(String? value) {
    if (value == null || value.trim().isEmpty) return 'This field is required';
    return null;
  }
}
