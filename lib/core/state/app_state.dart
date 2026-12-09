import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../database/database_helper.dart';
import '../../database/models/models.dart';
import '../utils/currency.dart';

enum Period { day, week, month, year }

extension PeriodX on Period {
  String get label => const ['Hari', 'Minggu', 'Bulan', 'Tahun'][index];
  String get thisLabel => const ['hari ini', 'minggu ini', 'bulan ini', 'tahun ini'][index];
}

class ChartBucket {
  final String label;
  final int income, expense;
  ChartBucket(this.label, this.income, this.expense);
}

class AppState extends ChangeNotifier {
  final _db = DatabaseHelper.instance;
  late SharedPreferences _prefs;

  String userName = 'Pengguna';
  int initialBalance = 0;
  ThemeMode themeMode = ThemeMode.system;
  bool hideBalance = false;
  String currencyCode = 'IDR';
  String fontFamily = ''; // kosong = font bawaan sistem
  Period period = Period.month;
  List<Category> categories = [];
  List<TransactionItem> txs = [];

  Future<void> load() async {
    _prefs = await SharedPreferences.getInstance();
    themeMode = ThemeMode.values[_prefs.getInt('theme') ?? 0];
    hideBalance = _prefs.getBool('hide_balance') ?? false;
    fontFamily = _prefs.getString('font') ?? '';
    await _loadSettings();
    await reload();
  }

  Future<void> _loadSettings() async {
    userName = await _db.getSetting('user_name') ?? 'Pengguna';
    initialBalance = int.tryParse(await _db.getSetting('initial_balance') ?? '') ?? 0;
    final cur = currencyByCode(await _db.getSetting('currency') ?? 'IDR');
    currencyCode = cur.code;
    currentCurrency = cur;
  }

  /// Dipanggil setelah restore: muat ulang pengaturan + data.
  Future<void> reloadAll() async {
    await _loadSettings();
    await reload();
  }

  Future<void> reload() async {
    categories = await _db.getCategories();
    txs = await _db.getTransactions();
    notifyListeners();
  }

  Category? cat(int id) {
    for (final c in categories) {
      if (c.id == id) return c;
    }
    return null;
  }

  List<Category> catsOf(String type) => categories.where((c) => c.type == type).toList();

  Future<void> setUserName(String v) async {
    userName = v.trim().isEmpty ? 'Pengguna' : v.trim();
    await _db.setSetting('user_name', userName);
    notifyListeners();
  }

  Future<void> setInitialBalance(int v) async {
    initialBalance = v;
    await _db.setSetting('initial_balance', '$v');
    notifyListeners();
  }

  Future<void> setCurrency(String code) async {
    final cur = currencyByCode(code);
    currencyCode = cur.code;
    currentCurrency = cur;
    await _db.setSetting('currency', cur.code);
    notifyListeners();
  }

  Future<void> setFont(String family) async {
    fontFamily = family;
    await _prefs.setString('font', family);
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode m) async {
    themeMode = m;
    await _prefs.setInt('theme', m.index);
    notifyListeners();
  }

  Future<void> toggleHide() async {
    hideBalance = !hideBalance;
    await _prefs.setBool('hide_balance', hideBalance);
    notifyListeners();
  }

  void setPeriod(Period p) {
    period = p;
    notifyListeners();
  }

  Future<void> saveTx(TransactionItem t) async {
    await _db.saveTransaction(t);
    await reload();
  }

  Future<void> deleteTx(int id) async {
    await _db.deleteTransaction(id);
    await reload();
  }

  Future<void> saveCategory(Category c) async {
    await _db.saveCategory(c);
    await reload();
  }

  Future<void> deleteCategory(int id) async {
    await _db.deleteCategory(id);
    await reload();
  }

  Future<void> resetAll() async {
    await _db.clearAll();
    await _prefs.remove('theme');
    await _prefs.remove('hide_balance');
    await _prefs.remove('font');
    themeMode = ThemeMode.system;
    hideBalance = false;
    fontFamily = '';
    await _loadSettings();
    await reload();
  }

  // ---- perhitungan (semua integer)
  int sum(String type, DateTime a, DateTime b) => txs
      .where((t) => t.type == type && !t.date.isBefore(a) && t.date.isBefore(b))
      .fold(0, (s, t) => s + t.amount);

  int balanceUntil(DateTime endExclusive) =>
      initialBalance +
      txs.where((t) => t.date.isBefore(endExclusive)).fold(0, (s, t) => s + (t.type == 'income' ? t.amount : -t.amount));

  int get balance => initialBalance + txs.fold(0, (s, t) => s + (t.type == 'income' ? t.amount : -t.amount));

  (DateTime, DateTime) range(Period p) {
    final n = DateTime.now();
    final today = DateTime(n.year, n.month, n.day);
    if (p == Period.day) return (today, DateTime(today.year, today.month, today.day + 1));
    if (p == Period.week) {
      final s = DateTime(today.year, today.month, today.day - (today.weekday - 1));
      return (s, DateTime(s.year, s.month, s.day + 7));
    }
    if (p == Period.month) return (DateTime(today.year, today.month, 1), DateTime(today.year, today.month + 1, 1));
    return (DateTime(today.year, 1, 1), DateTime(today.year + 1, 1, 1));
  }

  int periodIncome() {
    final (a, b) = range(period);
    return sum('income', a, b);
  }

  int periodExpense() {
    final (a, b) = range(period);
    return sum('expense', a, b);
  }

  List<ChartBucket> chart() {
    final (s, e) = range(period);
    ChartBucket mk(String l, DateTime a, DateTime b) => ChartBucket(l, sum('income', a, b), sum('expense', a, b));
    if (period == Period.day) return [mk('Hari ini', s, e)];
    if (period == Period.week) {
      const l = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
      return List.generate(7, (i) => mk(l[i], DateTime(s.year, s.month, s.day + i), DateTime(s.year, s.month, s.day + i + 1)));
    }
    if (period == Period.month) {
      final days = DateTime(s.year, s.month + 1, 0).day;
      final edges = [1, 8, 15, 22, days + 1];
      return List.generate(4, (i) => mk('M${i + 1}', DateTime(s.year, s.month, edges[i]), DateTime(s.year, s.month, edges[i + 1])));
    }
    const m = ['J', 'F', 'M', 'A', 'M', 'J', 'J', 'A', 'S', 'O', 'N', 'D'];
    return List.generate(12, (i) => mk(m[i], DateTime(s.year, i + 1, 1), DateTime(s.year, i + 2, 1)));
  }
}
