/// Reusable form validators. Each returns `null` when the value is valid,
/// or an error message to show under the field.
class Validators {
  Validators._();

  static final RegExp _nameRegex = RegExp(r"^[A-Za-z][A-Za-z .'\-]+$");
  static final RegExp _emailRegex = RegExp(r'^[\w.+\-]+@[\w\-]+(\.[\w\-]+)+$');
  static final RegExp _plateRegex = RegExp(r'^[A-Z]{2,3}[ \-]?\d{3,4}$');
  static final RegExp _licenceRegex = RegExp(r'^[A-Z0-9\-]{6,15}$');

  static String? notEmpty(String? value, {String field = 'This field'}) {
    if (value == null || value.trim().isEmpty) return '$field is required';
    return null;
  }

  static String? fullName(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Full name is required';
    if (v.length < 3) return 'Name must be at least 3 characters';
    if (!_nameRegex.hasMatch(v)) return 'Use letters only (e.g. Zainab Jalloh)';
    if (!v.contains(' ')) return 'Enter both first name and surname';
    return null;
  }

  /// Converts +232 76 123 456 / 076-123-456 to the local form 076123456.
  static String normalisePhone(String value) {
    var v = value.replaceAll(RegExp(r'[\s\-()]'), '');
    if (v.startsWith('+232')) v = '0${v.substring(4)}';
    if (v.startsWith('232') && v.length == 11) v = '0${v.substring(3)}';
    return v;
  }

  /// Sierra Leone mobile numbers: 0 + 8 digits (e.g. 076123456) or +232 + 8 digits.
  static String? phone(String? value) {
    final raw = value?.trim() ?? '';
    if (raw.isEmpty) return 'Phone number is required';
    final v = normalisePhone(raw);
    if (!RegExp(r'^0\d{8}$').hasMatch(v)) {
      return 'Enter a valid Sierra Leone number, e.g. 076 123 456';
    }
    return null;
  }

  static String? optionalPhone(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    return phone(value);
  }

  static String? optionalEmail(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return null;
    if (!_emailRegex.hasMatch(v)) return 'Enter a valid email address';
    return null;
  }

  static String? password(String? value) {
    final v = value ?? '';
    if (v.isEmpty) return 'Password is required';
    if (v.length < 8) return 'Password must be at least 8 characters';
    if (!RegExp(r'[A-Za-z]').hasMatch(v) || !RegExp(r'\d').hasMatch(v)) {
      return 'Include at least one letter and one number';
    }
    return null;
  }

  static String? Function(String?) confirmPassword(String Function() original) {
    return (String? value) {
      if (value == null || value.isEmpty) return 'Please confirm your password';
      if (value != original()) return 'Passwords do not match';
      return null;
    };
  }

  /// Limkokwing student/staff IDs are 9 digits (e.g. 905006289).
  static String? universityId(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Student or staff ID is required';
    if (!RegExp(r'^\d{9}$').hasMatch(v)) return 'ID must be exactly 9 digits';
    return null;
  }

  static String? distanceKm(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Distance is required';
    final km = double.tryParse(v);
    if (km == null) return 'Enter a number, e.g. 6 or 6.5';
    if (km < 0.5) return 'Minimum distance is 0.5 km';
    if (km > 60) return 'KampusKar trips are limited to 60 km';
    return null;
  }

  static String? plateNumber(String? value) {
    final v = value?.trim().toUpperCase() ?? '';
    if (v.isEmpty) return 'Registration number is required';
    if (!_plateRegex.hasMatch(v)) return 'Use a format like AKD 123 or AKD-1234';
    return null;
  }

  static String? licenceNumber(String? value) {
    final v = value?.trim().toUpperCase() ?? '';
    if (v.isEmpty) return 'Driving licence number is required';
    if (!_licenceRegex.hasMatch(v)) return '6–15 letters or numbers';
    return null;
  }

  static String? otp(String? value) {
    final v = value?.trim() ?? '';
    if (!RegExp(r'^\d{6}$').hasMatch(v)) return 'Enter the 6-digit code';
    return null;
  }

  static String? minLength(String? value, int min, {String field = 'This field'}) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return '$field is required';
    if (v.length < min) return '$field must be at least $min characters';
    return null;
  }
}
