import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/services/export_service.dart';
import '../../core/services/file_saver.dart';
import '../../core/state/app_state.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/format.dart';
import '../../core/utils/icons.dart';
import '../../core/widgets/fcard.dart';

const _palette = [Color(0xFF1D4ED8), Color(0xFF3B82F6), Color(0xFF60A5FA), Color(0xFF93C5FD), Color(0xFF1E3A8A), Color(0xFF0EA5E9), Color(0xFF0369A1), Color(0xFFBFDBFE)];
class ReportsPage extends StatefulWidget {
  const ReportsPage({super.key});
  @override
  State<ReportsPage> createState() => _ReportsPageState();
}

class _ReportsPageState extends State<ReportsPage> {
  DateTime _m = DateTime(DateTime.now().year, DateTime.now().month);

  void _shift(int d) => setState(() => _m = DateTime(_m.year, _m.month + d));

  Future<void> _pickMonth() async {
    final d = await showDatePicker(
      context: context, initialDate: _m, firstDate: DateTime(2000), lastDate: DateTime(2100),
      initialDatePickerMode: DatePickerMode.year, helpText: 'Pilih bulan & tahun');
    if (d != null) setState(() => _m = DateTime(d.year, d.month));
  }

  String _file(String ext) => 'fintrack_${_m.year}-${_m.month.toString().padLeft(2, '0')}.$ext';

  Future<void> _export(bool pdf) async {
    final s = context.read<AppState>();
    try {
      final bytes = pdf ? await ExportService.pdf(s, _m) : ExportService.csv(s, ExportService.inMonth(s, _m));
      final ok = await saveBytes(_file(pdf ? 'pdf' : 'csv'), bytes, pdf ? 'pdf' : 'csv');
      if (mounted && ok) toast(context, 'Laporan ${pdf ? 'PDF' : 'CSV'} berhasil disimpan');
    } catch (e) {
      if (mounted) toast(context, 'Gagal mengekspor: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final end = DateTime(_m.year, _m.month + 1, 1);
    final inc = s.sum('income', _m, end);
    final exp = s.sum('expense', _m, end);
    final byCat = <int, int>{};
    for (final t in s.txs) {
      if (t.type == 'expense' && !t.date.isBefore(_m) && t.date.isBefore(end)) {
        byCat[t.categoryId] = (byCat[t.categoryId] ?? 0) + t.amount;
      }
    }
    final entries = byCat.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    final months = [for (var i = 5; i >= 0; i--) DateTime(_m.year, _m.month - i)];

    return ListView(padding: const EdgeInsets.fromLTRB(20, 12, 20, 24), children: [
      const Text('Laporan', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
      const SizedBox(height: 12),
      Row(children: [
        IconButton(onPressed: () => _shift(-1), icon: const Icon(Icons.chevron_left_rounded)),
        Expanded(
          child: InkWell(
            onTap: _pickMonth,
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Center(child: Text(monthYear(_m), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17))),
            ),
          ),
        ),
        IconButton(onPressed: () => _shift(1), icon: const Icon(Icons.chevron_right_rounded)),
      ]),
      const SizedBox(height: 8),
      Row(children: [
        Expanded(child: _Box('Pemasukan', rp(inc), C.income)),
        const SizedBox(width: 12),
        Expanded(child: _Box('Pengeluaran', rp(exp), C.expense)),
      ]),
      const SizedBox(height: 12),
      FCard(
        color: C.forest,
        child: Row(children: [
          const Text('Saldo akhir bulan', style: TextStyle(color: C.mint)),
          const Spacer(),
          Text(rp(s.balanceUntil(end)), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 18)),
        ]),
      ),
      const SizedBox(height: 18),
      Row(children: [
        Expanded(child: OutlinedButton.icon(onPressed: () => _export(true), icon: const Icon(Icons.picture_as_pdf_rounded), label: const Text('Ekspor PDF'),
            style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))))),
        const SizedBox(width: 12),
        Expanded(child: OutlinedButton.icon(onPressed: () => _export(false), icon: const Icon(Icons.table_chart_rounded), label: const Text('Ekspor CSV'),
            style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))))),
      ]),
      const SizedBox(height: 22),
      const Text('Pemasukan vs pengeluaran', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
      const SizedBox(height: 10),
      FCard(child: SizedBox(height: 190, child: _MonthlyBars(months: months, s: s))),
      const SizedBox(height: 22),
      const Text('Pengeluaran per kategori', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
      const SizedBox(height: 10),
      if (entries.isEmpty)
        const FCard(child: Center(child: Padding(padding: EdgeInsets.all(14), child: Text('Belum ada pengeluaran bulan ini', style: TextStyle(color: C.grey)))))
      else ...[
        FCard(
          child: SizedBox(
            height: 190,
            child: PieChart(PieChartData(
              sectionsSpace: 3,
              centerSpaceRadius: 48,
              sections: [
                for (var i = 0; i < entries.length; i++)
                  PieChartSectionData(value: entries[i].value.toDouble(), color: _palette[i % _palette.length], radius: 34, showTitle: false),
              ],
            )),
          ),
        ),
        const SizedBox(height: 10),
        for (var i = 0; i < entries.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: FCard(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(children: [
                Container(width: 12, height: 12, decoration: BoxDecoration(color: _palette[i % _palette.length], shape: BoxShape.circle)),
                const SizedBox(width: 10),
                Icon(iconOf(s.cat(entries[i].key)?.icon ?? ''), size: 20),
                const SizedBox(width: 8),
                Expanded(child: Text(s.cat(entries[i].key)?.name ?? '-', style: const TextStyle(fontWeight: FontWeight.w700))),
                Text('${(entries[i].value * 100 / exp).toStringAsFixed(0)}%  ', style: const TextStyle(color: C.grey)),
                Text(rp(entries[i].value), style: const TextStyle(fontWeight: FontWeight.w700)),
              ]),
            ),
          ),
      ],
    ]);
  }
}

