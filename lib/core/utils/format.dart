import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'currency.dart';

export 'currency.dart';

String _nfCode = '';
NumberFormat? _nf;

/// Memformat nominal dengan mata uang yang sedang dipilih (nama fungsi tetap `rp`).
String rp(int v) {
  if (_nf == null || _nfCode != currentCurrency.code) {
    _nfCode = currentCurrency.code;
    _nf = NumberFormat.currency(locale: currentCurrency.locale, symbol: currentCurrency.symbol, decimalDigits: 0);
  }
  return _nf!.format(v);
}

String dateLong(DateTime d) => DateFormat('EEEE, d MMMM yyyy', 'id_ID').format(d);
String dateShort(DateTime d) => DateFormat('d MMM yyyy', 'id_ID').format(d);
String monthYear(DateTime d) => DateFormat('MMMM yyyy', 'id_ID').format(d);

/// Mengubah "1500000" menjadi "1.500.000" (atau "1,500,000") saat mengetik.
class RupiahInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue old, TextEditingValue now) {
    var digits = now.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return const TextEditingValue(text: '');
    if (digits.length > 12) digits = digits.substring(0, 12);
    final s = formatDigits(int.parse(digits));
    return TextEditingValue(text: s, selection: TextSelection.collapsed(offset: s.length));
  }
}

int parseRupiah(String s) => int.tryParse(s.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
String formatDigits(int v) => NumberFormat.decimalPattern(currentCurrency.locale).format(v);
