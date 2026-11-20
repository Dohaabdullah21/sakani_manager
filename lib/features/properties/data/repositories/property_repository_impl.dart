import '../../domain/entities/property.dart';
import '../../domain/repositories/property_repository.dart';
import '../datasources/property_source.dart';
import '../models/property_model.dart';

class PropertyRepositoryImpl implements PropertyRepository {
  final PropertySource source;
  PropertyRepositoryImpl(this.source);
  @override
  Future<List<Property>> all() async =>
      (await source.all()).map(propertyFromRow).toList();
  @override
  Future<void> save(Map<String, Object?> values, {int? id}) =>
      source.save(values, id: id);
  @override
  Future<void> remove(int id) => source.remove(id);
}
