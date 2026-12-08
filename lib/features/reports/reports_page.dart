import 'dart:math' as math;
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
import '../../database/models/models.dart';

// Laporan memakai hijau = pemasukan, merah = pengeluaran agar mudah dibedakan.
Color _g(BuildContext c) =>
    Theme.of(c).brightness == Brightness.dark ? const Color(0xFF4ADE80) : const Color(0xFF16A34A);
Color _r(BuildContext c) =>
    Theme.of(c).brightness == Brightness.dark ? const Color(0xFFF87171) : const Color(0xFFDC2626);

const _greens = [
  Color(0xFF16A34A), Color(0xFF22C55E), Color(0xFF4ADE80), Color(0xFF15803D),
  Color(0xFF86EFAC), Color(0xFF166534), Color(0xFFBBF7D0), Color(0xFF14532D),
];
const _reds = [
  Color(0xFFDC2626), Color(0xFFEF4444), Color(0xFFF87171), Color(0xFFB91C1C),
  Color(0xFFFCA5A5), Color(0xFF991B1B), Color(0xFFFECACA), Color(0xFF7F1D1D),
];
const _mn = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];

enum _Mode { day, month, year, range }

class _BS {
  final List<ChartBucket> list;
  final double w;
  final String unit;
  _BS(this.list, this.w, this.unit);
}

/// Membagi periode [start, end) menjadi batang per hari / bulan / tahun.
_BS _buckets(AppState s, DateTime start, DateTime end) {
  ChartBucket mk(String l, DateTime a, DateTime b) =>
      ChartBucket(l, s.sum('income', a, b), s.sum('expense', a, b));
  final days = (end.difference(start).inHours / 24).round();
  if (days <= 31) {
    return _BS(List.generate(days, (i) {
      final a = DateTime(start.year, start.month, start.day + i);
      final b = DateTime(start.year, start.month, start.day + i + 1);
      return mk(i == 0 || a.day == 1 ? '${a.day}/${a.month}' : '${a.day}', a, b);
    }), 30, 'hari');
  }
  final last = DateTime(end.year, end.month, end.day - 1);
  final months = (last.year - start.year) * 12 + last.month - start.month + 1;
  if (months <= 36) {
    return _BS(List.generate(months, (i) {
      final ms = DateTime(start.year, start.month + i, 1);
      final me = DateTime(start.year, start.month + i + 1, 1);
      final a = ms.isBefore(start) ? start : ms;
      final b = me.isAfter(end) ? end : me;
      final l = (ms.month == 1 || i == 0) ? '${_mn[ms.month - 1]} ${ms.year % 100}' : _mn[ms.month - 1];
      return mk(l, a, b);
    }), 46, 'bulan');
  }
  return _BS(List.generate(last.year - start.year + 1, (i) {
    final y = start.year + i;
    final ys = DateTime(y, 1, 1), ye = DateTime(y + 1, 1, 1);
    return mk('$y', ys.isBefore(start) ? start : ys, ye.isAfter(end) ? end : ye);
  }), 52, 'tahun');
}

class ReportsPage extends StatefulWidget {
  const ReportsPage({super.key});
  @override
  State<ReportsPage> createState() => _ReportsPageState();
}

class _ReportsPageState extends State<ReportsPage> {
  _Mode _mode = _Mode.month;
  DateTime _a = _today();
  DateTimeRange? _range;

  static DateTime _today() {
    final n = DateTime.now();
    return DateTime(n.year, n.month, n.day);
  }

  (DateTime, DateTime) get _span {
    switch (_mode) {
      case _Mode.day:
        return (_a, DateTime(_a.year, _a.month, _a.day + 1));
      case _Mode.month:
        return (DateTime(_a.year, _a.month, 1), DateTime(_a.year, _a.month + 1, 1));
      case _Mode.year:
        return (DateTime(_a.year, 1, 1), DateTime(_a.year + 1, 1, 1));
      case _Mode.range:
        {
          final r = _range!;
          return (DateTime(r.start.year, r.start.month, r.start.day), DateTime(r.end.year, r.end.month, r.end.day + 1));
        }
    }
  }

  String get _label {
    switch (_mode) {
      case _Mode.day:
        return dateLong(_a);
      case _Mode.month:
        return monthYear(_a);
      case _Mode.year:
        return 'Tahun ${_a.year}';
      case _Mode.range:
        return '${dateShort(_range!.start)} - ${dateShort(_range!.end)}';
    }
  }

  String get _tag {
    final (a, b) = _span;
    final lastDay = DateTime(b.year, b.month, b.day - 1);
    switch (_mode) {
      case _Mode.day:
        return dbDate(_a);
      case _Mode.month:
        return '${_a.year}-${_a.month.toString().padLeft(2, '0')}';
      case _Mode.year:
        return '${_a.year}';
      case _Mode.range:
        return '${dbDate(a)}_${dbDate(lastDay)}';
    }
  }

