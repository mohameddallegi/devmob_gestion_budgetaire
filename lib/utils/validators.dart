final RegExp _emailPattern = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

bool isValidEmail(String value) => _emailPattern.hasMatch(value.trim());

String? requiredField(String? value, String message) =>
    (value == null || value.trim().isEmpty) ? message : null;

String? passwordRule(String? value) {
  if (value == null || value.length < 6) {
    return 'Use at least 6 characters';
  }
  return null;
}
