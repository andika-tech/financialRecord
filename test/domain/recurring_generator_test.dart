import 'package:catat_duit/domain/entities/recurring_rule.dart';
import 'package:catat_duit/domain/entities/transaction_entry.dart';
import 'package:catat_duit/domain/logic/recurring_generator.dart';
import 'package:flutter_test/flutter_test.dart';

RecurringRule _rule({
  required DateTime start,
  int day = 25,
  bool payday = false,
  int? last,
}) =>
    RecurringRule(
      id: '1',
      title: 'Gaji',
      amount: 5000000,
      type: TransactionType.income,
      category: 'Gaji',
      dayOfMonth: day,
      followsPayday: payday,
      startDate: start,
      lastGeneratedKey: last,
    );

void main() {
  test('belum jatuh tempo menghasilkan daftar kosong', () {
    final r = _rule(start: DateTime(2026, 12, 12));
    expect(RecurringGenerator.dueDates(r, DateTime(2026, 12, 12), 25), isEmpty);
  });

  test('jatuh tempo tepat di hari ini', () {
    final r = _rule(start: DateTime(2026, 12, 12));
    expect(RecurringGenerator.dueDates(r, DateTime(2026, 12, 25), 25), [DateTime(2026, 12, 25)]);
  });

  test('tidak dibuat ulang jika bulan itu sudah tercatat', () {
    final key = RecurringGenerator.monthKey(DateTime(2026, 12, 25));
    final r = _rule(start: DateTime(2026, 12, 12), last: key);
    expect(RecurringGenerator.dueDates(r, DateTime(2026, 12, 26), 25), isEmpty);
  });

  test('mengejar bulan yang terlewat', () {
    final r = _rule(start: DateTime(2026, 10, 1), day: 5);
    expect(RecurringGenerator.dueDates(r, DateTime(2026, 12, 12), 25), [
      DateTime(2026, 10, 5),
      DateTime(2026, 11, 5),
      DateTime(2026, 12, 5),
    ]);
  });

  test('tanggal sebelum startDate tidak dibuat', () {
    final r = _rule(start: DateTime(2026, 12, 28));
    expect(RecurringGenerator.dueDates(r, DateTime(2026, 12, 31), 25), isEmpty);
    expect(RecurringGenerator.dueDates(r, DateTime(2027, 1, 25), 25), [DateTime(2027, 1, 25)]);
  });

  test('tanggal 31 memakai hari terakhir di bulan pendek', () {
    final r = _rule(start: DateTime(2026, 1, 1), day: 31);
    expect(RecurringGenerator.dueDates(r, DateTime(2026, 3, 1), 25), [
      DateTime(2026, 1, 31),
      DateTime(2026, 2, 28),
    ]);
  });

  test('mengikuti tanggal gajian', () {
    final r = _rule(start: DateTime(2026, 12, 1), payday: true);
    expect(RecurringGenerator.dueDates(r, DateTime(2026, 12, 30), 28), [DateTime(2026, 12, 28)]);
  });
}