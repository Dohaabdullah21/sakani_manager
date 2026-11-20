import 'package:sakani_manager/core/database/rental_store.dart';

class LeaseSource {
  final RentalStore store;
  LeaseSource(this.store);
  Future<List<Map<String, Object?>>> all() => store.rows('contracts');
  Future<void> save(Map<String, Object?> values, {int? id}) =>
      store.save('contracts', values, id: id);
  Future<void> finish(int id, String status) => store.finish(id, status);
}
