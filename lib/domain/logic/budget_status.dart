import '../entities/transaction_entry.dart';

enum BudgetLevel { safe, warning, over }

class BudgetStatus {
  const BudgetStatus({
    required this.category,
    required this.limit,
    required this.spent,
  });

  final String category;
  final int limit;
  final int spent;

  double get ratio => limit <= 0 ? 0 : spent / limit;
  int get remaining => limit - spent;

  /// Aman < 80%, waspada 80%-100%, melebihi > 100%.
  BudgetLevel get level {
    if (spent > limit) return BudgetLevel.over;
    if (ratio >= 0.8) return BudgetLevel.warning;
    return BudgetLevel.safe;
  }
}

class BudgetCalculator {
  const BudgetCalculator._();

  /// Menghitung status tiap anggaran berdasarkan transaksi di satu siklus.
  /// Hasil diurutkan dari yang paling mendekati/melebihi batas.
  static List<BudgetStatus> evaluate(
    Map<String, int> limits,
    Iterable<TransactionEntry> cycleTransactions,
  ) {
    final spent = <String, int>{};
    for (final t in cycleTransactions) {
      if (t.isIncome) continue;
      spent.update(t.category, (v) => v + t.amount, ifAbsent: () => t.amount);
    }
    final list = [
      for (final e in limits.entries)
        BudgetStatus(category: e.key, limit: e.value, spent: spent[e.key] ?? 0),
    ];
    list.sort((a, b) => b.ratio.compareTo(a.ratio));
    return list;
  }
}