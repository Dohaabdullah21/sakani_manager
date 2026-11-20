class Payment {
  const Payment({
    required this.id,
    required this.contractId,
    required this.paymentType,
    required this.paymentDate,
    required this.amount,
    required this.paymentMethod,
    required this.referenceNumber,
    required this.notes,
    required this.createdAt,
  });
  final int id;
  final int contractId;
  final String paymentType;
  final String paymentDate;
  final double amount;
  final String paymentMethod;
  final String? referenceNumber;
  final String? notes;
  final String createdAt;
}
