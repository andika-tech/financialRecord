import 'package:catat_duit/domain/entities/transaction_entry.dart';
import 'package:catat_duit/domain/logic/balance_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

TransactionEntry _t(TransactionType type, int amount) => TransactionEntry(
      title: 't',
      amount: amount,
      type: type,
      category: 'Lainnya',
      date: DateTime(2026, 12, 1),
    );

void main() {
  test('daftar kosong menghasilkan nol', () {
    final s = BalanceCalculator.summarize([]);
    expect(s.income, 0);
    expect(s.expense, 0);
    expect(s.balance, 0);
  });

  test('menghitung pemasukan, pengeluaran, dan saldo', () {
    final s = BalanceCalculator.summarize([
      _t(TransactionType.income, 5000000),
      _t(TransactionType.expense, 1500000),
      _t(TransactionType.expense, 500000),
    ]);
    expect(s.income, 5000000);
    expect(s.expense, 2000000);
    expect(s.balance, 3000000);
  });

  test('saldo bisa negatif', () {
    final s = BalanceCalculator.summarize([_t(TransactionType.expense, 100)]);
    expect(s.balance, -100);
  });
}
