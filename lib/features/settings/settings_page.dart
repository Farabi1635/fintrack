import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../core/services/backup_service.dart';
import '../../core/services/export_service.dart';
import '../../core/services/file_saver.dart';
import '../../core/state/app_state.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/format.dart';
import '../../core/widgets/fcard.dart';
import '../../core/widgets/logo.dart';
import '../categories/categories_page.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  Future<void> _backup(BuildContext context) async {
    try {
      final json = await BackupService.create();
      final d = DateTime.now();
      final name = 'fintrack_backup_${d.year}${d.month.toString().padLeft(2, '0')}${d.day.toString().padLeft(2, '0')}.json';
      final ok = await saveBytes(name, Uint8List.fromList(utf8.encode(json)), 'json');
      if (context.mounted && ok) toast(context, 'Backup berhasil disimpan');
    } catch (e) {
      if (context.mounted) toast(context, 'Backup gagal: $e');
    }
  }

  Future<void> _restore(BuildContext context, AppState s) async {
    try {
      final text = await pickJsonText();
      if (text == null) return;
      final data = BackupService.parse(text);
      if (!context.mounted) return;
      final n = (data['transactions'] as List).length;
      final ok = await confirmDialog(context, 'Ganti data dengan backup?',
          'Backup berisi $n transaksi. Seluruh data saat ini akan DIGANTI dan tidak dapat dikembalikan.', ok: 'Restore');
      if (!ok) return;
      await BackupService.restore(data);
      await s.reloadAll();
      if (context.mounted) toast(context, 'Restore berhasil: $n transaksi dipulihkan');
    } on FormatException catch (e) {
      if (context.mounted) toast(context, 'Restore gagal: ${e.message}');
    } catch (e) {
      if (context.mounted) toast(context, 'Restore gagal: $e');
    }
  }

  Future<void> _exportCsv(BuildContext context, AppState s) async {
    if (s.txs.isEmpty) {
      toast(context, 'Belum ada transaksi untuk diekspor');
      return;
    }
    try {
      final all = [...s.txs]..sort((a, b) => a.date.compareTo(b.date));
      final ok = await saveBytes('fintrack_semua_transaksi.csv', ExportService.csv(s, all), 'csv');
      if (context.mounted && ok) toast(context, 'CSV berhasil disimpan');
    } catch (e) {
      if (context.mounted) toast(context, 'Ekspor gagal: $e');
    }
  }

  Future<void> _editName(BuildContext context, AppState s) async {
    final c = TextEditingController(text: s.userName == 'Pengguna' ? '' : s.userName);
    final ok = await _input(context, 'Nama pengguna', TextField(controller: c, maxLength: 24, decoration: const InputDecoration(hintText: 'Nama Anda')));
    if (ok) {
      await s.setUserName(c.text);
      if (context.mounted) toast(context, 'Nama disimpan');
    }
  }

  Future<void> _editBalance(BuildContext context, AppState s) async {
    final c = TextEditingController(text: s.initialBalance == 0 ? '' : formatDigits(s.initialBalance));
    final ok = await _input(
      context,
      'Saldo awal',
      TextField(
        controller: c,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly, RupiahInputFormatter()],
        decoration: const InputDecoration(prefixText: 'Rp ', hintText: '0'),
      ),
    );
    if (ok) {
      await s.setInitialBalance(parseRupiah(c.text));
      if (context.mounted) toast(context, 'Saldo awal disimpan');
    }
  }

  Future<bool> _input(BuildContext context, String title, Widget field) async {
    final r = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: Text(title),
        content: field,
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Batal')),
          TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Simpan')),
        ],
      ),
    );
    return r ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    return ListView(padding: const EdgeInsets.fromLTRB(20, 12, 20, 24), children: [
            const Text('Pengaturan', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
      const SizedBox(height: 16),
      FCard(
        child: Row(children: [
          const FintrackMark(size: 56),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('FINTRACK', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, letterSpacing: 2)),
              SizedBox(height: 2),
              Text('Manage Money, Live Better.', style: TextStyle(color: C.grey, fontSize: 13)),
            ]),
          ),
        ]),
      ),
      const SizedBox(height: 16),
      _Section('Profil & Saldo', [
        _Row(Icons.person_rounded, 'Nama pengguna', s.userName, () => _editName(context, s)),
        _Row(Icons.account_balance_wallet_rounded, 'Saldo awal', rp(s.initialBalance), () => _editBalance(context, s)),
        const _Row(Icons.payments_rounded, 'Mata uang', 'Rupiah (IDR)', null),
      ]),
      const SizedBox(height: 16),
      FCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Row(children: [Icon(Icons.palette_rounded, color: C.forest), SizedBox(width: 12), Text('Tampilan', style: TextStyle(fontWeight: FontWeight.w700))]),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: SegmentedButton<ThemeMode>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(value: ThemeMode.system, label: Text('Sistem')),
                ButtonSegment(value: ThemeMode.light, label: Text('Terang')),
                ButtonSegment(value: ThemeMode.dark, label: Text('Gelap')),
              ],
              selected: {s.themeMode},
              onSelectionChanged: (v) => s.setThemeMode(v.first),
            ),
          ),
        ]),
      ),
      const SizedBox(height: 16),
      _Section('Backup & Ekspor', [
        _Row(Icons.backup_rounded, 'Backup data (JSON)', '', () => _backup(context)),
        _Row(Icons.restore_rounded, 'Restore data', '', () => _restore(context, s)),
        _Row(Icons.table_chart_rounded, 'Ekspor semua transaksi (CSV)', '', () => _exportCsv(context, s)),
      ]),
      const SizedBox(height: 16),
      _Section('Data', [
        _Row(Icons.category_rounded, 'Kelola kategori', '', () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const CategoriesPage()))),
        _Row(Icons.delete_forever_rounded, 'Hapus seluruh data', '', () async {
          if (await confirmDialog(context, 'Hapus seluruh data?', 'Semua transaksi, kategori kustom, dan pengaturan akan dihapus permanen.', ok: 'Hapus semua')) {
            await s.resetAll();
            if (context.mounted) toast(context, 'Seluruh data telah dihapus');
          }
        }, danger: true),
      ]),
      const SizedBox(height: 16),
      _Section('Tentang', [
        _Row(Icons.info_rounded, 'Informasi aplikasi', 'v1.0.0', () => showAboutDialog(
              context: context,
              applicationIcon: const FintrackMark(size: 48),
              applicationName: 'FINTRACK',
              applicationVersion: '1.0.0',
              children: const [Text('Manage Money, Live Better.\nSeluruh data tersimpan lokal di perangkat Anda.')],
            )),
      ]),
    ]);
  }
}

class _Section extends StatelessWidget {
  final String title;
  final List<Widget> rows;
  const _Section(this.title, this.rows);
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(padding: const EdgeInsets.only(left: 4, bottom: 8), child: Text(title, style: const TextStyle(color: C.grey, fontWeight: FontWeight.w700, fontSize: 13))),
        FCard(padding: const EdgeInsets.symmetric(vertical: 4), child: Column(children: rows)),
      ]);
}

class _Row extends StatelessWidget {
  final IconData icon;
  final String title, value;
  final VoidCallback? onTap;
  final bool danger;
  const _Row(this.icon, this.title, this.value, this.onTap, {this.danger = false});
  @override
  Widget build(BuildContext context) => ListTile(
        onTap: onTap,
        leading: Icon(icon, color: danger ? C.expense : C.forest),
        title: Text(title, style: TextStyle(fontWeight: FontWeight.w600, color: danger ? C.expense : null)),
        trailing: Row(mainAxisSize: MainAxisSize.min, children: [
          if (value.isNotEmpty) Text(value, style: const TextStyle(color: C.grey)),
          if (onTap != null) const Icon(Icons.chevron_right_rounded, color: C.grey),
        ]),
      );
}
