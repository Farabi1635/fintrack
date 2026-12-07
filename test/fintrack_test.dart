import 'package:fintrack/core/services/backup_service.dart';
import 'package:fintrack/core/state/app_state.dart';
import 'package:fintrack/database/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

TransactionItem tx(String type, int amount, DateTime d) =>
    TransactionItem(type: type, amount: amount, categoryId: 1, date: d, createdAt: d, updatedAt: d);

void main() {
  test('saldo = saldo awal + pemasukan - pengeluaran', () {
    final s = AppState()
      ..initialBalance = 1000000
      ..txs = [
        tx('income', 500000, DateTime(2026, 1, 5)),
        tx('expense', 200000, DateTime(2026, 1, 6)),
        tx('expense', 50000, DateTime(2026, 2, 1)),
      ];
    expect(s.balance, 1250000);
    expect(s.sum('expense', DateTime(2026, 1, 1), DateTime(2026, 2, 1)), 200000);
    expect(s.balanceUntil(DateTime(2026, 2, 1)), 1300000);
  });

  const valid = '''{"app":"FINTRACK","version":1,"settings":{"user_name":"A"},
  "categories":[{"id":1,"name":"Lainnya","type":"income","icon":"other","is_default":1},
                {"id":2,"name":"Lainnya","type":"expense","icon":"other","is_default":1}],
  "transactions":[{"id":1,"type":"income","amount":1000,"category_id":1,"transaction_date":"2026-01-05",
                   "note":"","created_at":"2026-01-05T10:00:00","updated_at":"2026-01-05T10:00:00"}]}''';

  test('backup valid diterima', () => expect(BackupService.parse(valid)['version'], 1));
  test('backup rusak ditolak', () {
    expect(() => BackupService.parse('bukan json'), throwsFormatException);
    expect(() => BackupService.parse('{"app":"LAIN"}'), throwsFormatException);
    expect(() => BackupService.parse(valid.replaceAll('"category_id":1', '"category_id":99')), throwsFormatException);
  });
}
