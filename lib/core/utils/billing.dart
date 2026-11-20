import '../constants/rental_terms.dart';

DateTime day(DateTime d) => DateTime.utc(d.year, d.month, d.day);
String isoDay(DateTime d) => day(d).toIso8601String().substring(0, 10);
DateTime parseDay(String s) {
  final d = DateTime.tryParse(s);
  if (d == null || isoDay(d) != s) throw const FormatException('invalidDate');
  return day(d);
}

class Bill {
  final DateTime? due;
  final double balance;
  final String status;
  final int? days;
  const Bill(this.due, this.balance, this.status, this.days);
  // Rent receipts cover full cycles oldest first. Only completed 30-day terms are billable.
  factory Bill.calculate(
    String start,
    String end,
    double rent,
    double received,
    DateTime now,
  ) {
    final first = parseDay(start), last = parseDay(end), today = day(now);
    final charge = (rent * 100).round(), paid = (received * 100).round();
    final index = paid ~/ charge + 1;
    final due = first.add(Duration(days: billingCycleDays * index));
    if (due.isAfter(last)) return const Bill(null, 0, 'settled', null);
    final days = due.difference(today).inDays, credit = paid % charge;
    return Bill(
      due,
      (charge - credit) / 100,
      credit > 0
          ? 'partial'
          : days < 0
          ? 'overdue'
          : days == 0
          ? 'due'
          : 'upcoming',
      days,
    );
  }

  /// Include accrued installments, advance payments, and the next unpaid cycle.
  static Iterable<Bill> schedule(
    String start,
    String end,
    double rent,
    double received,
    DateTime now,
  ) sync* {
    final beginning = parseDay(start), limit = parseDay(end), today = day(now);
    final price = (rent * 100).round();
    var credit = (received * 100).round();
    for (
      var date = beginning.add(const Duration(days: billingCycleDays));
      !date.isAfter(limit);
      date = date.add(const Duration(days: billingCycleDays))
    ) {
      final days = date.difference(today).inDays;
      if (credit >= price) {
        yield Bill(date, 0, 'paid', days);
        credit -= price;
      } else {
        yield Bill(
          date,
          (price - credit) / 100,
          credit > 0
              ? 'partial'
              : days < 0
              ? 'overdue'
              : days == 0
              ? 'due'
              : 'upcoming',
          days,
        );
        credit = 0;
        if (days > 0) break;
      }
    }
  }
}
