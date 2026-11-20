class Lease {
  const Lease({
    required this.closedOn,
    required this.id,
    required this.propertyId,
    required this.tenantId,
    required this.startDate,
    required this.endDate,
    required this.rentAmount,
    required this.depositAmount,
    required this.depositPaid,
    required this.billingCycleDays,
    required this.status,
    required this.notes,
    required this.createdAt,
    required this.updatedAt,
  });
  final String? closedOn;
  final int id;
  final int propertyId;
  final int tenantId;
  final String startDate;
  final String endDate;
  final double rentAmount;
  final double depositAmount;
  final double depositPaid;
  final int billingCycleDays;
  final String status;
  final String? notes;
  final String createdAt;
  final String updatedAt;
}
