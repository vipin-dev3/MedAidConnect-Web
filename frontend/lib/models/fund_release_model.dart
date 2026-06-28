class FundReleaseModel {
  final String id;
  final String emergencyId;
  final String patientName;
  final String hospitalName;
  final double amount;
  final String blockchainHash;
  final DateTime createdAt;

  FundReleaseModel({
    required this.id,
    required this.emergencyId,
    required this.patientName,
    required this.hospitalName,
    required this.amount,
    required this.blockchainHash,
    required this.createdAt,
  });

  factory FundReleaseModel.fromJson(Map<String, dynamic> json) {
    return FundReleaseModel(
      id: json['id'],
      emergencyId: json['emergency_id'] ?? "",
      patientName: json['patient_name'] ?? "Unknown Patient",
      hospitalName: json['hospital_name'] ?? "Verified Hospital",
      amount: double.tryParse(json['amount'].toString()) ?? 0,
      blockchainHash: json['blockchain_hash'] ?? "",
      createdAt: DateTime.tryParse(json['created_at'] ?? "") ?? DateTime.now(),
    );
  }
}
