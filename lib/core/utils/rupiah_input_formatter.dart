import 'package:flutter/services.dart';

import 'currency_formatter.dart';

class RupiahInputFormatter extends TextInputFormatter {
  static const int maxDigits = 9;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return const TextEditingValue(text: '');
    final limited =
        digits.length > maxDigits ? digits.substring(0, maxDigits) : digits;
    final text = thousands(int.parse(limited));
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}