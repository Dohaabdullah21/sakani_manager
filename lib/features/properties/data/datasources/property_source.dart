import 'package:sakani_manager/core/database/rental_store.dart';

class PropertySource {
  final RentalStore store;
  PropertySource(this.store);
  Future<List<Map<String, Object?>>> all() => store.rows('properties');
  Future<void> save(Map<String, Object?> values, {int? id}) =>
      store.save('properties', values, id: id);
  Future<void> remove(int id) => store.remove('properties', id);
}
