from rest_framework import viewsets, permissions, status
from rest_framework.views import APIView
from rest_framework.response import Response
from rest_framework.permissions import IsAuthenticated
from django.shortcuts import get_object_or_404
from emergency.models import EmergencyRequest, EmergencyVerification
from hospitals.models import Doctor
from documents.models import MedicalDocument
from accounts.permissions import IsSuperAdmin, IsHospitalAdmin
from .models import OCRResult
from .serializers import OCRResultSerializer, OCRResultSummarySerializer
from .preprocessing import ImagePreprocessor
from .extraction import TextExtractor
from .signature import SignatureVerifier
from .verification_service import VerificationService
from .parser import (
    extract_patient_name,
    extract_amount,
    extract_hospital_name,
    extract_doctor_name,
    extract_diagnosis,
    extract_registration_number
)

class OCRResultViewSet(viewsets.ModelViewSet):
    queryset = OCRResult.objects.all().order_by("-created_at")
    serializer_class = OCRResultSerializer

    def get_permissions(self):
        if self.action in ["destroy"]:
            return [permissions.IsAuthenticated(), (IsSuperAdmin | IsHospitalAdmin)()]
        return [permissions.IsAuthenticated()]
    permission_classes = [IsAuthenticated]

    def get_queryset(self):
        user = self.request.user
        role = getattr(user, "role", "")
        if role in ["SUPER_ADMIN", "REVIEW_ADMIN"]:
            return OCRResult.objects.all().order_by("-created_at")
        if role == "HOSPITAL_ADMIN" and hasattr(user, "hospital"):
            return OCRResult.objects.filter(
                document__emergency_request__hospital=user.hospital
            ).order_by("-created_at")
        return OCRResult.objects.none()

class VerifyDocumentView(APIView):
    permission_classes = [IsAuthenticated]

    def post(self, request):
        """
        Step 10: API /api/verify-document/
        """
        emergency_id = request.data.get("emergency_id")
        doctor_id = request.data.get("doctor_id")
        document_id = request.data.get("document_id")

        if not all([emergency_id, doctor_id, document_id]):
            return Response({"error": "Missing required fields"}, status=status.HTTP_400_BAD_REQUEST)

        emergency = get_object_or_404(EmergencyRequest, id=emergency_id)
        doctor = get_object_or_404(Doctor, id=doctor_id)
        document = get_object_or_404(MedicalDocument, id=document_id)

        # 1. Preprocessing (OpenCV)
        processed_image = ImagePreprocessor.process(document.file.path)

        # 2. Extraction (EasyOCR)
        blocks, ocr_confidence = TextExtractor.extract(processed_image)
        full_text = " ".join([b['text'] for b in blocks])
        
        ocr_data = {
            "hospital_name": extract_hospital_name(full_text),
            "patient_name": extract_patient_name(full_text),
            "doctor_name": extract_doctor_name(full_text),
            "registration_no": extract_registration_number(full_text),
            "disease": extract_diagnosis(full_text),
            "bill_amount": extract_amount(full_text)
        }

        # 3. OCR Verification (Compare Fields)
        form_data = {
            "patient_name": emergency.patient_name,
            "amount_needed": emergency.amount_needed
        }
        ocr_results = VerificationService.compare_fields(ocr_data, form_data)

        # 4. Signature Verification (OpenCV)
        sig_results = SignatureVerifier.verify(processed_image, doctor_id)
        sig_score = int(sig_results.get("score", 0))

        # 5. Verification Score Calculation
        # Use the matched fields from VerificationService.compare_fields which now uses fuzzy matching
        ocr_score = int(ocr_results.get("ocr_match_percentage", 0))
        confidence = 0
        if "patient_name" in ocr_results["matched_fields"]:
            confidence += 40
        if "amount_needed" in ocr_results["matched_fields"]:
            confidence += 20
        
        confidence += int((sig_score / 100) * 40) # Signature Match weight (40%)
        
        # Overall status
        ver_status = "verified" if confidence >= 70 else "needs_review"
        db_score = 100 if ocr_results["ocr_match_percentage"] >= 80 else 50

        # 6. Save to Database
        verification, created = EmergencyVerification.objects.update_or_create(
            emergency=emergency,
            defaults={
                "doctor": doctor,
                "ocr_score": ocr_score,
                "signature_score": sig_score,
                "overall_score": confidence,
                "verification_status": "VERIFIED" if ver_status == "verified" else "REJECTED",
                "metadata": {
                    "ocr_data": ocr_data,
                    "matched_fields": ocr_results["matched_fields"],
                    "missing_fields": ocr_results["missing_fields"]
                }
            }
        )
        
        # Update emergency record
        emergency.doctor = doctor
        emergency.save()

        return Response({
            "status": ver_status,
            "ocr": {
                "hospital_name": ocr_data.get("hospital_name", ""),
                "patient_name": ocr_data.get("patient_name", ""),
                "doctor_name": ocr_data.get("doctor_name") or doctor.doctor_name,
                "registration_no": ocr_data.get("registration_no") or doctor.registration_number,
                "department": doctor.department,
                "disease": ocr_data.get("disease") or emergency.disease,
                "bill_amount": ocr_data.get("bill_amount", "0")
            },
            "ocr_confidence": ocr_confidence,
            "signature_similarity": sig_score,
            "database_validation": db_score,
            "overall_score": confidence
        })
