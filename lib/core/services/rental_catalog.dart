import 'package:sakani_manager/features/properties/domain/repositories/property_repository.dart';
import 'package:sakani_manager/features/properties/data/models/property_model.dart';
import 'package:sakani_manager/features/tenants/domain/repositories/tenant_repository.dart';
import 'package:sakani_manager/features/tenants/data/models/tenant_model.dart';
import 'package:sakani_manager/features/contracts/domain/repositories/lease_repository.dart';
import 'package:sakani_manager/features/contracts/data/models/lease_model.dart';
import 'package:sakani_manager/features/payments/domain/repositories/payment_repository.dart';
import 'package:sakani_manager/features/payments/data/models/payment_model.dart';

typedef RecordData = Map<String, Object?>;
typedef Snapshot = Map<String, List<RecordData>>;

class RentalCatalog {
  final PropertyRepository properties;
  final TenantRepository tenants;
  final LeaseRepository contracts;
  final PaymentRepository payments;

  RentalCatalog(this.properties, this.tenants, this.contracts, this.payments);
  Future<Snapshot> load() async => {
    'properties': (await properties.all()).map(propertyValues).toList(),
    'tenants': (await tenants.all()).map(tenantValues).toList(),
    'contracts': (await contracts.all()).map(leaseValues).toList(),
    'payments': (await payments.all()).map(paymentValues).toList(),
  };
  Future<void> save(String kind, RecordData values, {int? id}) {
    switch (kind) {
      case 'properties':
        return properties.save(values, id: id);
      case 'tenants':
        return tenants.save(values, id: id);
      case 'contracts':
        return contracts.save(values, id: id);
      case 'payments':
        return payments.save(values, id: id);
      default:
        throw ArgumentError(kind);
    }
  }

  Future<void> remove(String kind, int id) =>
      kind == 'tenants' ? tenants.remove(id) : properties.remove(id);
}
