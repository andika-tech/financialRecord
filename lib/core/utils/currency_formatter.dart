import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

class CurrencyFormatter {
  const CurrencyFormatter._();

  static final _rupiah =
      NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
  static final _plain = NumberFormat.decimalPattern('id_ID');

  /// 5000000 -> "Rp 5.000.000"
  static String format(int value) => _rupiah.format(value);

  /// 5000000 -> "5.000.000" (untuk isi kolom input)
  static String plain(int value) => _plain.format(value);

  /// "5.000.000" -> 5000000
  static int? parse(String text) => int.tryParse(text.replaceAll('.', ''));
}

/// Memberi titik ribuan otomatis saat mengetik nominal.
/// Pasang setelah [FilteringTextInputFormatter.digitsOnly].
class ThousandsInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final digits = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return newValue.copyWith(text: '');
    final formatted = CurrencyFormatter.plain(int.parse(digits));
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
