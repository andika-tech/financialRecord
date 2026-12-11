import 'package:catat_duit/domain/logic/pay_cycle.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('previous mundur satu siklus', () {
    final c = PayCycle.of(DateTime(2026, 12, 10), 25); // 25 Nov - 25 Des
    final p = c.previous(25);
    expect(p.start, DateTime(2026, 10, 25));
    expect(p.end, DateTime(2026, 11, 25));
  });

  test('next maju satu siklus', () {
    final c = PayCycle.of(DateTime(2026, 12, 10), 25);
    final n = c.next(25);
    expect(n.start, DateTime(2026, 12, 25));
    expect(n.end, DateTime(2027, 1, 25));
  });

  test('previous melewati pergantian tahun', () {
    final c = PayCycle.of(DateTime(2027, 1, 10), 25); // 25 Des - 25 Jan
    final p = c.previous(25);
    expect(p.start, DateTime(2026, 11, 25));
    expect(p.end, DateTime(2026, 12, 25));
  });

  test('previous lalu next kembali ke siklus awal', () {
    final c = PayCycle.of(DateTime(2026, 3, 5), 31);
    final back = c.previous(31).next(31);
    expect(back.start, c.start);
    expect(back.end, c.end);
  });
}