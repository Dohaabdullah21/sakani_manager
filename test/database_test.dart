import 'package:flutter_test/flutter_test.dart';
import 'package:sakani_manager/core/database/rental_store.dart';
import 'package:sakani_manager/core/errors/rule_error.dart';
import 'fixtures/rental_fixture.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late RentalStore db;
  setUp(() async {
    db = await fixture();
  });
  tearDown(() => db.db.close());
  test('Apartment code, furnishing, update and duplicate protection', () async {
    await db.save('properties', apartment);
    expect((await db.rows('properties')).single['apartment_code'], '1_1');
    await expectLater(
      db.save('properties', apartment),
      throwsA(isA<RuleError>()),
    );
    await db.save('properties', {
      ...apartment,
      'apartment_number': 2,
      'furnishing_type': 'unfurnished',
      'status': 'maintenance',
    }, id: 1);
    final row = (await db.rows('properties')).single;
    expect(row['apartment_code'], '1_2');
    expect(row['status'], 'maintenance');
    expect(row['furnishing_type'], 'unfurnished');
  });
  test(
    'Lease occupancy, unique active lease and protected relations',
    () async {
      await building(db);
      await db.save('contracts', lease);
      final row = (await db.rows('contracts')).single;
      expect(row['tenant_id'], 1);
      expect(row['property_id'], 1);
      expect((await db.rows('properties')).single['status'], 'rented');
      for (final action in [
        () => db.save('contracts', lease),
        () => db.save('properties', apartment, id: 1),
        () => db.remove('tenants', 1),
        () => db.remove('properties', 1),
      ]) {
        await expectLater(action(), throwsA(isA<RuleError>()));
      }
      await db.finish(1, 'completed');
      expect((await db.rows('properties')).single['status'], 'available');
    },
  );
  test('Maintenance prevents leasing and survives closure', () async {
    await building(db);
    await db.save('properties', {...apartment, 'status': 'maintenance'}, id: 1);
    await expectLater(db.save('contracts', lease), throwsA(isA<RuleError>()));
    await db.save('properties', apartment, id: 1);
    await db.save('contracts', lease);
    await db.save('properties', {...apartment, 'status': 'maintenance'}, id: 1);
    await db.finish(1, 'cancelled');
    expect((await db.rows('properties')).single['status'], 'maintenance');
  });
  test(
    'Natural expiry follows end date independently of installments',
    () async {
      await building(db);
      await db.save('contracts', lease);
      final later = RentalStore(db.db, clock: () => DateTime.utc(2026, 12, 31));
      expect((await later.rows('contracts')).single['status'], 'active');
      final expired = RentalStore(
        db.db,
        clock: () => DateTime.utc(2027, 11, 2),
      );
      expect((await expired.rows('contracts')).single['status'], 'completed');
      expect((await expired.rows('properties')).single['status'], 'available');
    },
  );
  test(
    'Transfer and cash receipts, deposit total and rent-only revenue',
    () async {
      await building(db);
      await db.save('contracts', lease);
      await db.save('payments', payment);
      await db.save('payments', {
        ...payment,
        'payment_type': 'deposit',
        'payment_method': 'cash',
      });
      final rows = await db.rows('payments');
      expect(rows.first['reference_number'], isNull);
      expect(rows.last['contract_id'], 1);
      expect(rows.last['reference_number'], 'TX-100');
      expect((await db.statistics())['revenue'], 3000);
      expect((await db.rows('contracts')).single['deposit_paid'], 3000);
      for (final changes in [
        {'contract_id': 999},
        {'amount': 0},
        {'payment_date': '2027-01-01'},
      ]) {
        await expectLater(
          db.save('payments', {...payment, ...changes}),
          throwsA(isA<RuleError>()),
        );
      }
    },
  );
  test('Optional sample records inserted as a linked transaction', () async {
    await db.demo();
    expect((await db.statistics())['active'], 1);
    expect((await db.statistics())['revenue'], 50000);
  });
}
