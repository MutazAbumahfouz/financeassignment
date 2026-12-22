abstract final class BeneficiaryRules {
  static const maxActive = 5;
  static const maxNicknameLength = 20;

  static final _uaeMobile = RegExp(r'^(?:\+971|00971|971|0)?(5[024568]\d{7})$');

  static bool isNicknameValid(String nickname) {
    final trimmed = nickname.trim();
    return trimmed.isNotEmpty && trimmed.length <= maxNicknameLength;
  }

  // Accepts 050, 50, 971 and 00971, and always returns +971

  static String? normalizePhoneNumber(String input) {
    final compact = input.replaceAll(RegExp(r'[\s-]'), '');
    final match = _uaeMobile.firstMatch(compact);
    return match == null ? null : '+971${match.group(1)}';
  }
}
