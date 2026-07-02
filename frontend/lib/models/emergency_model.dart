class EmergencyModel {
  final String id;
  final String patientName;
  final String disease;
  final String description;
  final String amountNeeded;
  final String amountRaised;
  final String status;
  final String hospital;
  final String priority;
  final bool isAiVerified;
  final int verificationScore;

  EmergencyModel({
    required this.id,
    required this.patientName,
    required this.disease,
    required this.description,
    required this.amountNeeded,
    required this.amountRaised,
    required this.status,
    required this.hospital,
    required this.priority,
    this.isAiVerified = false,
    this.verificationScore = 0,
  });

  factory EmergencyModel.fromJson(Map<String, dynamic> json) {
    bool verified = json['ai_verified'] == true;
    int maxScore = json['verification_score'] ?? 0;

    if (json['documents'] != null && (json['documents'] as List).isNotEmpty) {
      for (var doc in json['documents']) {
        if (doc['ocr_result'] != null) {
          if (doc['ocr_result']['is_verified'] == true) verified = true;
          int score = doc['ocr_result']['verification_score'] ?? 0;
          if (score > maxScore) maxScore = score;
        }
      }
    }

    return EmergencyModel(
      id: json["id"]?.toString() ?? "",
      patientName: json["patient_name"]?.toString() ?? "",
      disease: json["disease"]?.toString() ?? "",
      description: json["description"]?.toString() ?? "",
      amountNeeded: json["amount_needed"]?.toString() ?? "0",
      amountRaised: json["amount_raised"]?.toString() ?? "0",
      status: json["status"]?.toString() ?? "",
      hospital: json["hospital_name"]?.toString() ?? json["hospital"]?.toString() ?? "",
      priority: json["priority"]?.toString() ?? "",
      isAiVerified: verified,
      verificationScore: maxScore,
    );
  }
}
