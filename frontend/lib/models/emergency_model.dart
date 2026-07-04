class MedicalDocumentModel {
  final String id;
  final String documentType;
  final String file;

  MedicalDocumentModel({
    required this.id,
    required this.documentType,
    required this.file,
  });

  factory MedicalDocumentModel.fromJson(Map<String, dynamic> json) {
    return MedicalDocumentModel(
      id: json["id"]?.toString() ?? "",
      documentType: json["document_type"]?.toString() ?? "",
      file: json["file"]?.toString() ?? "",
    );
  }
}

class EmergencyModel {
  final String id;
  final String patientName;
  final String disease;
  final String description;
  final double amountNeeded;
  final double amountRaised;
  final double amountDirect;
  final double amountPool;
  final String status;
  final String hospital;
  final String hospitalName;
  final String priority;
  final bool isAiVerified;
  final int verificationScore;
  final String doctorName;
  final List<MedicalDocumentModel> documents;

  EmergencyModel({
    required this.id,
    required this.patientName,
    required this.disease,
    required this.description,
    required this.amountNeeded,
    required this.amountRaised,
    required this.amountDirect,
    required this.amountPool,
    required this.status,
    required this.hospital,
    required this.hospitalName,
    required this.priority,
    this.isAiVerified = false,
    this.verificationScore = 0,
    required this.doctorName,
    required this.documents,
  });

  factory EmergencyModel.fromJson(Map<String, dynamic> json) {
    bool verified = json['ai_verified'] == true;
    int maxScore = json['verification_score'] ?? 0;

    List<MedicalDocumentModel> docs = [];
    if (json['documents'] != null) {
      docs = (json['documents'] as List).map((d) => MedicalDocumentModel.fromJson(d)).toList();
      
      for (var doc in json['documents']) {
        if (doc['ocr_result'] != null) {
          if (doc['ocr_result']['is_verified'] == true) verified = true;
          int score = doc['ocr_result']['verification_score'] ?? 0;
          if (score > maxScore) maxScore = score;
        }
      }
    }

    final hospitalName = json["hospital_name"]?.toString() ?? json["hospital"]?.toString() ?? "";

    return EmergencyModel(
      id: json["id"]?.toString() ?? "",
      patientName: json["patient_name"]?.toString() ?? "",
      disease: json["disease"]?.toString() ?? "",
      description: json["description"]?.toString() ?? "",
      amountNeeded: double.tryParse(json["amount_needed"]?.toString() ?? "0") ?? 0,
      amountRaised: double.tryParse(json["amount_raised"]?.toString() ?? "0") ?? 0,
      amountDirect: double.tryParse(json["amount_direct"]?.toString() ?? "0") ?? 0,
      amountPool: double.tryParse(json["amount_pool"]?.toString() ?? "0") ?? 0,
      status: json["status"]?.toString() ?? "",
      hospital: json["hospital"]?.toString() ?? "",
      hospitalName: hospitalName,
      priority: json["priority"]?.toString() ?? "",
      isAiVerified: verified,
      verificationScore: maxScore,
      doctorName: json["doctor_name"]?.toString() ?? "",
      documents: docs,
    );
  }
}
