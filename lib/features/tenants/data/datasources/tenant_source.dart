import 'package:sakani_manager/core/database/rental_store.dart';

class TenantSource {
  final RentalStore store;
  TenantSource(this.store);
  Future<List<Map<String, Object?>>> all() => store.rows('tenants');
  Future<void> save(Map<String, Object?> values, {int? id}) =>
      store.save('tenants', values, id: id);
  Future<void> remove(int id) => store.remove('tenants', id);
}
