import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import 'models/models.dart';

class DatabaseHelper {
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();
  Database? _db;

  Future<Database> get db async => _db ??= await _open();

  Future<Database> _open() async {
    final path = p.join(await getDatabasesPath(), 'fintrack.db');
    return openDatabase(path, version: 1, onCreate: (d, v) async {
      await d.execute('''CREATE TABLE categories(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        type TEXT NOT NULL,
        icon TEXT NOT NULL,
        is_default INTEGER NOT NULL DEFAULT 0)''');
      await d.execute('''CREATE TABLE transactions(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        type TEXT NOT NULL,
        amount INTEGER NOT NULL,
        category_id INTEGER NOT NULL,
        transaction_date TEXT NOT NULL,
        note TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL)''');
      await d.execute('CREATE INDEX idx_tx_date ON transactions(transaction_date)');
      await d.execute('CREATE TABLE app_settings(key TEXT PRIMARY KEY, value TEXT)');
      await _seed(d.batch());
    });
  }

  static const _income = [
    ['Gaji', 'salary'], ['Usaha', 'business'], ['Bonus', 'bonus'],
    ['Hadiah', 'gift'], ['Freelance', 'freelance'], ['Lainnya', 'other'],
  ];
  static const _expense = [
    ['Makanan', 'food'], ['Transportasi', 'transport'], ['Belanja', 'shopping'],
    ['Rumah tangga', 'home'], ['Tagihan', 'bill'], ['Pendidikan', 'education'],
    ['Kesehatan', 'health'], ['Hiburan', 'fun'], ['Lainnya', 'other'],
  ];

  Future<void> _seed(Batch b) async {
    for (final c in _income) {
      b.insert('categories', {'name': c[0], 'type': 'income', 'icon': c[1], 'is_default': c[0] == 'Lainnya' ? 1 : 0});
    }
    for (final c in _expense) {
      b.insert('categories', {'name': c[0], 'type': 'expense', 'icon': c[1], 'is_default': c[0] == 'Lainnya' ? 1 : 0});
    }
    await b.commit(noResult: true);
  }

  // ---- categories
  Future<List<Category>> getCategories() async =>
      (await (await db).query('categories', orderBy: 'id ASC')).map(Category.fromMap).toList();

  Future<void> saveCategory(Category c) async {
    final d = await db;
    if (c.id == null) {
      await d.insert('categories', c.toMap());
    } else {
      await d.update('categories', {'name': c.name, 'icon': c.icon}, where: 'id=?', whereArgs: [c.id]);
    }
  }

  /// Transaksi pada kategori yang dihapus dipindahkan ke "Lainnya" (jenis sama).
  Future<void> deleteCategory(int id) async {
    final d = await db;
    final rows = await d.query('categories', where: 'id=?', whereArgs: [id]);
    if (rows.isEmpty) return;
    final c = Category.fromMap(rows.first);
    if (c.isDefault) return;
    final fb = await d.query('categories', where: 'type=? AND is_default=1', whereArgs: [c.type]);
    await d.transaction((t) async {
      await t.update('transactions', {'category_id': fb.first['id']}, where: 'category_id=?', whereArgs: [id]);
      await t.delete('categories', where: 'id=?', whereArgs: [id]);
    });
  }

  // ---- transactions
  Future<List<TransactionItem>> getTransactions() async => (await (await db)
          .query('transactions', orderBy: 'transaction_date DESC, id DESC'))
      .map(TransactionItem.fromMap)
      .toList();

  Future<void> saveTransaction(TransactionItem t) async {
    final d = await db;
    if (t.id == null) {
      await d.insert('transactions', t.toMap());
    } else {
      await d.update('transactions', t.toMap(), where: 'id=?', whereArgs: [t.id]);
    }
  }

  Future<void> deleteTransaction(int id) async =>
      (await db).delete('transactions', where: 'id=?', whereArgs: [id]);

  // ---- settings
  Future<String?> getSetting(String k) async {
    final r = await (await db).query('app_settings', where: 'key=?', whereArgs: [k]);
    return r.isEmpty ? null : r.first['value'] as String?;
  }

  Future<void> setSetting(String k, String v) async => (await db)
      .insert('app_settings', {'key': k, 'value': v}, conflictAlgorithm: ConflictAlgorithm.replace);

  // ---- backup / restore
  Future<Map<String, Object?>> exportAll() async {
    final d = await db;
    final settings = {for (final r in await d.query('app_settings')) r['key'] as String: r['value']};
    return {
      'settings': settings,
      'categories': await d.query('categories', orderBy: 'id'),
      'transactions': await d.query('transactions', orderBy: 'id'),
    };
  }

  /// Mengganti seluruh data dalam satu transaksi database (semua berhasil atau tidak sama sekali).
  Future<void> importAll(Map<String, dynamic> data) async {
    final d = await db;
    await d.transaction((t) async {
      await t.delete('transactions');
      await t.delete('categories');
      await t.delete('app_settings');
      for (final c in data['categories'] as List) {
        await t.insert('categories', {
          'id': c['id'], 'name': c['name'], 'type': c['type'], 'icon': c['icon'], 'is_default': c['is_default'],
        });
      }
      for (final x in data['transactions'] as List) {
        await t.insert('transactions', {
          'id': x['id'], 'type': x['type'], 'amount': x['amount'], 'category_id': x['category_id'],
          'transaction_date': x['transaction_date'], 'note': x['note'] ?? '',
          'created_at': x['created_at'], 'updated_at': x['updated_at'],
        });
      }
      for (final e in (data['settings'] as Map).entries) {
        await t.insert('app_settings', {'key': '${e.key}', 'value': '${e.value}'});
      }
    });
  }

  Future<void> clearAll() async {
    final d = await db;
    await d.transaction((t) async {
      await t.delete('transactions');
      await t.delete('categories');
      await t.delete('app_settings');
      await _seed(t.batch());
    });
  }
}
