from rest_framework import serializers
from .models import OCRResult

class OCRResultSummarySerializer(serializers.ModelSerializer):
    class Meta:
        model = OCRResult
        fields = (
            "is_verified", 
            "verification_score", 
            "fraud_level", 
            "fraud_score", 
            "patient_name", 
            "hospital_name", 
            "doctor_name", 
            "diagnosis", 
            "bill_amount", 
            "fraud_reasons",
            "is_duplicate",
            "ocr_form_mismatch",
            "hospital_trust_score",
            "doctor_verified",
            "signature_detected",
            "signatory_verified",
            "extracted_text",
            "blockchain_hash"
        )

class OCRResultSerializer(serializers.ModelSerializer):
    class Meta:
        model = OCRResult
        fields = "__all__"
