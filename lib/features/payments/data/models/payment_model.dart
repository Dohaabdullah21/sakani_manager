import '../../domain/entities/payment.dart';

Payment paymentFromRow(Map<String, Object?> row) => Payment(
  id: row['id'] as int,
  contractId: row['contract_id'] as int,
  paymentType: row['payment_type'] as String,
  paymentDate: row['payment_date'] as String,
  amount: (row['amount'] as num).toDouble(),
  paymentMethod: row['payment_method'] as String,
  referenceNumber: row['reference_number'] as String?,
  notes: row['notes'] as String?,
  createdAt: row['created_at'] as String,
);
Map<String, Object?> paymentValues(Payment v) => {
  'id': v.id,
  'contract_id': v.contractId,
  'payment_type': v.paymentType,
  'payment_date': v.paymentDate,
  'amount': v.amount,
  'payment_method': v.paymentMethod,
  'reference_number': v.referenceNumber,
  'notes': v.notes,
  'created_at': v.createdAt,
};
