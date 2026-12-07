import 'dart:convert';
import '../../database/database_helper.dart';

class BackupService {
  static final _dateRe = RegExp(r'^\d{4}-\d{2}-\d{2}$');

  static Future<String> create() async {
    final data = await DatabaseHelper.instance.exportAll();
    return const JsonEncoder.withIndent('  ').convert({
      'app': 'FINTRACK',
      'version': 1,
      'exported_at': DateTime.now().toIso8601String(),
      ...data,
    });
  }

  /// Memvalidasi isi file backup. Melempar [FormatException] berisi pesan yang bisa ditampilkan.
  static Map<String, dynamic> parse(String text) {
    dynamic j;
    try {
      j = jsonDecode(text);
    } catch (_) {
      throw const FormatException('File bukan JSON yang valid.');
    }
    if (j is! Map || j['app'] != 'FINTRACK') throw const FormatException('Ini bukan file backup FINTRACK.');
    if (j['version'] != 1) throw const FormatException('Versi backup tidak didukung.');
    final cats = j['categories'], txs = j['transactions'], settings = j['settings'];
    if (cats is! List || txs is! List || settings is! Map) throw const FormatException('Struktur backup tidak lengkap.');

    const bad = FormatException('Data backup rusak atau tidak konsisten.');
    final ids = <int>{};
    final defaults = <String>{};
    for (final c in cats) {
      if (c is! Map ||
          c['id'] is! int ||
          c['name'] is! String ||
          (c['name'] as String).trim().isEmpty ||
          !const ['income', 'expense'].contains(c['type']) ||
          c['icon'] is! String ||
          c['is_default'] is! int) {
        throw bad;
      }
      if (!ids.add(c['id'] as int)) throw bad;
      if (c['is_default'] == 1) defaults.add(c['type'] as String);
    }
    if (defaults.length != 2) throw bad;
    for (final x in txs) {
      if (x is! Map ||
          x['id'] is! int ||
          !const ['income', 'expense'].contains(x['type']) ||
          x['amount'] is! int ||
          (x['amount'] as int) <= 0 ||
          x['category_id'] is! int ||
          !ids.contains(x['category_id']) ||
          x['transaction_date'] is! String ||
          !_dateRe.hasMatch(x['transaction_date'] as String) ||
          DateTime.tryParse(x['transaction_date'] as String) == null ||
          DateTime.tryParse('${x['created_at']}') == null ||
          DateTime.tryParse('${x['updated_at']}') == null ||
          (x['note'] != null && x['note'] is! String)) {
        throw bad;
      }
    }
    return Map<String, dynamic>.from(j);
  }

  static Future<void> restore(Map<String, dynamic> data) => DatabaseHelper.instance.importAll(data);
}
