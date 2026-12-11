import 'package:catat_duit/domain/entities/transaction_entry.dart';
import 'package:catat_duit/domain/logic/budget_status.dart';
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
  test('level aman, waspada, dan melebihi', () {
    expect(const BudgetStatus(category: 'Makan', limit: 100, spent: 79).level, BudgetLevel.safe);
    expect(const BudgetStatus(category: 'Makan', limit: 100, spent: 80).level, BudgetLevel.warning);
    expect(const BudgetStatus(category: 'Makan', limit: 100, spent: 100).level, BudgetLevel.warning);
    expect(const BudgetStatus(category: 'Makan', limit: 100, spent: 101).level, BudgetLevel.over);
  });

  test('terpakai hanya dihitung dari pengeluaran kategori itu', () {
    final result = BudgetCalculator.evaluate({'Makan': 1000000}, [
      _t(TransactionType.expense, 'Makan', 300000),
      _t(TransactionType.expense, 'Makan', 200000),
      _t(TransactionType.expense, 'Transport', 999999),
      _t(TransactionType.income, 'Makan', 777777),
    ]);
    expect(result.single.spent, 500000);
    expect(result.single.remaining, 500000);
  });

  test('kategori tanpa transaksi terpakai nol', () {
    final result = BudgetCalculator.evaluate({'Hiburan': 200000}, []);
    expect(result.single.spent, 0);
    expect(result.single.level, BudgetLevel.safe);
  });

  test('diurutkan dari rasio terbesar', () {
    final result = BudgetCalculator.evaluate({'Makan': 1000, 'Transport': 1000}, [
      _t(TransactionType.expense, 'Makan', 300),
      _t(TransactionType.expense, 'Transport', 900),
    ]);
    expect(result.map((e) => e.category), ['Transport', 'Makan']);
  });
}