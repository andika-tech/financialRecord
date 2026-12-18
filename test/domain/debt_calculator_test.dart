import 'package:catat_duit/domain/entities/debt.dart';
import 'package:catat_duit/domain/logic/debt_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

Debt _d(
  String id,
  DebtDirection direction,
  int amount, {
  DateTime? due,
  int paid = 0,
}) =>
    Debt(
      id: id,
      person: id,
      direction: direction,
      amount: amount,
      date: DateTime(2026, 12, 1),
      dueDate: due,
      payments: paid > 0
          ? [DebtPayment(amount: paid, date: DateTime(2026, 12, 2))]
          : const [],
    );

void main() {
  test('totals menjumlahkan sisa per arah', () {
    final t = DebtCalculator.totals([
      _d('a', DebtDirection.borrowed, 1000000, paid: 400000),
      _d('b', DebtDirection.borrowed, 500000),
      _d('c', DebtDirection.lent, 300000, paid: 100000),
    ]);
    expect(t.iOwe, 1100000);
    expect(t.owedToMe, 200000);
    expect(t.net, -900000);
  });

  test('sorted: jatuh tempo terdekat dulu, lunas paling bawah', () {
    final list = DebtCalculator.sorted([
      _d('lunas', DebtDirection.borrowed, 100, paid: 100, due: DateTime(2026, 12, 1)),
      _d('tanpa', DebtDirection.borrowed, 100),
      _d('akhir', DebtDirection.borrowed, 100, due: DateTime(2026, 12, 30)),
      _d('awal', DebtDirection.borrowed, 100, due: DateTime(2026, 12, 5)),
    ]);
    expect(list.map((d) => d.id), ['awal', 'akhir', 'tanpa', 'lunas']);
  });
}