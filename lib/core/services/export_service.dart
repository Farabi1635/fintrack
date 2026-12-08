import 'dart:convert';
import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../../database/models/models.dart';
import '../state/app_state.dart';
import '../utils/format.dart';
import '../widgets/logo.dart';

class ExportService {
  static String _csvField(String v) =>
      (v.contains(',') || v.contains('"') || v.contains('\n')) ? '"${v.replaceAll('"', '""')}"' : v;

  /// CSV (UTF-8 dengan BOM agar terbaca benar di Excel).
  static Uint8List csv(AppState s, List<TransactionItem> list) {
    final b = StringBuffer('\uFEFFTanggal,Jenis,Kategori,Nominal,Catatan\n');
    for (final t in list) {
      b.writeln([
        dbDate(t.date),
        t.type == 'income' ? 'Pemasukan' : 'Pengeluaran',
        _csvField(s.cat(t.categoryId)?.name ?? '-'),
        t.amount,
        _csvField(t.note),
      ].join(','));
    }
    return Uint8List.fromList(utf8.encode(b.toString()));
  }

  /// Transaksi pada rentang [start, end) diurutkan dari tanggal terlama.
  static List<TransactionItem> inRange(AppState s, DateTime start, DateTime end) {
    final l = s.txs.where((t) => !t.date.isBefore(start) && t.date.isBefore(end)).toList();
    l.sort((a, b) {
      final c = a.date.compareTo(b.date);
      return c != 0 ? c : (a.id ?? 0).compareTo(b.id ?? 0);
    });
    return l;
  }

  static Future<Uint8List> pdf(AppState s, DateTime start, DateTime end, String label) async {
    final list = inRange(s, start, end);
    final inc = s.sum('income', start, end);
    final exp = s.sum('expense', start, end);
    final net = inc - exp;
    final closing = s.balanceUntil(end);

    final green = PdfColor.fromHex('#16A34A');
    final red = PdfColor.fromHex('#DC2626');
    final head = PdfColor.fromHex('#374151');
    final bold = pw.TextStyle(fontWeight: pw.FontWeight.bold);
    final headStyle = pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.white, fontSize: 10);
    final grid = pw.TableBorder(
      horizontalInside: pw.BorderSide(color: PdfColors.grey300, width: 0.5),
      bottom: pw.BorderSide(color: PdfColors.grey300, width: 0.5),
    );

    pw.Widget cell(String t, {pw.TextStyle? st, bool right = false}) => pw.Container(
          alignment: right ? pw.Alignment.centerRight : pw.Alignment.centerLeft,
          padding: const pw.EdgeInsets.symmetric(horizontal: 5, vertical: 4),
          child: pw.Text(t, style: st),
        );

    pw.TableRow headRow(List<String> h, int rightFrom) => pw.TableRow(
          repeat: true,
          decoration: pw.BoxDecoration(color: head),
          children: [for (var i = 0; i < h.length; i++) cell(h[i], st: headStyle, right: i >= rightFrom)],
        );

    pw.TextStyle colored(PdfColor c) => pw.TextStyle(color: c, fontWeight: pw.FontWeight.bold);

    Map<int, int> byCat(String type) {
      final m = <int, int>{};
      for (final t in list) {
        if (t.type == type) m[t.categoryId] = (m[t.categoryId] ?? 0) + t.amount;
      }
      return m;
    }

    pw.Widget catTable(String title, Map<int, int> m, int total, PdfColor col) {
      final e = m.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
      return pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
        pw.Text(title, style: colored(col)),
        pw.SizedBox(height: 6),
        if (e.isEmpty)
          pw.Text('Tidak ada data.')
        else
          pw.Table(
            border: grid,
            columnWidths: {0: const pw.FlexColumnWidth(3), 1: const pw.FlexColumnWidth(2), 2: const pw.FixedColumnWidth(50)},
            children: [
              headRow(['Kategori', 'Nominal', '%'], 1),
              for (final x in e)
                pw.TableRow(children: [
                  cell(s.cat(x.key)?.name ?? '-'),
                  cell(rp(x.value), st: colored(col), right: true),
                  cell('${(x.value * 100 / total).toStringAsFixed(1)}%', right: true),
                ]),
            ],
          ),
        pw.SizedBox(height: 16),
      ]);
    }

    pw.TableRow sumRow(String l, String v, {PdfColor? col}) => pw.TableRow(children: [
          cell(l),
          cell(v, st: col == null ? bold : colored(col), right: true),
        ]);

    final logo = pw.MemoryImage(await fintrackLogoPng());
    final doc = pw.Document();
    doc.addPage(pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(32),
      build: (ctx) => [
        pw.Row(crossAxisAlignment: pw.CrossAxisAlignment.center, children: [
          pw.Image(logo, width: 46, height: 46),
          pw.SizedBox(width: 12),
          pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
            pw.Text('FINTRACK', style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold)),
            pw.Text('Manage Money, Live Better.', style: const pw.TextStyle(fontSize: 9)),
          ]),
        ]),
        pw.SizedBox(height: 8),
        pw.Text('Laporan Keuangan'),
        pw.Text('Periode: $label', style: bold),
        pw.Text('Pengguna: ${s.userName}  |  Dicetak: ${dateShort(DateTime.now())}', style: const pw.TextStyle(fontSize: 10)),
        pw.SizedBox(height: 16),
        pw.Table(
          border: grid,
          columnWidths: {0: const pw.FlexColumnWidth(3), 1: const pw.FlexColumnWidth(2)},
          children: [
            sumRow('Saldo awal periode', rp(s.balanceUntil(start))),
            sumRow('Total pemasukan', rp(inc), col: green),
            sumRow('Total pengeluaran', rp(exp), col: red),
            sumRow('Selisih', '${net >= 0 ? '+' : '-'}${rp(net.abs())}', col: net >= 0 ? green : red),
            sumRow('Saldo akhir periode', rp(closing), col: closing < 0 ? red : null),
            sumRow('Jumlah transaksi', '${list.length}'),
          ],
        ),
        pw.SizedBox(height: 18),
        catTable('Pemasukan per kategori', byCat('income'), inc, green),
        catTable('Pengeluaran per kategori', byCat('expense'), exp, red),
        pw.Text('Daftar transaksi', style: bold),
        pw.SizedBox(height: 6),
        if (list.isEmpty)
          pw.Text('Tidak ada transaksi.')
        else
          pw.Table(
            border: grid,
            columnWidths: {
              0: const pw.FixedColumnWidth(62),
              1: const pw.FixedColumnWidth(42),
              2: const pw.FlexColumnWidth(2),
              3: const pw.FlexColumnWidth(3),
              4: const pw.FixedColumnWidth(84),
            },
            children: [
              headRow(['Tanggal', 'Jenis', 'Kategori', 'Catatan', 'Nominal'], 4),
              for (final t in list)
                pw.TableRow(children: [
                  cell(dateShort(t.date), st: const pw.TextStyle(fontSize: 9)),
                  cell(t.type == 'income' ? 'Masuk' : 'Keluar',
                      st: pw.TextStyle(fontSize: 9, color: t.type == 'income' ? green : red)),
                  cell(s.cat(t.categoryId)?.name ?? '-', st: const pw.TextStyle(fontSize: 9)),
                  cell(t.note, st: const pw.TextStyle(fontSize: 9)),
                  cell('${t.type == 'income' ? '+' : '-'}${rp(t.amount)}',
                      st: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold, color: t.type == 'income' ? green : red),
                      right: true),
                ]),
            ],
          ),
      ],
    ));
    return doc.save();
  }
}
