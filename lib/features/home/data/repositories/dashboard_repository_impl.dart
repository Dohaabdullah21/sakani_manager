import '../../../../core/database/rental_store.dart';
import '../../domain/repositories/dashboard_repository.dart';

class DashboardRepositoryImpl implements DashboardRepository {
  final RentalStore store;
  DashboardRepositoryImpl(this.store);
  @override
  Future<Map<String, Object?>> totals() => store.statistics();
}
