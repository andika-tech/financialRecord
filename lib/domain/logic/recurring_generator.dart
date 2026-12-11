import 'dart:math';

import '../entities/recurring_rule.dart';

class RecurringGenerator {
  const RecurringGenerator._();

  static int monthKey(DateTime d) => d.year * 12 + (d.month - 1);

  /// Tanggal-tanggal jatuh tempo yang belum dibuatkan transaksinya, dari yang
  /// terlama. Mengejar bulan yang terlewat jika aplikasi lama tidak dibuka.
  static List<DateTime> dueDates(RecurringRule rule, DateTime today, int paydayDay) {
    final t = DateTime(today.year, today.month, today.day);
    final s = DateTime(rule.startDate.year, rule.startDate.month, rule.startDate.day);
    final endKey = monthKey(t);
    final startKey = monthKey(s);
    final last = rule.lastGeneratedKey;
    final from = last == null ? startKey : max(startKey, last + 1);
    final day = rule.followsPayday ? paydayDay : rule.dayOfMonth;

    final result = <DateTime>[];
    for (var k = from; k <= endKey; k++) {
      final d = _dateIn(k, day);
      if (!d.isBefore(s) && !d.isAfter(t)) result.add(d);
    }
    return result;
  }

  static DateTime _dateIn(int key, int day) {
    final year = key ~/ 12;
    final month = key % 12 + 1;
    final daysInMonth = DateTime(year, month + 1, 0).day;
    return DateTime(year, month, day > daysInMonth ? daysInMonth : day);
  }
}