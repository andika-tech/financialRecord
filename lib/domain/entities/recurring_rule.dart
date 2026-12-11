import 'transaction_entry.dart';

/// Aturan transaksi berulang bulanan (gaji, cicilan, langganan).
class RecurringRule {
  const RecurringRule({
    required this.id,
    required this.title,
    required this.amount,
    required this.type,
    required this.category,
    required this.dayOfMonth,
    required this.followsPayday,
    required this.startDate,
    this.lastGeneratedKey,
  });

  final String id;
  final String title;
  final int amount;
  final TransactionType type;
  final String category;

  /// Tanggal setiap bulan (1-31). Diabaikan jika [followsPayday] true.
  final int dayOfMonth;
  final bool followsPayday;

  /// Transaksi hanya dibuat untuk tanggal pada atau setelah [startDate].
  final DateTime startDate;

  /// Kunci bulan (tahun*12 + bulan-1) terakhir yang sudah dibuatkan transaksinya.
  final int? lastGeneratedKey;

  RecurringRule copyWith({int? lastGeneratedKey}) => RecurringRule(
        id: id,
        title: title,
        amount: amount,
        type: type,
        category: category,
        dayOfMonth: dayOfMonth,
        followsPayday: followsPayday,
        startDate: startDate,
        lastGeneratedKey: lastGeneratedKey ?? this.lastGeneratedKey,
      );

  Map<String, Object?> toJson() => {
        'id': id,
        'title': title,
        'amount': amount,
        'type': type.name,
        'category': category,
        'dayOfMonth': dayOfMonth,
        'followsPayday': followsPayday,
        'startDate': startDate.millisecondsSinceEpoch,
        'lastGeneratedKey': lastGeneratedKey,
      };

  factory RecurringRule.fromJson(Map<String, dynamic> j) => RecurringRule(
        id: j['id'] as String,
        title: j['title'] as String,
        amount: j['amount'] as int,
        type: TransactionType.values.byName(j['type'] as String),
        category: j['category'] as String,
        dayOfMonth: j['dayOfMonth'] as int,
        followsPayday: j['followsPayday'] as bool,
        startDate: DateTime.fromMillisecondsSinceEpoch(j['startDate'] as int),
        lastGeneratedKey: j['lastGeneratedKey'] as int?,
      );
}