  void _setMode(_Mode m) => setState(() {
        _mode = m;
        if (m == _Mode.range && _range == null) {
          final t = _today();
          _range = DateTimeRange(start: DateTime(t.year, t.month, t.day - 29), end: t);
        }
      });

  void _shift(int d) => setState(() {
        if (_mode == _Mode.day) _a = DateTime(_a.year, _a.month, _a.day + d);
        if (_mode == _Mode.month) _a = DateTime(_a.year, _a.month + d, 1);
        if (_mode == _Mode.year) _a = DateTime(_a.year + d, 1, 1);
      });

  Future<void> _pick() async {
    if (_mode == _Mode.day) {
      final d = await showDatePicker(context: context, initialDate: _a, firstDate: DateTime(2000), lastDate: DateTime(2100));
      if (d != null) setState(() => _a = DateTime(d.year, d.month, d.day));
    } else if (_mode == _Mode.month) {
      var y = _a.year;
      final r = await showModalBottomSheet<DateTime>(
        context: context,
        builder: (ctx) => StatefulBuilder(
          builder: (ctx, setS) => Padding(
            padding: const EdgeInsets.all(20),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Row(children: [
                IconButton(onPressed: () => setS(() => y--), icon: const Icon(Icons.chevron_left_rounded)),
                Expanded(child: Center(child: Text('$y', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)))),
                IconButton(onPressed: () => setS(() => y++), icon: const Icon(Icons.chevron_right_rounded)),
              ]),
              const SizedBox(height: 8),
              Wrap(spacing: 8, runSpacing: 8, children: [
                for (var m = 1; m <= 12; m++)
                  ChoiceChip(
                    label: Text(_mn[m - 1]),
                    selected: y == _a.year && m == _a.month,
                    onSelected: (_) => Navigator.pop(ctx, DateTime(y, m, 1)),
                  ),
              ]),
              const SizedBox(height: 8),
            ]),
          ),
        ),
      );
      if (r != null) setState(() => _a = r);
    } else if (_mode == _Mode.year) {
      final d = await showDialog<DateTime>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Pilih tahun'),
          content: SizedBox(
            width: 300,
            height: 300,
            child: YearPicker(
              firstDate: DateTime(2000),
              lastDate: DateTime(2100),
              selectedDate: _a,
              onChanged: (v) => Navigator.pop(ctx, v),
            ),
          ),
        ),
      );
      if (d != null) setState(() => _a = DateTime(d.year, 1, 1));
    } else {
      final r = await showDateRangePicker(
          context: context, firstDate: DateTime(2000), lastDate: DateTime(2100), initialDateRange: _range);
      if (r != null) setState(() => _range = r);
    }
  }

  Future<void> _export(bool pdf) async {
    final s = context.read<AppState>();
    final (a, b) = _span;
    try {
      final bytes = pdf
          ? await ExportService.pdf(s, a, b, _label)
          : ExportService.csv(s, ExportService.inRange(s, a, b));
      final ext = pdf ? 'pdf' : 'csv';
      final ok = await saveBytes('fintrack_laporan_$_tag.$ext', bytes, ext);
      if (mounted && ok) toast(context, 'Laporan ${pdf ? 'PDF' : 'CSV'} berhasil disimpan');
    } catch (e) {
      if (mounted) toast(context, 'Gagal mengekspor: $e');
    }
  }

  Widget _nav() {
    if (_mode == _Mode.range) {
      return FCard(
        onTap: _pick,
        child: Row(children: [
          const Icon(Icons.date_range_rounded, color: C.grey),
          const SizedBox(width: 12),
          Expanded(child: Text(_label, style: const TextStyle(fontWeight: FontWeight.w800))),
          const Icon(Icons.edit_calendar_rounded, color: C.grey),
        ]),
      );
    }
    return Row(children: [
      IconButton(onPressed: () => _shift(-1), icon: const Icon(Icons.chevron_left_rounded)),
      Expanded(
        child: InkWell(
          onTap: _pick,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Center(child: Text(_label, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17))),
          ),
        ),
      ),
      IconButton(onPressed: () => _shift(1), icon: const Icon(Icons.chevron_right_rounded)),
    ]);
  }

  Widget _presets() {
    final t = _today();
    Widget chip(String l, DateTime a) => ActionChip(
          label: Text(l),
          onPressed: () => setState(() => _range = DateTimeRange(start: a, end: t)),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        );
    return Wrap(spacing: 8, runSpacing: 4, children: [
      chip('30 hari terakhir', DateTime(t.year, t.month, t.day - 29)),
      chip('3 bulan terakhir', DateTime(t.year, t.month - 2, 1)),
      chip('Tahun ini', DateTime(t.year, 1, 1)),
    ]);
  }

  List<Widget> _catSection(BuildContext c, AppState s, String title, Map<int, int> m, int total, List<Color> pal) {
    final e = m.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    return [
      Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
      const SizedBox(height: 10),
      if (e.isEmpty)
        const FCard(child: Center(child: Padding(padding: EdgeInsets.all(14), child: Text('Tidak ada data pada periode ini', style: TextStyle(color: C.grey)))))
      else ...[
        FCard(
          child: SizedBox(
            height: 190,
            child: PieChart(PieChartData(
              sectionsSpace: 3,
              centerSpaceRadius: 48,
              sections: [
                for (var i = 0; i < e.length; i++)
                  PieChartSectionData(value: e[i].value.toDouble(), color: pal[i % pal.length], radius: 34, showTitle: false),
              ],
            )),
          ),
        ),
        const SizedBox(height: 10),
        for (var i = 0; i < e.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: FCard(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(children: [
                Container(width: 12, height: 12, decoration: BoxDecoration(color: pal[i % pal.length], shape: BoxShape.circle)),
                const SizedBox(width: 10),
                Icon(iconOf(s.cat(e[i].key)?.icon ?? ''), size: 20),
                const SizedBox(width: 8),
                Expanded(child: Text(s.cat(e[i].key)?.name ?? '-', style: const TextStyle(fontWeight: FontWeight.w700))),
                Text('${(e[i].value * 100 / total).toStringAsFixed(0)}%  ', style: const TextStyle(color: C.grey)),
                Text(rp(e[i].value), style: const TextStyle(fontWeight: FontWeight.w700)),
              ]),
            ),
          ),
      ],
      const SizedBox(height: 22),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final (start, end) = _span;
    final g = _g(context), r = _r(context);
    final inc = s.sum('income', start, end);
    final exp = s.sum('expense', start, end);
    final net = inc - exp;
    final list = s.txs.where((t) => !t.date.isBefore(start) && t.date.isBefore(end)).toList();

    Map<int, int> byCat(String type) {
      final m = <int, int>{};
      for (final t in list) {
        if (t.type == type) m[t.categoryId] = (m[t.categoryId] ?? 0) + t.amount;
      }
      return m;
    }

    final dayInc = <DateTime, int>{}, dayExp = <DateTime, int>{};
    for (final t in list) {
      final m = t.type == 'income' ? dayInc : dayExp;
      m[t.date] = (m[t.date] ?? 0) + t.amount;
    }
    final shown = list.take(200).toList();
    final rows = <Widget>[];
    DateTime? last;
    for (final t in shown) {
      if (last == null || last != t.date) {
        final di = dayInc[t.date] ?? 0, de = dayExp[t.date] ?? 0;
        rows.add(Padding(
          padding: const EdgeInsets.fromLTRB(4, 12, 4, 8),
          child: Row(children: [
            Expanded(child: Text(dateLong(t.date), style: const TextStyle(color: C.grey, fontWeight: FontWeight.w700, fontSize: 13))),
            if (di > 0) Text('+${rp(di)}  ', style: TextStyle(color: g, fontWeight: FontWeight.w700, fontSize: 12)),
            if (de > 0) Text('-${rp(de)}', style: TextStyle(color: r, fontWeight: FontWeight.w700, fontSize: 12)),
          ]),
        ));
        last = t.date;
      }
      final isInc = t.type == 'income';
      final col = isInc ? g : r;
      final cat = s.cat(t.categoryId);
      rows.add(Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: FCard(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(children: [
            Container(
              width: 40, height: 40,
              decoration: BoxDecoration(color: col.withOpacity(0.15), borderRadius: BorderRadius.circular(12)),
              child: Icon(iconOf(cat?.icon ?? ''), color: col, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(cat?.name ?? '-', style: const TextStyle(fontWeight: FontWeight.w700)),
                if (t.note.isNotEmpty) Text(t.note, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: C.grey, fontSize: 12.5)),
              ]),
            ),
            Text('${isInc ? '+' : '-'}${rp(t.amount)}', style: TextStyle(color: col, fontWeight: FontWeight.w800)),
          ]),
        ),
      ));
    }

    final bs = _buckets(s, start, end);

    return ListView(padding: const EdgeInsets.fromLTRB(20, 12, 20, 24), children: [
      const Text('Laporan', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
      const SizedBox(height: 12),
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(children: [
          for (final m in _Mode.values)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(const {_Mode.day: 'Tanggal', _Mode.month: 'Bulan', _Mode.year: 'Tahun', _Mode.range: 'Rentang'}[m]!),
                selected: _mode == m,
                onSelected: (_) => _setMode(m),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
            ),
        ]),
      ),
      const SizedBox(height: 8),
      _nav(),
      if (_mode == _Mode.range) ...[const SizedBox(height: 8), _presets()],
      const SizedBox(height: 12),
      Row(children: [
        Expanded(child: _Box('Pemasukan', rp(inc), g)),
        const SizedBox(width: 12),
        Expanded(child: _Box('Pengeluaran', rp(exp), r)),
      ]),
      const SizedBox(height: 12),
      Row(children: [
        Expanded(child: _Box('Selisih', '${net >= 0 ? '+' : '-'}${rp(net.abs())}', net >= 0 ? g : r)),
        const SizedBox(width: 12),
        Expanded(child: _Box('Jumlah transaksi', '${list.length}', Theme.of(context).colorScheme.onSurface)),
      ]),
      const SizedBox(height: 12),
      FCard(
        color: C.forest,
        child: Column(children: [
          Row(children: [
            const Text('Saldo awal periode', style: TextStyle(color: C.mint)),
            const Spacer(),
            Text(rp(s.balanceUntil(start)), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
          ]),
          const SizedBox(height: 8),
          Row(children: [
            const Text('Saldo akhir periode', style: TextStyle(color: C.mint)),
            const Spacer(),
            Text(rp(s.balanceUntil(end)), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 18)),
          ]),
        ]),
      ),
      const SizedBox(height: 16),
      Row(children: [
        Expanded(child: OutlinedButton.icon(onPressed: () => _export(true), icon: const Icon(Icons.picture_as_pdf_rounded), label: const Text('Ekspor PDF'),
            style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))))),
        const SizedBox(width: 12),
        Expanded(child: OutlinedButton.icon(onPressed: () => _export(false), icon: const Icon(Icons.table_chart_rounded), label: const Text('Ekspor CSV'),
            style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))))),
      ]),
      const SizedBox(height: 22),
      Text('Pemasukan vs pengeluaran per ${bs.unit}', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
      const SizedBox(height: 10),
      FCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            _Dot(g), const Text(' Pemasukan   ', style: TextStyle(fontSize: 12, color: C.grey)),
            _Dot(r), const Text(' Pengeluaran', style: TextStyle(fontSize: 12, color: C.grey)),
          ]),
          const SizedBox(height: 12),
          SizedBox(height: 190, child: _Bars(bs: bs, g: g, r: r)),
        ]),
      ),
      const SizedBox(height: 22),
      ..._catSection(context, s, 'Pemasukan per kategori', byCat('income'), inc, _greens),
      ..._catSection(context, s, 'Pengeluaran per kategori', byCat('expense'), exp, _reds),
      Text('Daftar transaksi (${list.length})', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
      if (list.isEmpty)
        const Padding(
          padding: EdgeInsets.only(top: 10),
          child: FCard(child: Center(child: Padding(padding: EdgeInsets.all(14), child: Text('Tidak ada transaksi pada periode ini', style: TextStyle(color: C.grey))))),
        )
      else
        ...rows,
      if (list.length > shown.length)
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text('Menampilkan ${shown.length} dari ${list.length} transaksi. Ekspor PDF/CSV untuk data lengkap.',
              style: const TextStyle(color: C.grey, fontSize: 12.5)),
        ),
    ]);
  }
}

