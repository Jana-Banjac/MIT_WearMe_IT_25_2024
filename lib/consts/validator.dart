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

  static String? imageUrlValidator(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final uri = Uri.tryParse(value.trim());
    if (uri == null ||
        !uri.hasAuthority ||
        !(uri.scheme == 'http' || uri.scheme == 'https')) {
      return 'Enter a valid http or https image URL';
    }
    return null;
  }

  static String? addressValidator(String? value) {
    if (value == null || value.trim().length < 8) {
      return 'Enter a complete delivery address';
    }
    return null;
  }

  static String? cardHolderValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Enter the cardholder name';
    }
    return null;
  }

  static String? cardNumberValidator(String? value) {
    final digits = (value ?? '').replaceAll(' ', '');
    if (!RegExp(r'^\d{16}$').hasMatch(digits)) {
      return 'Enter a valid 16-digit Visa or Mastercard number';
    }
    final prefix = int.parse(digits.substring(0, 4));
    final isVisa = digits.startsWith('4');
    final isMastercard =
        (prefix >= 5100 && prefix <= 5599) || (prefix >= 2221 && prefix <= 2720);
    if (!isVisa && !isMastercard) {
      return 'Only Visa (starts with 4) and Mastercard (starts with 51-55 or 2221-2720) cards are accepted';
    }
    return null;
  }

  static String? expiryValidator(String? value) {
    final match = RegExp(r'^(\d{2})/(\d{2})$').firstMatch(value ?? '');
    if (match == null) return 'Use MM/YY';
    final month = int.parse(match.group(1)!);
    if (month < 1 || month > 12) return 'Enter a valid expiry date';
    return null;
  }

  static String? cvvValidator(String? value) {
    if (!RegExp(r'^\d{3,4}$').hasMatch(value ?? '')) {
      return 'Enter a 3- or 4-digit CVV';
    }
    return null;
  }

  static String detectCardBrand(String value) {
    final digits = value.replaceAll(' ', '');
    if (!RegExp(r'^\d{4}').hasMatch(digits)) return '';
    final prefix = int.parse(digits.substring(0, 4));
    if (digits.startsWith('4')) return 'Visa';
    if ((prefix >= 5100 && prefix <= 5599) ||
        (prefix >= 2221 && prefix <= 2720)) {
      return 'Mastercard';
    }
    return '';
  }
}
