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
            name="Apollo", 
            registration_number="HC001", 
            verified=True
        )
        self.doctor = Doctor.objects.create(hospital=self.hospital, doctor_name="Dr. Smith", registration_number="DR001")
        self.emergency = EmergencyRequest.objects.create(
            hospital=self.hospital,
            patient_name="John Doe",
            disease="Fever",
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
    def test_document_verification_flow(self, mock_sig, mock_extract, mock_preprocess):
        self.client.force_authenticate(user=self.reviewer)
        
        # Setup mocks
        mock_preprocess.return_value = MagicMock()
        # Ensure the mock returns text that the parser will definitely find
        mock_extract.return_value = ([
            {'text': 'Hospital: Apollo', 'confidence': 0.99},
            {'text': 'Patient: John Doe', 'confidence': 0.98},
            {'text': 'Total Amount: 1000.00', 'confidence': 0.97}
        ], 98.0)
        mock_sig.return_value = {"score": 100, "status": "Verified"}

        data = {
            "emergency_id": str(self.emergency.id),
            "doctor_id": str(self.doctor.id),
            "document_id": str(self.document.id)
        }
        
        response = self.client.post(self.url, data)
        self.assertEqual(response.status_code, status.HTTP_200_OK)
        # The result should be 'verified' if confidence > 70
        self.assertEqual(response.data['status'], "verified")
        self.assertGreater(response.data['overall_score'], 70)
