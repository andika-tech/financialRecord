import 'package:catat_duit/domain/entities/transaction_entry.dart';
import 'package:catat_duit/domain/logic/balance_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

TransactionEntry _t(TransactionType type, String category, int amount) =>
    TransactionEntry(
      title: 't',
      amount: amount,
      type: type,
      category: category,
      date: DateTime(2026, 12, 1),
    );

void main() {
  test('menjumlahkan per kategori dan mengurutkan dari terbesar', () {
    final result = BalanceCalculator.byCategory([
      _t(TransactionType.expense, 'Makan', 50000),
      _t(TransactionType.expense, 'Transport', 80000),
      _t(TransactionType.expense, 'Makan', 70000),
      _t(TransactionType.income, 'Gaji', 5000000),
    ], TransactionType.expense);

    expect(result.map((e) => e.category), ['Makan', 'Transport']);
    expect(result.map((e) => e.amount), [120000, 80000]);
  });

  test('hanya menghitung tipe yang diminta', () {
    final result = BalanceCalculator.byCategory([
      _t(TransactionType.income, 'Gaji', 5000000),
    ], TransactionType.expense);
    expect(result, isEmpty);
  });
}