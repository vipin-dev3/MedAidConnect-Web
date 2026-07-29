import 'package:flutter/foundation.dart';

class MedicalDocumentModel {
  final String id;
  final String documentType;
  final String file;
  final String? ipfsCid;
  final String? extractedText;

  MedicalDocumentModel({
    required this.id,
    required this.documentType,
    required this.file,
    this.ipfsCid,
    this.extractedText,
  });

  factory MedicalDocumentModel.fromJson(Map<String, dynamic> json) {
    String? rawText;
    if (json['ocr_result'] != null && json['ocr_result'] is Map) {
      rawText = json['ocr_result']['extracted_text']?.toString();
    }

    return MedicalDocumentModel(
      id: json["id"]?.toString() ?? "",
      documentType: json["document_type"]?.toString() ?? "",
      file: json["file"]?.toString() ?? "",
      ipfsCid: json["ipfs_cid"]?.toString(),
      extractedText: rawText,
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
  final int fraudScore;
  final String doctorName;
  final DateTime createdAt;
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
    this.fraudScore = 0,
    required this.doctorName,
    required this.createdAt,
    required this.documents,
  });

  factory EmergencyModel.fromJson(Map<String, dynamic> json) {
    try {
      bool verified = json['ai_verified'] == true;
      int maxScore = 0;
      int maxFraud = 0;
      if (json['verification_score'] != null) {
        maxScore = int.tryParse(json['verification_score'].toString()) ?? 0;
      }
      if (json['fraud_score'] != null) {
        maxFraud = int.tryParse(json['fraud_score'].toString()) ?? 0;
      }

      List<MedicalDocumentModel> docs = [];
      if (json['documents'] != null && json['documents'] is List) {
        final List docsList = json['documents'] as List;
        for (var d in docsList) {
          if (d != null && d is Map) {
            final docMap = Map<String, dynamic>.from(d);
            docs.add(MedicalDocumentModel.fromJson(docMap));
            
            if (docMap['ocr_result'] != null && docMap['ocr_result'] is Map) {
              final ocr = Map<String, dynamic>.from(docMap['ocr_result']);
              if (ocr['is_verified'] == true) verified = true;
              
              var score = ocr['verification_score'];
              if (score != null) {
                int s = int.tryParse(score.toString()) ?? 0;
                if (s > maxScore) maxScore = s;
              }

              var fScore = ocr['fraud_score'];
              if (fScore != null) {
                int f = int.tryParse(fScore.toString()) ?? 0;
                if (f > maxFraud) maxFraud = f;
              }
            }
          }
        }
      }

      final hospitalName = json["hospital_name"]?.toString() ?? json["hospital"]?.toString() ?? "Unknown Hospital";

      return EmergencyModel(
        id: json["id"]?.toString() ?? "",
        patientName: json["patient_name"]?.toString() ?? "Unknown Patient",
        disease: json["disease"]?.toString() ?? "General",
        description: json["description"]?.toString() ?? "",
        amountNeeded: double.tryParse(json["amount_needed"]?.toString() ?? "0") ?? 0,
        amountRaised: double.tryParse(json["amount_raised"]?.toString() ?? "0") ?? 0,
        amountDirect: double.tryParse(json["amount_direct"]?.toString() ?? "0") ?? 0,
        amountPool: double.tryParse(json["amount_pool"]?.toString() ?? "0") ?? 0,
        status: json["status"]?.toString() ?? "PENDING",
        hospital: json["hospital"]?.toString() ?? "",
        hospitalName: hospitalName,
        priority: json["priority"]?.toString() ?? "MEDIUM",
        isAiVerified: verified,
        verificationScore: maxScore,
        fraudScore: maxFraud,
        doctorName: json["doctor_name"]?.toString() ?? "",
        createdAt: DateTime.tryParse(json["created_at"]?.toString() ?? "") ?? DateTime.now(),
        documents: docs,
      );
    } catch (e, stack) {
      debugPrint("EmergencyModel.fromJson Error: $e");
      debugPrint("Stacktrace: $stack");
      return EmergencyModel(
        id: "", patientName: "Error loading", disease: "", description: "", 
        amountNeeded: 0, amountRaised: 0, amountDirect: 0, amountPool: 0, 
        status: "ERROR", hospital: "", hospitalName: "", priority: "", 
        doctorName: "", createdAt: DateTime.now(), documents: [],
        verificationScore: 0, fraudScore: 0,
      );
    }
  }
}
