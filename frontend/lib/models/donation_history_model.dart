class DonationHistoryModel {
  final String id;
  final String patientName;
  final String disease;
  final String hospital;
  final double amount;
  final String paymentStatus;
  final String? blockchainHash;
  final DateTime createdAt;

  DonationHistoryModel({
    required this.id,
    required this.patientName,
    required this.disease,
    required this.hospital,
    required this.amount,
    required this.paymentStatus,
    this.blockchainHash,
    required this.createdAt,
  });

  factory DonationHistoryModel.fromJson(
      Map<String, dynamic> json) {
    return DonationHistoryModel(
      id: json["id"]?.toString() ?? "",

      patientName:
      (json["patient"] ?? json["patient_name"])?.toString() ??
          "Unknown Patient",

      disease:
      json["disease"]?.toString() ??
          "Unknown",

      hospital:
      json["hospital"]?.toString() ??
          "Unknown Hospital",

      amount: double.tryParse(
        json["amount"]?.toString() ?? "0",
      ) ??
          0,

      paymentStatus:
      json["payment_status"]?.toString() ??
          "SUCCESS",

      blockchainHash:
      json["blockchain_transaction_hash"]?.toString(),

      createdAt: DateTime.tryParse(
        (json["date"] ?? json["created_at"])?.toString() ?? "",
      ) ??
          DateTime.now(),
    );
  }
}
