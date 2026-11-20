import '../../domain/entities/tenant.dart';
import '../../domain/repositories/tenant_repository.dart';
import '../datasources/tenant_source.dart';
import '../models/tenant_model.dart';

class TenantRepositoryImpl implements TenantRepository {
  final TenantSource source;
  TenantRepositoryImpl(this.source);
  @override
  Future<List<Tenant>> all() async =>
      (await source.all()).map(tenantFromRow).toList();
  @override
  Future<void> save(Map<String, Object?> values, {int? id}) =>
      source.save(values, id: id);
  @override
  Future<void> remove(int id) => source.remove(id);
}
