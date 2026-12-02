class AuthFormValidators {
  AuthFormValidators._();

  // =========================================
  // COMMON REQUIRED FIELD VALIDATION
  // =========================================

  static String? validateRequired(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }

    return null;
  }

  // =========================================
  // FULL NAME VALIDATION
  // Registration
  // =========================================

  static String? validateFullName(String? value) {
    final requiredError = validateRequired(value, 'Full name');

    if (requiredError != null) {
      return requiredError;
    }

    return null;
  }

  // =========================================
  // EMAIL VALIDATION
  // Login and Registration
  // =========================================

  static String? validateEmail(String? value) {
    final requiredError = validateRequired(value, 'Email');

    if (requiredError != null) {
      return requiredError;
    }

    final email = value!.trim();

    // Email must not contain spaces
    if (email.contains(RegExp(r'\s'))) {
      return 'Email cannot contain spaces';
    }

    // Basic email format validation
    final emailRegex = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$');

    if (!emailRegex.hasMatch(email)) {
      return 'Enter a valid email address';
    }

    return null;
  }

  // =========================================
  // PHONE NUMBER VALIDATION
  // Registration
  // =========================================

  static String? validatePhoneNumber(String? value) {
    final requiredError = validateRequired(value, 'Phone number');

    if (requiredError != null) {
      return requiredError;
    }

    // Allow spaces, hyphens and parentheses
    // in the displayed phone number.
    final phone = value!.replaceAll(RegExp(r'[\s()-]'), '');

    // Optional + followed by 7 to 15 digits
    final phoneRegex = RegExp(r'^\+?[0-9]{7,15}$');

    if (!phoneRegex.hasMatch(phone)) {
      return 'Enter a valid phone number';
    }

    return null;
  }

  // =========================================
  // LOGIN PASSWORD VALIDATION
  // Login
  // =========================================

  static String? validateLoginPassword(String? value) {
    final requiredError = validateRequired(value, 'Password');

    if (requiredError != null) {
      return requiredError;
    }

    if (value!.length < 8) {
      return 'Password must be at least 8 characters';
    }

    return null;
  }

  // =========================================
  // REGISTRATION PASSWORD VALIDATION
  // Registration
  // =========================================

  static String? validateRegistrationPassword(String? value) {
    final requiredError = validateRequired(value, 'Password');

    if (requiredError != null) {
      return requiredError;
    }

    // Minimum password length: 8 characters
    if (value!.length < 8) {
      return 'Password must be at least 8 characters';
    }

    return null;
  }

  // =========================================
  // CONFIRM PASSWORD VALIDATION
  // Registration
  // =========================================

  static String? validateConfirmPassword(String? value, String password) {
    final requiredError = validateRequired(value, 'Confirm password');

    if (requiredError != null) {
      return requiredError;
    }

    if (value != password) {
      return 'Passwords do not match';
    }

    return null;
  }

  // =========================================
  // QUALIFICATION VALIDATION
  // Physiotherapist Registration
  // =========================================

  static String? validateQualification(String? value) {
    return validateRequired(value, 'Qualification');
  }

  // =========================================
  // OTHER QUALIFICATION VALIDATION
  // When user selects Other
  // =========================================

  static String? validateOtherQualification(String? value) {
    return validateRequired(value, 'Please enter your qualification');
  }

  // =========================================
  // SPECIALIZATION VALIDATION
  // Physiotherapist Registration
  // =========================================

  static String? validateSpecialization(String? value) {
    return validateRequired(value, 'Specialization');
  }
}
