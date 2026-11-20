import '../entities/payment.dart';

abstract class PaymentRepository {
  Future<List<Payment>> all();
  Future<void> save(Map<String, Object?> values, {int? id});
}
