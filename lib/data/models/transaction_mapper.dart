import '../../domain/entities/transaction_entry.dart';

extension TransactionMapper on TransactionEntry {
  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'title': title,
        'amount': amount,
        'type': type.name,
        'category': category,
        'date': date.millisecondsSinceEpoch,
      };
}

TransactionEntry transactionFromMap(Map<String, Object?> map) => TransactionEntry(
      id: map['id'] as int,
      title: map['title'] as String,
      amount: map['amount'] as int,
      type: TransactionType.values.byName(map['type'] as String),
      category: map['category'] as String,
      date: DateTime.fromMillisecondsSinceEpoch(map['date'] as int),
    );
