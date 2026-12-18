import '../entities/debt.dart';

class DebtTotals {
  const DebtTotals({required this.iOwe, required this.owedToMe});

  /// Total sisa utang saya ke orang lain.
  final int iOwe;

  /// Total sisa piutang (orang lain berutang ke saya).
  final int owedToMe;

  int get net => owedToMe - iOwe;
}

class DebtCalculator {
  const DebtCalculator._();

  static DebtTotals totals(Iterable<Debt> debts) {
    var iOwe = 0;
    var owedToMe = 0;
    for (final d in debts) {
      if (d.direction == DebtDirection.borrowed) {
        iOwe += d.remaining;
      } else {
        owedToMe += d.remaining;
      }
    }
    return DebtTotals(iOwe: iOwe, owedToMe: owedToMe);
  }

  /// Belum lunas di atas (jatuh tempo terdekat dulu, tanpa jatuh tempo di
  /// bawahnya, lalu yang terbaru), kemudian yang sudah lunas.
  static List<Debt> sorted(Iterable<Debt> debts) {
    final list = debts.toList();
    list.sort((a, b) {
      if (a.isSettled != b.isSettled) return a.isSettled ? 1 : -1;
      final ad = a.dueDate;
      final bd = b.dueDate;
      if (ad != null && bd != null) return ad.compareTo(bd);
      if (ad != null) return -1;
      if (bd != null) return 1;
      return b.date.compareTo(a.date);
    });
    return list;
  }
}