class _MonthlyBars extends StatelessWidget {
  final List<DateTime> months;
  final AppState s;
  const _MonthlyBars({required this.months, required this.s});
  @override
  Widget build(BuildContext context) {
    final data = [
      for (final m in months)
        (s.sum('income', m, DateTime(m.year, m.month + 1, 1)), s.sum('expense', m, DateTime(m.year, m.month + 1, 1)))
    ];
    var maxV = 0;
    for (final d in data) {
      if (d.$1 > maxV) maxV = d.$1;
      if (d.$2 > maxV) maxV = d.$2;
    }
    const hidden = AxisTitles(sideTitles: SideTitles(showTitles: false));
    const names = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];
    return BarChart(BarChartData(
      alignment: BarChartAlignment.spaceAround,
      maxY: maxV == 0 ? 1 : maxV * 1.2,
      gridData: const FlGridData(show: false),
      borderData: FlBorderData(show: false),
      barTouchData: BarTouchData(enabled: false),
      titlesData: FlTitlesData(
        leftTitles: hidden, topTitles: hidden, rightTitles: hidden,
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            getTitlesWidget: (v, meta) {
              final i = v.toInt();
              if (i < 0 || i >= months.length) return const SizedBox();
              return Padding(padding: const EdgeInsets.only(top: 6), child: Text(names[months[i].month - 1], style: const TextStyle(fontSize: 11, color: C.grey)));
            },
          ),
        ),
      ),
      barGroups: [
        for (var i = 0; i < data.length; i++)
          BarChartGroupData(x: i, barsSpace: 3, barRods: [
            BarChartRodData(toY: data[i].$1.toDouble(), color: C.income, width: 9, borderRadius: BorderRadius.circular(4)),
            BarChartRodData(toY: data[i].$2.toDouble(), color: C.expense, width: 9, borderRadius: BorderRadius.circular(4)),
          ]),
      ],
    ));
  }
}

class _Box extends StatelessWidget {
  final String label, value;
  final Color color;
  const _Box(this.label, this.value, this.color);
  @override
  Widget build(BuildContext context) => FCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: const TextStyle(color: C.grey, fontSize: 12)),
          const SizedBox(height: 4),
          FittedBox(fit: BoxFit.scaleDown, child: Text(value, style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 17))),
        ]),
      );
}
