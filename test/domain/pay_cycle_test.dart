import 'package:catat_duit/domain/logic/pay_cycle.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('PayCycle (gajian tanggal 25)', () {
    test('tanggal setelah gajian berada di siklus bulan itu', () {
      final c = PayCycle.of(DateTime(2026, 11, 30), 25);
      expect(c.start, DateTime(2026, 11, 25));
      expect(c.end, DateTime(2026, 12, 25));
    });

    test('tanggal sebelum gajian berada di siklus bulan lalu', () {
      final c = PayCycle.of(DateTime(2026, 12, 10), 25);
      expect(c.start, DateTime(2026, 11, 25));
      expect(c.end, DateTime(2026, 12, 25));
    });

    test('tepat di hari gajian memulai siklus baru', () {
      final c = PayCycle.of(DateTime(2026, 12, 25), 25);
      expect(c.start, DateTime(2026, 12, 25));
      expect(c.end, DateTime(2027, 1, 25));
    });

    test('melewati pergantian tahun', () {
      final c = PayCycle.of(DateTime(2027, 1, 10), 25);
      expect(c.start, DateTime(2026, 12, 25));
      expect(c.end, DateTime(2027, 1, 25));
    });

    test('contains: start inklusif, end eksklusif', () {
      final c = PayCycle.of(DateTime(2026, 12, 10), 25);
      expect(c.contains(DateTime(2026, 11, 25)), isTrue);
      expect(c.contains(DateTime(2026, 12, 24)), isTrue);
      expect(c.contains(DateTime(2026, 12, 25)), isFalse);
      expect(c.contains(DateTime(2026, 11, 24)), isFalse);
    });
  });

  group('PayCycle edge case', () {
    test('gajian tanggal 1 sama dengan bulan kalender', () {
      final c = PayCycle.of(DateTime(2026, 3, 15), 1);
      expect(c.start, DateTime(2026, 3, 1));
      expect(c.end, DateTime(2026, 4, 1));
    });

    test('gajian tanggal 31 memakai hari terakhir di bulan pendek', () {
      final a = PayCycle.of(DateTime(2026, 2, 27), 31);
      expect(a.start, DateTime(2026, 1, 31));
      expect(a.end, DateTime(2026, 2, 28));

      final b = PayCycle.of(DateTime(2026, 2, 28), 31);
      expect(b.start, DateTime(2026, 2, 28));
      expect(b.end, DateTime(2026, 3, 31));
    });
  });
}
