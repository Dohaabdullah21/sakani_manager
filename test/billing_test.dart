import 'package:flutter_test/flutter_test.dart';
import 'package:sakani_manager/core/utils/billing.dart';

void main() {
  Bill bill(double paid, String date) =>
      Bill.calculate('2026-11-01', '2027-01-30', 10000, paid, parseDay(date));
  test('First, second and third deadlines are 30 days apart', () {
    expect(isoDay(bill(0, '2026-11-20').due!), '2026-12-01');
    expect(isoDay(bill(10000, '2026-11-20').due!), '2026-12-31');
    expect(isoDay(bill(20000, '2026-11-20').due!), '2027-01-30');
  });
  test('Partial, due, late and settled states', () {
    expect(bill(2500, '2026-11-20').balance, 7500);
    expect(bill(2500, '2026-12-02').status, 'partial');
    expect(bill(0, '2026-12-01').status, 'due');
    expect(bill(0, '2026-12-02').days, -1);
    expect(bill(0, '2026-12-02').status, 'overdue');
    expect(bill(30000, '2027-02-02').status, 'settled');
  });
  test(
    'Impossible dates are rejected',
    () => expect(() => parseDay('2026-02-31'), throwsFormatException),
  );
}
