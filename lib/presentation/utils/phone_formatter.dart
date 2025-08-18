import 'package:flutter/services.dart';

class PhoneFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final cleanValue = newValue.text.replaceAll(RegExp(r'[^\d]'), '');

    String formatted = '';
    for (int i = 0; i < cleanValue.length; i++) {
      if (i == 0) formatted += '(';
      if (i == 3) formatted += ') ';
      if (i == 6) formatted += '-';
      if (i == 8) formatted += '-';
      formatted += cleanValue[i];
    }

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
