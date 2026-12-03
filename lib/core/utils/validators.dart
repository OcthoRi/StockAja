import '../constants/app_constants.dart';

class Validators {
  static final RegExp _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  static String? identifier(String? value) {
    final text = (value ?? '').trim();
    if (text.isEmpty) return 'Email atau username wajib diisi';
    if (text.contains('@')) {
      return _emailPattern.hasMatch(text) ? null : 'Format email tidak valid';
    }
    if (text.length < AppConstants.minIdentifierLength) {
      return 'Username minimal ${AppConstants.minIdentifierLength} karakter';
    }
    return null;
  }

  static String? password(String? value) {
    final text = value ?? '';
    if (text.isEmpty) return 'Password wajib diisi';
    if (text.length < AppConstants.minPasswordLength) {
      return 'Password minimal ${AppConstants.minPasswordLength} karakter';
    }
    return null;
  }

  static String? quantity(String? value, {int max = 10000}) {
    final text = (value ?? '').trim();
    if (text.isEmpty) return 'Jumlah wajib diisi';
    final parsed = int.tryParse(text);
    if (parsed == null || parsed <= 0) return 'Jumlah harus lebih dari 0';
    if (parsed > max) return 'Jumlah maksimal $max';
    return null;
  }

  static String? requiredText(String? value, String label) {
    if ((value ?? '').trim().isEmpty) return '$label wajib diisi';
    return null;
  }
}