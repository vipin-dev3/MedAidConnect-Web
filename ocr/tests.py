from django.urls import reverse
from rest_framework import status
from rest_framework.test import APITestCase
from unittest.mock import patch, MagicMock
from django.contrib.auth import get_user_model
from emergency.models import EmergencyRequest
from hospitals.models import Hospital, Doctor
from documents.models import MedicalDocument
from decimal import Decimal

User = get_user_model()

class OCRVerificationTests(APITestCase):
    def setUp(self):
        self.reviewer = User.objects.create_user(username="reviewer", password="password123", role="REVIEW_ADMIN")
        
        self.hosp_user = User.objects.create_user(username="hosp_admin", password="password123", role="HOSPITAL_ADMIN")
        self.hospital = Hospital.objects.create(
            user=self.hosp_user,
            name="Apollo Hospital", 
            registration_number="HC-001", 
            verified=True
        )
        self.doctor = Doctor.objects.create(hospital=self.hospital, doctor_name="Dr. Smith", registration_number="DR001")
        self.emergency = EmergencyRequest.objects.create(
            hospital=self.hospital,
            patient_name="Rakesh Kumar",
            disease="Cardiac Emergency",
            amount_needed=Decimal("1000.00")
        )
        self.document = MedicalDocument.objects.create(
            emergency_request=self.emergency,
            document_type="MEDICAL_REPORT",
            file="test.png"
        )
        self.url = reverse('verify-document')

    @patch('ocr.views.ImagePreprocessor.process')
    @patch('ocr.views.TextExtractor.extract')
    @patch('ocr.views.SignatureVerifier.verify')
    def test_fuzzy_name_match_pass(self, mock_sig, mock_extract, mock_preprocess):
        """Test that minor typos in name (Rakesh Kmr) still allow verification."""
        self.client.force_authenticate(user=self.reviewer)
        
        mock_preprocess.return_value = MagicMock()
        mock_extract.return_value = ([
            {'text': 'Hospital: Apollo Hospital', 'confidence': 0.99},
            {'text': 'Patient: Rakesh Kmr', 'confidence': 0.98}, # Typos
            {'text': 'Total: 1005.00', 'confidence': 0.97}      # Within 5% buffer
        ], 98.0)
        mock_sig.return_value = {"score": 100, "status": "Verified"}

        data = {
            "emergency_id": str(self.emergency.id),
            "doctor_id": str(self.doctor.id),
            "document_id": str(self.document.id)
        }
        
        response = self.client.post(self.url, data)
        self.assertEqual(response.status_code, status.HTTP_200_OK)
        # Now it should pass as 'verified' due to fuzzy matching
        self.assertEqual(response.data['status'], "verified")

    @patch('ocr.views.ImagePreprocessor.process')
    @patch('ocr.views.TextExtractor.extract')
    @patch('ocr.views.SignatureVerifier.verify')
    def test_robust_registration_number_match(self, mock_sig, mock_extract, mock_preprocess):
        """Test that registration numbers with OCR errors (HC001 vs HC-001) are matched."""
        self.client.force_authenticate(user=self.reviewer)
        
        mock_preprocess.return_value = MagicMock()
        mock_extract.return_value = ([
            {'text': 'Reg No: HC001', 'confidence': 0.95}, # Missing hyphen
            {'text': 'Patient: Rakesh Kumar', 'confidence': 0.98},
            {'text': 'Total: 1000.00', 'confidence': 0.97}
        ], 95.0)
        mock_sig.return_value = {"score": 90, "status": "Verified"}

        data = {
            "emergency_id": str(self.emergency.id),
            "doctor_id": str(self.doctor.id),
            "document_id": str(self.document.id)
        }
        
        response = self.client.post(self.url, data)
        self.assertEqual(response.status_code, status.HTTP_200_OK)
        # Should correctly link to the hospital/doctor despite the hyphen mismatch
        self.assertEqual(response.data['ocr']['registration_no'], "HC001")
