from rest_framework import viewsets
from rest_framework.views import APIView
from rest_framework.response import Response
from rest_framework.permissions import IsAuthenticated
from rest_framework import status
from django.shortcuts import get_object_or_404
from emergency.models import EmergencyRequest, EmergencyVerification
from hospitals.models import Doctor
from .models import OCRResult
from .serializers import OCRResultSerializer
from .offline_ocr_service import OfflineOCRService
from .verification_service import VerificationService
from documents.models import MedicalDocument

from rest_framework import viewsets, permissions, status
from rest_framework.response import Response
from .models import OCRResult
from .serializers import OCRResultSerializer, OCRResultSummarySerializer
from accounts.permissions import IsSuperAdmin, IsHospitalAdmin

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

        # 1. OCR Extraction
        ocr_service = OfflineOCRService()
        try:
            extracted_text, signatures = ocr_service.get_text(document.file.path)
        except (ValueError, TypeError):
            # Fallback if get_text returns only 1 value (compatibility)
            extracted_text = ocr_service.get_text(document.file.path)
            signatures = {"doctor": False, "signatory": False}
        
        # Simple extraction for comparison (can reuse ocr/parser.py logic)
        from .parser import extract_patient_name, extract_amount
        ocr_data = {
            "patient_name": extract_patient_name(extracted_text),
            "bill_amount": extract_amount(extracted_text)
        }

        # 2. Step 5: OCR Verification (Compare Fields)
        form_data = {
            "patient_name": emergency.patient_name,
            "amount_needed": emergency.amount_needed
        }
        ocr_results = VerificationService.compare_fields(ocr_data, form_data)

        # 3. Step 6: Signature Verification
        sig_results = VerificationService.verify_signature(document.file.path, doctor_id)

        # 4. Step 7: Verification Score Calculation
        # Weights: Patient Name (20%), Bill (10%), Doctor Exists (20%), Signature (10%), etc.
        ocr_score = int(ocr_results["ocr_match_percentage"])
        sig_score = int(sig_results["score"])
        
        confidence = 0
        if ocr_data["patient_name"].lower() in emergency.patient_name.lower(): 
            confidence += 20
        if doctor: 
            confidence += 20
        if ocr_data["bill_amount"]: 
            confidence += 10
        
        confidence += int((sig_score / 100) * 10) # Signature Match weight (10%)
        
        # Overall status
        ver_status = "Verified" if confidence > 40 else "Rejected"

        # 5. Step 8: Save to Database
        verification, created = EmergencyVerification.objects.update_or_create(
            emergency=emergency,
            defaults={
                "doctor": doctor,
                "ocr_score": ocr_score,
                "signature_score": sig_score,
                "overall_score": confidence,
                "verification_status": "VERIFIED" if ver_status == "Verified" else "REJECTED",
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
            "ocr_result": ocr_data,
            "signature_match": sig_results["score"],
            "confidence": confidence,
            "verification_status": ver_status
        })
