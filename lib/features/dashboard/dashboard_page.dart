import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/state/app_state.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/format.dart';
import '../../core/widgets/fcard.dart';
import '../../core/widgets/logo.dart';
import '../../core/widgets/tx_tile.dart';
import '../transactions/transaction_form_page.dart';

class DashboardPage extends StatelessWidget {
  final VoidCallback onSeeAll;
  const DashboardPage({super.key, required this.onSeeAll});

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 11) return 'Selamat pagi';
    if (h < 15) return 'Selamat siang';
    if (h < 18) return 'Selamat sore';
    return 'Selamat malam';
  }

  void _add(BuildContext c, String type) =>
      Navigator.of(c).push(MaterialPageRoute(builder: (_) => TransactionFormPage(type: type)));

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final recent = s.txs.take(5).toList();
    final cur = currentCurrency.label;
    return ListView(padding: const EdgeInsets.fromLTRB(20, 12, 20, 24), children: [
      Row(children: [
        const FintrackMark(size: 44),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('${_greeting()},', style: const TextStyle(color: C.grey)),
            Text(s.userName, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
          ]),
        ),
      ]),
      const SizedBox(height: 16),
      // saldo (kartu netral)
      FCard(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            const Text('Total saldo', style: TextStyle(color: C.grey)),
            const Spacer(),
            InkWell(
              onTap: s.toggleHide,
              child: Icon(s.hideBalance ? Icons.visibility_off_rounded : Icons.visibility_rounded, color: C.grey, size: 22),
            ),
          ]),
          const SizedBox(height: 8),
          Text(
            s.hideBalance ? '$cur ••••••••' : rp(s.balance),
            style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800, color: s.balance < 0 ? C.expense : null),
          ),
        ]),
      ),
      const SizedBox(height: 16),
      // filter
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(children: [
          for (final p in Period.values)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(p.label),
                selected: s.period == p,
                onSelected: (_) => s.setPeriod(p),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
            ),
        ]),
      ),
      const SizedBox(height: 12),
      Row(children: [
        Expanded(child: _Stat(label: 'Pemasukan ${s.period.thisLabel}', value: s.periodIncome(), color: C.income, icon: Icons.south_west_rounded, hide: s.hideBalance)),
        const SizedBox(width: 12),
        Expanded(child: _Stat(label: 'Pengeluaran ${s.period.thisLabel}', value: s.periodExpense(), color: C.expense, icon: Icons.north_east_rounded, hide: s.hideBalance)),
      ]),
      const SizedBox(height: 16),
      FCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Row(children: [
            Text('Grafik keuangan', style: TextStyle(fontWeight: FontWeight.w700)),
            Spacer(),
            _Dot(C.income),
            Text(' Masuk  ', style: TextStyle(fontSize: 12, color: C.grey)),
            _Dot(C.expense),
            Text(' Keluar', style: TextStyle(fontSize: 12, color: C.grey)),
          ]),
          const SizedBox(height: 16),
          SizedBox(height: 170, child: _Chart(buckets: s.chart())),
        ]),
      ),
      const SizedBox(height: 16),
      Row(children: [
        Expanded(
          child: FilledButton.icon(
            onPressed: () => _add(context, 'income'),
            style: FilledButton.styleFrom(backgroundColor: C.income, foregroundColor: Colors.white),
            icon: const Icon(Icons.add_rounded),
            label: const Text('Pemasukan'),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: FilledButton.icon(
            onPressed: () => _add(context, 'expense'),
            style: FilledButton.styleFrom(backgroundColor: C.expense, foregroundColor: Colors.white),
            icon: const Icon(Icons.remove_rounded),
            label: const Text('Pengeluaran'),
          ),
        ),
      ]),
      const SizedBox(height: 22),
      Row(children: [
        const Text('Transaksi terbaru', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
        const Spacer(),
        TextButton(onPressed: onSeeAll, child: const Text('Lihat semua')),
      ]),
      if (recent.isEmpty)
        const FCard(
          child: Center(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 18),
              child: Text(
                'Belum ada transaksi. Mulai catat pemasukan atau pengeluaran pertama Anda.',
                textAlign: TextAlign.center,
                style: TextStyle(color: C.grey),
              ),
            ),
          ),
        )
      else
        for (final t in recent)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: TxTile(
              tx: t,
              cat: s.cat(t.categoryId),
              showDate: true,
              onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => TransactionFormPage(type: t.type, tx: t))),
            ),
          ),
    ]);
  }
}

class _Dot extends StatelessWidget {
  final Color c;
  const _Dot(this.c);
  @override
  Widget build(BuildContext context) => Container(width: 9, height: 9, decoration: BoxDecoration(color: c, shape: BoxShape.circle));
}

class _Stat extends StatelessWidget {
  final String label;
  final int value;
  final Color color;
  final IconData icon;
  final bool hide;
  const _Stat({required this.label, required this.value, required this.color, required this.icon, required this.hide});
  @override
  Widget build(BuildContext context) => FCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: color.withOpacity(0.15), borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(height: 10),
          Text(label, style: const TextStyle(color: C.grey, fontSize: 12)),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(hide ? '${currentCurrency.label} ••••' : rp(value), style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: color)),
          ),
        ]),
      );
}

class _Chart extends StatelessWidget {
  final List<ChartBucket> buckets;
  const _Chart({required this.buckets});
  @override
  Widget build(BuildContext context) {
    var maxV = 0;
    for (final b in buckets) {
      if (b.income > maxV) maxV = b.income;
      if (b.expense > maxV) maxV = b.expense;
    }
    final w = buckets.length > 8 ? 6.0 : 10.0;
    const hidden = AxisTitles(sideTitles: SideTitles(showTitles: false));
    return BarChart(BarChartData(
      alignment: BarChartAlignment.spaceAround,
      maxY: maxV == 0 ? 1 : maxV * 1.2,
      gridData: const FlGridData(show: false),
      borderData: FlBorderData(show: false),
      barTouchData: BarTouchData(enabled: false),
      titlesData: FlTitlesData(
        leftTitles: hidden,
        topTitles: hidden,
        rightTitles: hidden,
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            getTitlesWidget: (v, meta) {
              final i = v.toInt();
              if (i < 0 || i >= buckets.length) return const SizedBox();
              return Padding(padding: const EdgeInsets.only(top: 6), child: Text(buckets[i].label, style: const TextStyle(fontSize: 11, color: C.grey)));
            },
          ),
        ),
      ),
      barGroups: [
        for (var i = 0; i < buckets.length; i++)
          BarChartGroupData(x: i, barsSpace: 3, barRods: [
            BarChartRodData(toY: buckets[i].income.toDouble(), color: C.income, width: w, borderRadius: BorderRadius.circular(4)),
            BarChartRodData(toY: buckets[i].expense.toDouble(), color: C.expense, width: w, borderRadius: BorderRadius.circular(4)),
          ]),
      ],
    ));
  }
}
