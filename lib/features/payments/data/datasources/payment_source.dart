import 'package:sakani_manager/core/database/rental_store.dart';

class PaymentSource {
  final RentalStore store;
  PaymentSource(this.store);
  Future<List<Map<String, Object?>>> all() => store.rows('payments');
  Future<void> save(Map<String, Object?> values, {int? id}) =>
      store.save('payments', values, id: id);
}
