import '../../domain/entities/lease.dart';

Lease leaseFromRow(Map<String, Object?> row) => Lease(
  closedOn: row['closed_on'] as String?,
  id: row['id'] as int,
  propertyId: row['property_id'] as int,
  tenantId: row['tenant_id'] as int,
  startDate: row['start_date'] as String,
  endDate: row['end_date'] as String,
  rentAmount: (row['rent_amount'] as num).toDouble(),
  depositAmount: (row['deposit_amount'] as num).toDouble(),
  depositPaid: (row['deposit_paid'] as num).toDouble(),
  billingCycleDays: row['billing_cycle_days'] as int,
  status: row['status'] as String,
  notes: row['notes'] as String?,
  createdAt: row['created_at'] as String,
  updatedAt: row['updated_at'] as String,
);
Map<String, Object?> leaseValues(Lease v) => {
  'closed_on': v.closedOn,
  'id': v.id,
  'property_id': v.propertyId,
  'tenant_id': v.tenantId,
  'start_date': v.startDate,
  'end_date': v.endDate,
  'rent_amount': v.rentAmount,
  'deposit_amount': v.depositAmount,
  'deposit_paid': v.depositPaid,
  'billing_cycle_days': v.billingCycleDays,
  'status': v.status,
  'notes': v.notes,
  'created_at': v.createdAt,
  'updated_at': v.updatedAt,
};
