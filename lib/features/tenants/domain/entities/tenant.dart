class Tenant {
  const Tenant({
    required this.id,
    required this.fullName,
    required this.phone,
    required this.identityNumber,
    required this.address,
    required this.notes,
    required this.createdAt,
    required this.updatedAt,
  });
  final int id;
  final String fullName;
  final String phone;
  final String? identityNumber;
  final String? address;
  final String? notes;
  final String createdAt;
  final String updatedAt;
}
