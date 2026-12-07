import 'dart:convert';
import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../../database/models/models.dart';
import '../state/app_state.dart';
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

  static List<TransactionItem> inMonth(AppState s, DateTime month) {
    final end = DateTime(month.year, month.month + 1, 1);
    final l = s.txs.where((t) => !t.date.isBefore(month) && t.date.isBefore(end)).toList();
    l.sort((a, b) => a.date.compareTo(b.date));
    return l;
  }

  static Future<Uint8List> pdf(AppState s, DateTime month) async {
    final end = DateTime(month.year, month.month + 1, 1);
    final list = inMonth(s, month);
    final inc = s.sum('income', month, end);
    final exp = s.sum('expense', month, end);
    final byCat = <int, int>{};
    for (final t in list) {
      if (t.type == 'expense') byCat[t.categoryId] = (byCat[t.categoryId] ?? 0) + t.amount;
    }
    final cats = byCat.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    final green = PdfColor.fromHex('#527D68');
    final bold = pw.TextStyle(fontWeight: pw.FontWeight.bold);

    final doc = pw.Document();
    doc.addPage(pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(32),
      build: (ctx) => [
        pw.Text('FINTRACK', style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold, color: green)),
        pw.Text('Laporan Keuangan - ${monthYear(month)}'),
        pw.Text('Pengguna: ${s.userName}', style: const pw.TextStyle(fontSize: 10)),
        pw.SizedBox(height: 16),
        pw.TableHelper.fromTextArray(
          headerCount: 0,
          cellStyle: const pw.TextStyle(fontSize: 11),
          cellAlignments: {1: pw.Alignment.centerRight},
          data: [
            ['Saldo awal bulan', rp(s.balanceUntil(month))],
            ['Total pemasukan', rp(inc)],
            ['Total pengeluaran', rp(exp)],
            ['Saldo akhir', rp(s.balanceUntil(end))],
          ],
        ),
        pw.SizedBox(height: 18),
        pw.Text('Pengeluaran per kategori', style: bold),
        pw.SizedBox(height: 6),
        if (cats.isEmpty)
          pw.Text('Tidak ada pengeluaran.')
        else
          pw.TableHelper.fromTextArray(
            headers: ['Kategori', 'Nominal', '%'],
            headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.white),
            headerDecoration: pw.BoxDecoration(color: green),
            cellAlignments: {1: pw.Alignment.centerRight, 2: pw.Alignment.centerRight},
            data: [for (final e in cats) [s.cat(e.key)?.name ?? '-', rp(e.value), '${(e.value * 100 / exp).toStringAsFixed(1)}%']],
          ),
        pw.SizedBox(height: 18),
        pw.Text('Daftar transaksi', style: bold),
        pw.SizedBox(height: 6),
        if (list.isEmpty)
          pw.Text('Tidak ada transaksi.')
        else
          pw.TableHelper.fromTextArray(
            headers: ['Tanggal', 'Jenis', 'Kategori', 'Catatan', 'Nominal'],
            headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.white),
            headerDecoration: pw.BoxDecoration(color: green),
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
