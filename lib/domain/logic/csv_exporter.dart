import '../entities/transaction_entry.dart';

class CsvExporter {
  const CsvExporter._();

  static const _header = ['Tanggal', 'Tipe', 'Kategori', 'Catatan', 'Jumlah'];

  /// Membuat isi CSV. Gunakan [delimiter] ';' agar terbuka rapi di Excel
  /// dengan pengaturan regional Indonesia.
  static String build(Iterable<TransactionEntry> items, {String delimiter = ','}) {
    final lines = <String>[_header.join(delimiter)];
    for (final t in items) {
      lines.add([
        _date(t.date),
        t.isIncome ? 'Pemasukan' : 'Pengeluaran',
        _text(t.category, delimiter),
        _text(t.title, delimiter),
        t.amount.toString(),
      ].join(delimiter));
    }
    return '${lines.join('\r\n')}\r\n';
  }

  static String _date(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  /// Meng-escape teks dan mencegah formula injection di spreadsheet
  /// (teks yang diawali = + - @ diberi tanda kutip tunggal di depan).
  static String _text(String value, String delimiter) {
    var s = value;
    if (s.isNotEmpty && '=+-@'.contains(s[0])) s = "'$s";
    final needsQuote = s.contains(delimiter) ||
        s.contains('"') ||
        s.contains('\n') ||
        s.contains('\r');
    return needsQuote ? '"${s.replaceAll('"', '""')}"' : s;
  }
}