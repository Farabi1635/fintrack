import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/state/app_state.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/format.dart';
import '../../core/widgets/fcard.dart';
import '../../core/widgets/tx_tile.dart';
import '../../database/models/models.dart';
import 'transaction_form_page.dart';

class TransactionsPage extends StatefulWidget {
  const TransactionsPage({super.key});
  @override
  State<TransactionsPage> createState() => _TransactionsPageState();
}

class _TransactionsPageState extends State<TransactionsPage> {
  String _q = '';
  String? _type;
  int? _catId;
  DateTimeRange? _range;

  void _open(TransactionItem t) => Navigator.of(context)
      .push(MaterialPageRoute(builder: (_) => TransactionFormPage(type: t.type, tx: t)));

  Future<void> _pickRange() async {
    final r = await showDateRangePicker(
        context: context, firstDate: DateTime(2000), lastDate: DateTime(2100), initialDateRange: _range);
    if (r != null) setState(() => _range = r);
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final q = _q.toLowerCase();
    final list = s.txs.where((t) {
      if (_type != null && t.type != _type) return false;
      if (_catId != null && t.categoryId != _catId) return false;
      if (_range != null) {
        final a = DateTime(_range!.start.year, _range!.start.month, _range!.start.day);
        final b = DateTime(_range!.end.year, _range!.end.month, _range!.end.day);
        if (t.date.isBefore(a) || t.date.isAfter(b)) return false;
      }
      if (q.isNotEmpty) {
        final name = s.cat(t.categoryId)?.name.toLowerCase() ?? '';
        if (!t.note.toLowerCase().contains(q) && !name.contains(q)) return false;
      }
      return true;
    }).toList();

    final catChoices = _type == null ? s.categories : s.catsOf(_type!);
    final rows = <Widget>[];
    DateTime? last;
    for (final t in list) {
      if (last == null || last != t.date) {
        rows.add(Padding(
          padding: const EdgeInsets.fromLTRB(4, 14, 0, 8),
          child: Text(dateLong(t.date), style: const TextStyle(color: C.grey, fontWeight: FontWeight.w700, fontSize: 13)),
        ));
        last = t.date;
      }
      rows.add(Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Dismissible(
          key: ValueKey('tx_${t.id}'),
          direction: DismissDirection.endToStart,
          background: Container(
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 22),
            decoration: BoxDecoration(color: C.expense, borderRadius: BorderRadius.circular(20)),
            child: const Icon(Icons.delete_rounded, color: Colors.white),
          ),
          confirmDismiss: (_) async {
            if (await confirmDialog(context, 'Hapus transaksi?', 'Saldo akan diperbarui otomatis.')) {
              await s.deleteTx(t.id!);
              if (mounted) toast(context, 'Transaksi dihapus');
            }
            return false;
          },
          child: TxTile(tx: t, cat: s.cat(t.categoryId), onTap: () => _open(t)),
        ),
      ));
    }

    return Column(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Transaksi', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
          const SizedBox(height: 12),
          TextField(
            onChanged: (v) => setState(() => _q = v),
            decoration: const InputDecoration(prefixIcon: Icon(Icons.search_rounded), hintText: 'Cari kategori atau catatan'),
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(children: [
              for (final e in const [[null, 'Semua'], ['income', 'Pemasukan'], ['expense', 'Pengeluaran']])
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(e[1]!),
                    selected: _type == e[0],
                    onSelected: (_) => setState(() {
                      _type = e[0];
                      _catId = null;
                    }),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                ),
              ActionChip(
                avatar: const Icon(Icons.date_range_rounded, size: 18),
                label: Text(_range == null ? 'Tanggal' : '${dateShort(_range!.start)} - ${dateShort(_range!.end)}'),
                onPressed: _pickRange,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              if (_range != null)
                IconButton(onPressed: () => setState(() => _range = null), icon: const Icon(Icons.close_rounded, size: 18)),
            ]),
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<int?>(
            value: _catId,
            isExpanded: true,
            decoration: const InputDecoration(prefixIcon: Icon(Icons.category_rounded)),
            items: [
              const DropdownMenuItem<int?>(value: null, child: Text('Semua kategori')),
              for (final c in catChoices)
                DropdownMenuItem<int?>(
                  value: c.id,
                  child: Text(_type == null ? '${c.name} (${c.type == 'income' ? 'masuk' : 'keluar'})' : c.name),
                ),
            ],
            onChanged: (v) => setState(() => _catId = v),
          ),
        ]),
      ),
      Expanded(
        child: rows.isEmpty
            ? Center(child: Text(s.txs.isEmpty ? 'Belum ada transaksi' : 'Tidak ada transaksi yang cocok', style: const TextStyle(color: C.grey)))
            : ListView(padding: const EdgeInsets.fromLTRB(20, 0, 20, 24), children: rows),
      ),
    ]);
  }
}
