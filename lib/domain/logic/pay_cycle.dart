/// Periode (siklus) gajian. [start] inklusif, [end] eksklusif.
///
/// Contoh: tanggal gajian 25 -> 25 Nov sampai 24 Des (end = 25 Des).
class PayCycle {
  const PayCycle({required this.start, required this.end});

  final DateTime start;
  final DateTime end;

  /// Mencari siklus yang memuat [date], dengan tanggal gajian [paydayDay] (1-31).
  /// Jika bulan tidak punya tanggal tersebut (mis. 31 di Februari),
  /// dipakai hari terakhir bulan itu.
  factory PayCycle.of(DateTime date, int paydayDay) {
    assert(paydayDay >= 1 && paydayDay <= 31);
    final day = DateTime(date.year, date.month, date.day);
    final thisMonthStart = _payday(day.year, day.month, paydayDay);
    final start = day.isBefore(thisMonthStart)
        ? _payday(day.year, day.month - 1, paydayDay)
        : thisMonthStart;
    final end = _payday(start.year, start.month + 1, paydayDay);
    return PayCycle(start: start, end: end);
  }

  /// Siklus sebelumnya (satu periode gajian ke belakang).
  PayCycle previous(int paydayDay) => PayCycle.of(
        DateTime(start.year, start.month, start.day - 1),
        paydayDay,
      );

  /// Siklus berikutnya (satu periode gajian ke depan).
  PayCycle next(int paydayDay) => PayCycle.of(end, paydayDay);

  bool contains(DateTime date) => !date.isBefore(start) && date.isBefore(end);

  static DateTime _payday(int year, int month, int day) {
    final first = DateTime(year, month); // menormalkan bulan 0 / 13
    final daysInMonth = DateTime(first.year, first.month + 1, 0).day;
    return DateTime(first.year, first.month, day > daysInMonth ? daysInMonth : day);
  }
}