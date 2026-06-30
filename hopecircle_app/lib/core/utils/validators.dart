class Validators {
  Validators._();

  static String? required(String? value, [String fieldName = 'This field']) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }

  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) return 'Email is required';
    final regex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!regex.hasMatch(value.trim())) return 'Enter a valid email address';
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) return 'Password is required';
    if (value.length < 8) return 'Password must be at least 8 characters';
    return null;
  }

  static String? confirmPassword(String? value, String password) {
    if (value == null || value.isEmpty) return 'Please confirm your password';
    if (value != password) return 'Passwords do not match';
    return null;
  }

  static String? phone(String? value) {
    if (value == null || value.trim().isEmpty) return 'Phone number is required';
    final cleaned = value.replaceAll(RegExp(r'[\s\-]'), '');
    final regex = RegExp(r'^(\+92|0)(3[0-9]{9})$');
    if (!regex.hasMatch(cleaned)) return 'Enter valid Pakistani number (03XX-XXXXXXX)';
    return null;
  }

  static String? cnic(String? value) {
    if (value == null || value.trim().isEmpty) return 'CNIC is required';
    final cleaned = value.replaceAll('-', '');
    if (cleaned.length != 13 || !RegExp(r'^\d+$').hasMatch(cleaned)) {
      return 'Enter valid CNIC (12345-1234567-1)';
    }
    return null;
  }

  static String? amount(String? value, {double min = 100}) {
    if (value == null || value.trim().isEmpty) return 'Amount is required';
    final parsed = double.tryParse(value);
    if (parsed == null) return 'Enter a valid amount';
    if (parsed < min) return 'Minimum amount is PKR ${min.toStringAsFixed(0)}';
    return null;
  }

  static String? minLength(String? value, int length, String fieldName) {
    if (value == null || value.trim().isEmpty) return '$fieldName is required';
    if (value.trim().length < length) {
      return '$fieldName must be at least $length characters';
    }
    return null;
  }
}
