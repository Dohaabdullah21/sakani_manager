class Property {
  const Property({
    required this.id,
    required this.floorNumber,
    required this.apartmentNumber,
    required this.apartmentCode,
    required this.furnishingType,
    required this.status,
    required this.rentAmount,
    required this.description,
    required this.areaName,
    required this.ownerName,
    required this.ownerPhone,
    required this.createdAt,
    required this.updatedAt,
  });
  final int id;
  final int floorNumber;
  final int apartmentNumber;
  final String apartmentCode;
  final String furnishingType;
  final String status;
  final double rentAmount;
  final String? description;
  final String areaName;
  final String ownerName;
  final String ownerPhone;
  final String createdAt;
  final String updatedAt;
}
