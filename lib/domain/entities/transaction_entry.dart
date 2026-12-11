enum TransactionType { income, expense }

class TransactionEntry {
  const TransactionEntry({
    this.id,
    required this.title,
    required this.amount,
    required this.type,
    required this.category,
    required this.date,
  });

  final int? id;
  final String title;

  /// Nominal dalam rupiah (bilangan bulat, tanpa desimal).
  final int amount;
  final TransactionType type;
  final String category;
  final DateTime date;

  bool get isIncome => type == TransactionType.income;
}
