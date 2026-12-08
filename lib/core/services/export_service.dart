import 'dart:convert';
import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../../database/models/models.dart';
import '../state/app_state.dart';
import '../widgets/logo.dart';
import '../utils/format.dart';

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
    final blue = PdfColor.fromHex('#1D4ED8');
    final bold = pw.TextStyle(fontWeight: pw.FontWeight.bold);
    final headStyle = pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.white);

    Map<int, int> byCat(String type) {
      final m = <int, int>{};
      for (final t in list) {
        if (t.type == type) m[t.categoryId] = (m[t.categoryId] ?? 0) + t.amount;
      }
      return m;
    }

    pw.Widget catTable(String title, Map<int, int> m, int total) {
      final e = m.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
      return pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
        pw.Text(title, style: bold),
        pw.SizedBox(height: 6),
        if (e.isEmpty)
          pw.Text('Tidak ada data.')
        else
          pw.TableHelper.fromTextArray(
            headers: ['Kategori', 'Nominal', '%'],
            headerStyle: headStyle,
            headerDecoration: pw.BoxDecoration(color: blue),
            cellAlignments: {1: pw.Alignment.centerRight, 2: pw.Alignment.centerRight},
            data: [
              for (final x in e) [s.cat(x.key)?.name ?? '-', rp(x.value), '${(x.value * 100 / total).toStringAsFixed(1)}%']
            ],
          ),
        pw.SizedBox(height: 16),
      ]);
    }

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
        pw.Text('FINTRACK', style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold, color: blue)),
        pw.Text('Manage Money, Live Better.', style: const pw.TextStyle(fontSize: 9)),
          ]),
        ]),
        pw.SizedBox(height: 8),
        pw.Text('Laporan Keuangan'),
        pw.Text('Periode: $label', style: bold),
        pw.Text('Pengguna: ${s.userName}  |  Dicetak: ${dateShort(DateTime.now())}', style: const pw.TextStyle(fontSize: 10)),
        pw.SizedBox(height: 16),
        pw.TableHelper.fromTextArray(
          headerCount: 0,
          cellStyle: const pw.TextStyle(fontSize: 11),
          cellAlignments: {1: pw.Alignment.centerRight},
          data: [
            ['Saldo awal periode', rp(s.balanceUntil(start))],
            ['Total pemasukan', rp(inc)],
            ['Total pengeluaran', rp(exp)],
            ['Selisih', '${net >= 0 ? '+' : '-'}${rp(net.abs())}'],
            ['Saldo akhir periode', rp(s.balanceUntil(end))],
            ['Jumlah transaksi', '${list.length}'],
          ],
        ),
        pw.SizedBox(height: 18),
        catTable('Pemasukan per kategori', byCat('income'), inc),
        catTable('Pengeluaran per kategori', byCat('expense'), exp),
        pw.Text('Daftar transaksi', style: bold),
        pw.SizedBox(height: 6),
        if (list.isEmpty)
          pw.Text('Tidak ada transaksi.')
        else
          pw.TableHelper.fromTextArray(
            headers: ['Tanggal', 'Jenis', 'Kategori', 'Catatan', 'Nominal'],
            headerStyle: headStyle,
            headerDecoration: pw.BoxDecoration(color: blue),
            cellStyle: const pw.TextStyle(fontSize: 9),
            cellAlignments: {4: pw.Alignment.centerRight},
            data: [
              for (final t in list)
                [dateShort(t.date), t.type == 'income' ? 'Masuk' : 'Keluar', s.cat(t.categoryId)?.name ?? '-', t.note, rp(t.amount)]
            ],
          ),
      ],
    ));
    return doc.save();
  }
}
