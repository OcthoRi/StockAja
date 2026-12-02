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
}