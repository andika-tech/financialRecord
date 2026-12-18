import 'dart:math';

/// borrowed = saya berutang ke orang lain, lent = orang lain berutang ke saya.
enum DebtDirection { borrowed, lent }

class DebtPayment {
  const DebtPayment({required this.amount, required this.date});

  final int amount;
  final DateTime date;

  Map<String, Object?> toJson() => {
        'amount': amount,
        'date': date.millisecondsSinceEpoch,
      };

  factory DebtPayment.fromJson(Map<String, dynamic> j) => DebtPayment(
        amount: j['amount'] as int,
        date: DateTime.fromMillisecondsSinceEpoch(j['date'] as int),
      );
}

class Debt {
  const Debt({
    required this.id,
    required this.person,
    required this.direction,
    required this.amount,
    required this.date,
    this.note = '',
    this.dueDate,
    this.payments = const [],
  });

  final String id;
  final String person;
  final DebtDirection direction;

  /// Nominal awal dalam rupiah.
  final int amount;
  final DateTime date;
  final String note;
  final DateTime? dueDate;
  final List<DebtPayment> payments;

  int get paid => payments.fold<int>(0, (sum, p) => sum + p.amount);
  int get remaining => max(0, amount - paid);
  bool get isSettled => remaining == 0;
  double get progress =>
      amount <= 0 ? 1.0 : (paid / amount).clamp(0.0, 1.0).toDouble();

  /// Terlambat jika belum lunas dan jatuh tempo sudah lewat (hari jatuh tempo
  /// sendiri belum dianggap terlambat).
  bool isOverdue(DateTime today) {
    final due = dueDate;
    if (isSettled || due == null) return false;
    final t = DateTime(today.year, today.month, today.day);
    return due.isBefore(t);
  }

  Debt copyWith({List<DebtPayment>? payments}) => Debt(
        id: id,
        person: person,
        direction: direction,
        amount: amount,
        date: date,
        note: note,
        dueDate: dueDate,
        payments: payments ?? this.payments,
      );

  /// Menambah pembayaran. Nominal dipotong sebesar sisa agar tidak melebihi
  /// utang. Jika sudah lunas, tidak ada yang berubah.
  Debt addPayment(int paymentAmount, DateTime paymentDate) {
    final applied = min(paymentAmount, remaining);
    if (applied <= 0) return this;
    return copyWith(
      payments: [...payments, DebtPayment(amount: applied, date: paymentDate)],
    );
  }

  Map<String, Object?> toJson() => {
        'id': id,
        'person': person,
        'direction': direction.name,
        'amount': amount,
        'date': date.millisecondsSinceEpoch,
        'note': note,
        'dueDate': dueDate?.millisecondsSinceEpoch,
        'payments': payments.map((p) => p.toJson()).toList(),
      };

  factory Debt.fromJson(Map<String, dynamic> j) => Debt(
        id: j['id'] as String,
        person: j['person'] as String,
        direction: DebtDirection.values.byName(j['direction'] as String),
        amount: j['amount'] as int,
        date: DateTime.fromMillisecondsSinceEpoch(j['date'] as int),
        note: (j['note'] as String?) ?? '',
        dueDate: j['dueDate'] == null
            ? null
            : DateTime.fromMillisecondsSinceEpoch(j['dueDate'] as int),
        payments: ((j['payments'] as List<dynamic>?) ?? [])
            .map((e) => DebtPayment.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}