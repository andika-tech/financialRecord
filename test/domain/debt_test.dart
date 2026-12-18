import 'dart:convert';

import 'package:catat_duit/domain/entities/debt.dart';
import 'package:flutter_test/flutter_test.dart';

Debt _debt({
  int amount = 1000000,
  DateTime? due,
  List<DebtPayment> payments = const [],
}) =>
    Debt(
      id: '1',
      person: 'Budi',
      direction: DebtDirection.borrowed,
      amount: amount,
      date: DateTime(2026, 12, 1),
      dueDate: due,
      payments: payments,
    );

void main() {
  test('sisa dan progres dihitung dari pembayaran', () {
    final d = _debt(payments: [
      DebtPayment(amount: 300000, date: DateTime(2026, 12, 2)),
      DebtPayment(amount: 200000, date: DateTime(2026, 12, 3)),
    ]);
    expect(d.paid, 500000);
    expect(d.remaining, 500000);
    expect(d.progress, 0.5);
    expect(d.isSettled, isFalse);
  });

  test('lunas jika sisa nol', () {
    final d = _debt(payments: [
      DebtPayment(amount: 1000000, date: DateTime(2026, 12, 2)),
    ]);
    expect(d.remaining, 0);
    expect(d.progress, 1.0);
    expect(d.isSettled, isTrue);
  });

  test('addPayment menambah riwayat tanpa mengubah objek lama', () {
    final d = _debt();
    final next = d.addPayment(400000, DateTime(2026, 12, 5));
    expect(next.payments.length, 1);
    expect(next.remaining, 600000);
    expect(d.payments, isEmpty);
  });

  test('addPayment dipotong sebesar sisa', () {
    final d = _debt(payments: [
      DebtPayment(amount: 900000, date: DateTime(2026, 12, 2)),
    ]);
    final next = d.addPayment(500000, DateTime(2026, 12, 5));
    expect(next.payments.last.amount, 100000);
    expect(next.isSettled, isTrue);
  });

  test('addPayment pada utang lunas tidak menambah apa pun', () {
    final d = _debt(payments: [
      DebtPayment(amount: 1000000, date: DateTime(2026, 12, 2)),
    ]);
    final next = d.addPayment(1000, DateTime(2026, 12, 5));
    expect(next.payments.length, 1);
  });

  test('terlambat hanya jika lewat jatuh tempo dan belum lunas', () {
    final d = _debt(due: DateTime(2026, 12, 10));
    expect(d.isOverdue(DateTime(2026, 12, 10)), isFalse);
    expect(d.isOverdue(DateTime(2026, 12, 11)), isTrue);
    expect(_debt().isOverdue(DateTime(2030, 1, 1)), isFalse);

    final settled = _debt(due: DateTime(2026, 12, 10), payments: [
      DebtPayment(amount: 1000000, date: DateTime(2026, 12, 9)),
    ]);
    expect(settled.isOverdue(DateTime(2026, 12, 20)), isFalse);
  });

  test('JSON bolak-balik menghasilkan data yang sama', () {
    final d = Debt(
      id: '42',
      person: 'Sari',
      direction: DebtDirection.lent,
      amount: 750000,
      date: DateTime(2026, 11, 20),
      note: 'Pinjam untuk servis motor',
      dueDate: DateTime(2026, 12, 20),
      payments: [DebtPayment(amount: 250000, date: DateTime(2026, 12, 1))],
    );
    final back = Debt.fromJson(
      jsonDecode(jsonEncode(d.toJson())) as Map<String, dynamic>,
    );
    expect(back.id, '42');
    expect(back.person, 'Sari');
    expect(back.direction, DebtDirection.lent);
    expect(back.amount, 750000);
    expect(back.note, 'Pinjam untuk servis motor');
    expect(back.dueDate, DateTime(2026, 12, 20));
    expect(back.payments.single.amount, 250000);
    expect(back.remaining, 500000);
  });
}