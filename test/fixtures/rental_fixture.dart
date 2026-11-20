import 'package:sakani_manager/core/database/rental_store.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

final apartment = {
  'floor_number': 1,
  'apartment_number': 1,
  'status': 'available',
  'furnishing_type': 'furnished',
  'rent_amount': 15000,
  'area_name': 'Sanaa',
  'owner_name': 'Test Owner',
  'owner_phone': '777000001',
};
final tenant = {'full_name': 'Test Tenant', 'phone': '777000002'};
final lease = {
  'property_id': 1,
  'tenant_id': 1,
  'start_date': '2026-11-01',
  'end_date': '2027-11-01',
  'deposit_amount': 5000,
  'rent_amount': 15000,
};
final payment = {
  'contract_id': 1,
  'payment_type': 'rent',
  'payment_date': '2026-11-20',
  'amount': 3000,
  'payment_method': 'bank',
  'reference_number': 'TX-100',
};
Future<RentalStore> fixture() async {
  sqfliteFfiInit();
  final db = await RentalStore.open(
    factory: databaseFactoryFfiNoIsolate,
    path: inMemoryDatabasePath,
  );
  return RentalStore(db.db, clock: () => DateTime.utc(2026, 11, 20));
}

Future<void> building(RentalStore db) async {
  await db.save('properties', apartment);
  await db.save('tenants', tenant);
}
