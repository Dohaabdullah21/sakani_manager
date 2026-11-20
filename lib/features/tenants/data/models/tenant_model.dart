import '../../domain/entities/tenant.dart';

Tenant tenantFromRow(Map<String, Object?> row) => Tenant(
  id: row['id'] as int,
  fullName: row['full_name'] as String,
  phone: row['phone'] as String,
  identityNumber: row['identity_number'] as String?,
  address: row['address'] as String?,
  notes: row['notes'] as String?,
  createdAt: row['created_at'] as String,
  updatedAt: row['updated_at'] as String,
);
Map<String, Object?> tenantValues(Tenant v) => {
  'id': v.id,
  'full_name': v.fullName,
  'phone': v.phone,
  'identity_number': v.identityNumber,
  'address': v.address,
  'notes': v.notes,
  'created_at': v.createdAt,
  'updated_at': v.updatedAt,
};
