import '../../domain/entities/payment.dart';
import '../../domain/repositories/payment_repository.dart';
import '../datasources/payment_source.dart';
import '../models/payment_model.dart';

class PaymentRepositoryImpl implements PaymentRepository {
  final PaymentSource source;
  PaymentRepositoryImpl(this.source);
  @override
  Future<List<Payment>> all() async =>
      (await source.all()).map(paymentFromRow).toList();
  @override
  Future<void> save(Map<String, Object?> values, {int? id}) =>
      source.save(values, id: id);
}
