import 'package:catat_duit/domain/entities/transaction_entry.dart';
import 'package:catat_duit/domain/logic/csv_exporter.dart';
import 'package:flutter_test/flutter_test.dart';

TransactionEntry _t(String title) => TransactionEntry(
      title: title,
      amount: 25000,
      type: TransactionType.expense,
      category: 'Makan',
      date: DateTime(2026, 12, 5),
    );

void main() {
  test('header dan satu baris', () {
    final lines = CsvExporter.build([_t('Nasi goreng')]).trim().split('\r\n');
    expect(lines[0], 'Tanggal,Tipe,Kategori,Catatan,Jumlah');
    expect(lines[1], '2026-12-05,Pengeluaran,Makan,Nasi goreng,25000');
  });

  test('meng-escape koma dan tanda kutip', () {
    final lines = CsvExporter.build([_t('Beli "A", B')]).trim().split('\r\n');
    expect(lines[1], '2026-12-05,Pengeluaran,Makan,"Beli ""A"", B",25000');
  });

  test('koma tidak perlu di-quote jika delimiter titik koma', () {
    final lines = CsvExporter.build([_t('a,b')], delimiter: ';').trim().split('\r\n');
    expect(lines[1], '2026-12-05;Pengeluaran;Makan;a,b;25000');
  });

  test('mencegah formula injection', () {
    final lines = CsvExporter.build([_t('=1+1')]).trim().split('\r\n');
    expect(lines[1], "2026-12-05,Pengeluaran,Makan,'=1+1,25000");
  });
}