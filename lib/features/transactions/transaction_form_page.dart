import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../core/state/app_state.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/format.dart';
import '../../core/utils/icons.dart';
import '../../core/widgets/fcard.dart';
import '../../database/models/models.dart';

class TransactionFormPage extends StatefulWidget {
  final String type; // income | expense
  final TransactionItem? tx;
  final int? initialAmount;
  const TransactionFormPage({super.key, required this.type, this.tx, this.initialAmount});
  @override
  State<TransactionFormPage> createState() => _TransactionFormPageState();
}

class _TransactionFormPageState extends State<TransactionFormPage> {
  late final TextEditingController _amount = TextEditingController(
      text: widget.tx != null
          ? formatDigits(widget.tx!.amount)
          : (widget.initialAmount != null ? formatDigits(widget.initialAmount!) : ''));
  late final TextEditingController _note = TextEditingController(text: widget.tx?.note ?? '');
  late DateTime _date = widget.tx?.date ?? DateTime.now();
  int? _catId;
  String? _amountErr, _catErr;

  bool get _income => widget.type == 'income';
  bool get _edit => widget.tx != null;

  @override
  void initState() {
    super.initState();
    _catId = widget.tx?.categoryId;
  }

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final d = await showDatePicker(
        context: context, initialDate: _date, firstDate: DateTime(2000), lastDate: DateTime(2100));
    if (d != null) setState(() => _date = d);
  }

  Future<void> _save() async {
    final amount = parseRupiah(_amount.text);
    setState(() {
      _amountErr = amount <= 0 ? 'Masukkan nominal lebih dari 0' : null;
      _catErr = _catId == null ? 'Pilih kategori' : null;
    });
    if (_amountErr != null || _catErr != null) return;
    final st = context.read<AppState>();
    final messenger = ScaffoldMessenger.of(context);
    final nav = Navigator.of(context);
    final now = DateTime.now();
    await st.saveTx(TransactionItem(
      id: widget.tx?.id,
      type: widget.type,
      amount: amount,
      categoryId: _catId!,
      date: _date,
      note: _note.text.trim(),
      createdAt: widget.tx?.createdAt ?? now,
      updatedAt: now,
    ));
    nav.pop();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(_edit ? 'Transaksi diperbarui' : 'Transaksi berhasil disimpan')));
  }

  Future<void> _delete() async {
    if (!await confirmDialog(context, 'Hapus transaksi?', 'Saldo akan diperbarui otomatis.')) return;
    if (!mounted) return;
    final st = context.read<AppState>();
    final messenger = ScaffoldMessenger.of(context);
    final nav = Navigator.of(context);
    await st.deleteTx(widget.tx!.id!);
    nav.pop();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('Transaksi dihapus')));
  }

  @override
  Widget build(BuildContext context) {
    final cats = context.watch<AppState>().catsOf(widget.type);
    final col = _income ? C.income : C.expense;
    return Scaffold(
      appBar: AppBar(
        title: Text('${_edit ? 'Edit' : 'Tambah'} ${_income ? 'Pemasukan' : 'Pengeluaran'}'),
        actions: [if (_edit) IconButton(onPressed: _delete, icon: const Icon(Icons.delete_outline_rounded))],
      ),
      body: ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 32), children: [
        const Text('Nominal', style: TextStyle(fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        TextField(
          controller: _amount,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly, RupiahInputFormatter()],
          style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: col),
          decoration: InputDecoration(prefixText: '${currentCurrency.label} ', hintText: '0', errorText: _amountErr),
        ),
        const SizedBox(height: 20),
        const Text('Kategori', style: TextStyle(fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final c in cats)
            ChoiceChip(
              avatar: Icon(iconOf(c.icon), size: 18),
              label: Text(c.name),
              selected: _catId == c.id,
              onSelected: (_) => setState(() {
                _catId = c.id;
                _catErr = null;
              }),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
        ]),
        if (_catErr != null)
          Padding(padding: const EdgeInsets.only(top: 6), child: Text(_catErr!, style: const TextStyle(color: C.expense, fontSize: 12))),
        const SizedBox(height: 20),
        const Text('Tanggal', style: TextStyle(fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        FCard(
          onTap: _pickDate,
          child: Row(children: [
            const Icon(Icons.calendar_today_rounded, size: 20, color: C.grey),
            const SizedBox(width: 12),
            Text(dateLong(_date)),
          ]),
        ),
        const SizedBox(height: 20),
        const Text('Catatan (opsional)', style: TextStyle(fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        TextField(controller: _note, maxLines: 2, maxLength: 120, decoration: const InputDecoration(hintText: 'Tulis catatan...')),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: _save,
          style: FilledButton.styleFrom(backgroundColor: col, foregroundColor: Colors.white),
          child: Text(_edit ? 'Simpan Perubahan' : 'Simpan'),
        ),
      ]),
    );
  }
}
