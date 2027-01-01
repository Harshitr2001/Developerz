String? Function(String?) validateRequired(String label) =>
    (value) => (value ?? '').trim().isEmpty ? '$label is required' : null;

String? validateEmail(String? value) {
  final isEmail = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch((value ?? '').trim());
  return isEmail ? null : 'Enter a valid email address';
}

String? validateNewPassword(String? value) =>
    (value ?? '').length < 8 ? 'Use at least 8 characters' : null;

String? validateCode(String? value) =>
    RegExp(r'^\d{6}$').hasMatch((value ?? '').trim()) ? null : 'Enter the 6-digit code';

/// Accepts an empty value, and links typed without https://.
String? validateLink(String? value) {
  final link = withHttps(value ?? '');
  if (link.isEmpty) return null;
  final uri = Uri.tryParse(link);
  final isWeb = uri != null && (uri.isScheme('https') || uri.isScheme('http'));
  return isWeb && uri.host.contains('.') ? null : 'Enter a web address, such as example.com';
}

String withHttps(String value) {
  final link = value.trim();
  return link.isEmpty || link.contains('://') ? link : 'https://$link';
}
