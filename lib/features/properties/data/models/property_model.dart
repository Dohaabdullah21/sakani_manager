import '../../domain/entities/property.dart';

Property propertyFromRow(Map<String, Object?> row) => Property(
  id: row['id'] as int,
  floorNumber: row['floor_number'] as int,
  apartmentNumber: row['apartment_number'] as int,
  apartmentCode: row['apartment_code'] as String,
  furnishingType: row['furnishing_type'] as String,
  status: row['status'] as String,
  rentAmount: (row['rent_amount'] as num).toDouble(),
  description: row['description'] as String?,
  areaName: row['area_name'] as String,
  ownerName: row['owner_name'] as String,
  ownerPhone: row['owner_phone'] as String,
  createdAt: row['created_at'] as String,
  updatedAt: row['updated_at'] as String,
);
Map<String, Object?> propertyValues(Property v) => {
  'id': v.id,
  'floor_number': v.floorNumber,
  'apartment_number': v.apartmentNumber,
  'apartment_code': v.apartmentCode,
  'furnishing_type': v.furnishingType,
  'status': v.status,
  'rent_amount': v.rentAmount,
  'description': v.description,
  'area_name': v.areaName,
  'owner_name': v.ownerName,
  'owner_phone': v.ownerPhone,
  'created_at': v.createdAt,
  'updated_at': v.updatedAt,
};