class _Dot extends StatelessWidget {
  final Color c;
  const _Dot(this.c);
  @override
  Widget build(BuildContext context) => Container(width: 10, height: 10, decoration: BoxDecoration(color: c, shape: BoxShape.circle));
}

class _Bars extends StatelessWidget {
  final _BS bs;
  final Color g, r;
  const _Bars({required this.bs, required this.g, required this.r});

  @override
  Widget build(BuildContext context) {
    var maxV = 0;
    for (final b in bs.list) {
      maxV = math.max(maxV, math.max(b.income, b.expense));
    }
    const hidden = AxisTitles(sideTitles: SideTitles(showTitles: false));
    final rod = bs.w >= 46 ? 12.0 : 8.0;
    return LayoutBuilder(builder: (ctx, cons) {
      final w = math.max(cons.maxWidth, bs.list.length * bs.w);
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: SizedBox(
          width: w,
          height: 190,
          child: BarChart(BarChartData(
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
                    if (i < 0 || i >= bs.list.length) return const SizedBox();
                    return Padding(padding: const EdgeInsets.only(top: 6), child: Text(bs.list[i].label, style: const TextStyle(fontSize: 10, color: C.grey)));
                  },
                ),
              ),
            ),
            barGroups: [
              for (var i = 0; i < bs.list.length; i++)
                BarChartGroupData(x: i, barsSpace: 3, barRods: [
                  BarChartRodData(toY: bs.list[i].income.toDouble(), color: g, width: rod, borderRadius: BorderRadius.circular(3)),
                  BarChartRodData(toY: bs.list[i].expense.toDouble(), color: r, width: rod, borderRadius: BorderRadius.circular(3)),
                ]),
            ],
          )),
        ),
      );
    });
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
