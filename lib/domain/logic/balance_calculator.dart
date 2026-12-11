import '../entities/transaction_entry.dart';

class FinanceSummary {
  const FinanceSummary({required this.income, required this.expense});

  final int income;
  final int expense;

  int get balance => income - expense;
}

class CategoryTotal {
  const CategoryTotal(this.category, this.amount);

  final String category;
  final int amount;
}

class BalanceCalculator {
  const BalanceCalculator._();

  static FinanceSummary summarize(Iterable<TransactionEntry> items) {
    var income = 0;
    var expense = 0;
    for (final t in items) {
      if (t.isIncome) {
        income += t.amount;
      } else {
        expense += t.amount;
      }
    }
    return FinanceSummary(income: income, expense: expense);
  }

  /// Total per kategori untuk [type], diurutkan dari yang terbesar.
  static List<CategoryTotal> byCategory(
    Iterable<TransactionEntry> items,
    TransactionType type,
  ) {
    final totals = <String, int>{};
    for (final t in items) {
      if (t.type != type) continue;
      totals.update(t.category, (v) => v + t.amount, ifAbsent: () => t.amount);
    }
    return totals.entries.map((e) => CategoryTotal(e.key, e.value)).toList()
      ..sort((a, b) => b.amount.compareTo(a.amount));
  }
}