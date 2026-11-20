import '../entities/property.dart';

abstract class PropertyRepository {
  Future<List<Property>> all();
  Future<void> save(Map<String, Object?> values, {int? id});
  Future<void> remove(int id);
}
