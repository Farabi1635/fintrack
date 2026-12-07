import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

final _rp = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
String rp(int v) => _rp.format(v);
String dateLong(DateTime d) => DateFormat('EEEE, d MMMM yyyy', 'id_ID').format(d);
String dateShort(DateTime d) => DateFormat('d MMM yyyy', 'id_ID').format(d);
String monthYear(DateTime d) => DateFormat('MMMM yyyy', 'id_ID').format(d);

/// Mengubah "1500000" menjadi "1.500.000" saat mengetik.
class RupiahInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue old, TextEditingValue now) {
    var digits = now.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return const TextEditingValue(text: '');
    if (digits.length > 12) digits = digits.substring(0, 12);
    final s = NumberFormat.decimalPattern('id_ID').format(int.parse(digits));
    return TextEditingValue(text: s, selection: TextSelection.collapsed(offset: s.length));
  }
}

int parseRupiah(String s) => int.tryParse(s.replaceAll('.', '')) ?? 0;
String formatDigits(int v) => NumberFormat.decimalPattern('id_ID').format(v);
