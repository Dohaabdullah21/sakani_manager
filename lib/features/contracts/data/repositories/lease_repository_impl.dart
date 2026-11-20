import '../../domain/entities/lease.dart';
import '../../domain/repositories/lease_repository.dart';
import '../datasources/lease_source.dart';
import '../models/lease_model.dart';

class LeaseRepositoryImpl implements LeaseRepository {
  final LeaseSource source;
  LeaseRepositoryImpl(this.source);
  @override
  Future<List<Lease>> all() async =>
      (await source.all()).map(leaseFromRow).toList();
  @override
  Future<void> save(Map<String, Object?> values, {int? id}) =>
      source.save(values, id: id);
  @override
  Future<void> finish(int id, String status) => source.finish(id, status);
}
