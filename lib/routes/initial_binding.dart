import 'package:get/get.dart';
import '../core/database/rental_store.dart';
import '../core/services/rental_catalog.dart';
import '../core/services/api_client.dart';
import 'package:sakani_manager/features/properties/data/repositories/property_repository_impl.dart';
import 'package:sakani_manager/features/properties/data/datasources/property_source.dart';
import 'package:sakani_manager/features/properties/domain/repositories/property_repository.dart';
import 'package:sakani_manager/features/tenants/data/repositories/tenant_repository_impl.dart';
import 'package:sakani_manager/features/tenants/data/datasources/tenant_source.dart';
import 'package:sakani_manager/features/tenants/domain/repositories/tenant_repository.dart';
import 'package:sakani_manager/features/contracts/data/repositories/lease_repository_impl.dart';
import 'package:sakani_manager/features/contracts/data/datasources/lease_source.dart';
import 'package:sakani_manager/features/contracts/domain/repositories/lease_repository.dart';
import 'package:sakani_manager/features/payments/data/repositories/payment_repository_impl.dart';
import 'package:sakani_manager/features/payments/data/datasources/payment_source.dart';
import 'package:sakani_manager/features/payments/domain/repositories/payment_repository.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    final store = Get.find<RentalStore>();
    Get.lazyPut<PropertyRepository>(
      () => PropertyRepositoryImpl(PropertySource(store)),
      fenix: true,
    );
    Get.lazyPut<TenantRepository>(
      () => TenantRepositoryImpl(TenantSource(store)),
      fenix: true,
    );
    Get.lazyPut<LeaseRepository>(
      () => LeaseRepositoryImpl(LeaseSource(store)),
      fenix: true,
    );
    Get.lazyPut<PaymentRepository>(
      () => PaymentRepositoryImpl(PaymentSource(store)),
      fenix: true,
    );

    Get.lazyPut(
      () => RentalCatalog(Get.find(), Get.find(), Get.find(), Get.find()),
      fenix: true,
    );
    Get.lazyPut(ApiClient.new, fenix: true);
  }
}
