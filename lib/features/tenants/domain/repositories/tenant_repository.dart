import '../entities/tenant.dart';

abstract class TenantRepository {
  Future<List<Tenant>> all();
  Future<void> save(Map<String, Object?> values, {int? id});
  Future<void> remove(int id);
}
