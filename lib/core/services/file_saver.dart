import 'dart:convert';
import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';

/// Menyimpan file lewat dialog sistem (Android: SAF, iOS: Files). Mengembalikan true jika disimpan.
Future<bool> saveBytes(String fileName, Uint8List bytes, String ext) async {
  final path = await FilePicker.platform.saveFile(
    dialogTitle: 'Simpan file',
    fileName: fileName,
    bytes: bytes,
    type: FileType.custom,
    allowedExtensions: [ext],
  );
  return path != null;
}

/// Memilih file .json dan mengembalikan isinya (null jika dibatalkan).
Future<String?> pickJsonText() async {
  final r = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: ['json'], withData: true);
  if (r == null || r.files.isEmpty) return null;
  final bytes = r.files.first.bytes;
  if (bytes == null) throw const FormatException('File tidak dapat dibaca.');
  return utf8.decode(bytes);
}
