import '../entities/lease.dart';

abstract class LeaseRepository {
  Future<List<Lease>> all();
  Future<void> save(Map<String, Object?> values, {int? id});
  Future<void> finish(int id, String status);
}
