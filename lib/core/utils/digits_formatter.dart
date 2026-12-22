final _thousands = RegExp(r'\B(?=(\d{3})+$)');

/// 85000 becomes "AED 850" and 12050 becomes "AED 120.50".
String formatFils(int fils) {
  final dirhams = (fils ~/ 100).toString().replaceAll(_thousands, ',');
  final remainder = fils % 100;
  if (remainder == 0) return 'AED $dirhams';
  return 'AED $dirhams.${remainder.toString().padLeft(2, '0')}';
}

/// +971505550142 becomes "+971 50 555 0142".
String formatPhoneNumber(String phoneNumber) {
  final match = RegExp(r'^\+971(\d{2})(\d{3})(\d{4})$').firstMatch(phoneNumber);
  if (match == null) return phoneNumber;
  return '+971 ${match.group(1)} ${match.group(2)} ${match.group(3)}';
}
