class AppValidators {
  AppValidators._();

  static String? validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your full name';
    }
    if (value.trim().length < 3) {
      return 'Name must be at least 3 characters long';
    }
    if (!RegExp(r"^[a-zA-Z\s]+$").hasMatch(value.trim())) {
      return 'Name can only contain alphabets';
    }
    return null;
  }

  static String? validateDetailedEmailOrPhone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email or Phone Number is required';
    }

    final input = value.trim();
    final bool isDigitsOnly = RegExp(r'^[0-9+]+$').hasMatch(input);

    if (isDigitsOnly) {
      final digits = input.replaceAll(RegExp(r'[^0-9]'), '');
      if (digits.length < 11) {
        return 'Phone number must be at least 11 digits';
      }
      if (digits.length > 15) {
        return 'Phone number cannot exceed 15 digits';
      }
      return null;
    }

    if (!input.contains('@')) {
      return 'Email must contain an "@" symbol';
    }

    final parts = input.split('@');
    if (parts[0].isEmpty) {
      return 'Enter text before "@" (e.g. name@gmail.com)';
    }

    if (parts.length < 2 || parts[1].isEmpty) {
      return 'Enter domain after "@" (e.g. gmail.com)';
    }

    if (!parts[1].contains('.')) {
      return 'Domain must include a dot "." (e.g. .com)';
    }

    final String domainExtension = parts[1].split('.').last;
    if (domainExtension.length < 2) {
      return 'Invalid domain extension (e.g. .com)';
    }

    final bool isEmailValid = RegExp(
      r"^[a-zA-Z0-9.a-zA-Z0-9.!#$%&'*+-/=?^_`{|}~]+@[a-zA-Z0-9]+\.[a-zA-Z]+",
    ).hasMatch(input);

    if (!isEmailValid) {
      return 'Please enter a valid email format';
    }

    return null;
  }

  static String? validateDetailedPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }
    if (value.length < 8) {
      return 'Password must be at least 8 characters long';
    }
    if (!RegExp(r'[A-Z]').hasMatch(value)) {
      return 'Must contain at least 1 uppercase letter (A-Z)';
    }
    if (!RegExp(r'[a-z]').hasMatch(value)) {
      return 'Must contain at least 1 lowercase letter (a-z)';
    }
    if (!RegExp(r'[0-9]').hasMatch(value)) {
      return 'Must contain at least 1 number (0-9)';
    }
    if (!RegExp(r'[!@#$%^&*(),.?":{}|<>]').hasMatch(value)) {
      return 'Must contain at least 1 special symbol (@, #,  etc.)';
    }

    return null;
  }

  static String? validateConfirmPassword(
    String? value,
    String originalPassword,
  ) {
    if (value == null || value.isEmpty) {
      return 'Please confirm your password';
    }
    if (value != originalPassword) {
      return 'Passwords do not match';
    }
    return null;
  }

  static String? validateAge(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your age';
    }
    final int? age = int.tryParse(value.trim());
    if (age == null) {
      return 'Please enter a valid number';
    }
    if (age < 18 || age > 65) {
      return 'Donor age must be between 18 and 65 years';
    }
    return null;
  }

  static String? validateHospitalName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter hospital name';
    }
    if (value.trim().length < 3) {
      return 'Hospital name must be at least 3 characters';
    }
    return null;
  }

  static String? validateLocation(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter or select location';
    }
    return null;
  }

  static String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your email address';
    }
    final bool isEmail = RegExp(
      r"^[a-zA-Z0-9.a-zA-Z0-9.!#$%&'*+-/=?^_`{|}~]+@[a-zA-Z0-9]+\.[a-zA-Z]+",
    ).hasMatch(value.trim());

    if (!isEmail) {
      return 'Please enter a valid email address';
    }
    return null;
  }

  static String? validateOTP(String? value, {int length = 6}) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter the OTP';
    }
    if (value.trim().length != length || !RegExp(r'^[0-9]+$').hasMatch(value)) {
      return 'Enter valid $length-digit OTP';
    }
    return null;
  }
}
