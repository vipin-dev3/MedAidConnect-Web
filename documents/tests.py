import io
from decimal import Decimal
from unittest.mock import patch
from django.core.files.uploadedfile import SimpleUploadedFile
from django.urls import reverse
from django.contrib.auth import get_user_model
from PIL import Image
from rest_framework import status
from rest_framework.test import APITestCase
from emergency.models import EmergencyRequest
from hospitals.models import Hospital
from .models import MedicalDocument

User = get_user_model()


def _dummy_png_bytes():
    buf = io.BytesIO()
    Image.new("RGB", (64, 64), color="white").save(buf, format="PNG")
    return buf.getvalue()


class MedicalDocumentViewSetTests(APITestCase):
    def setUp(self):
        self.hosp_user = User.objects.create_user(
            username="doc_hosp_admin",
            password="password123",
            role="HOSPITAL_ADMIN",
        )
        self.other_hosp_user = User.objects.create_user(
            username="other_hosp_admin",
            password="password123",
            role="HOSPITAL_ADMIN",
        )
        self.donor = User.objects.create_user(
            username="doc_donor",
            password="password123",
            role="DONOR",
        )
        self.reviewer = User.objects.create_user(
            username="doc_reviewer",
            password="password123",
            role="REVIEW_ADMIN",
        )
        self.hospital = Hospital.objects.create(
            user=self.hosp_user,
            name="Metro Care Hospital",
            registration_number="MCH-001",
            verified=True,
        )
        self.other_hospital = Hospital.objects.create(
            user=self.other_hosp_user,
            name="Other Hospital",
            registration_number="OTH-002",
            verified=True,
        )
        self.pending_case = EmergencyRequest.objects.create(
            hospital=self.hospital,
            patient_name="Aarav Sharma",
            disease="Trauma Surgery",
            amount_needed=Decimal("25000.00"),
            status="PENDING",
        )
        self.approved_case = EmergencyRequest.objects.create(
            hospital=self.hospital,
            patient_name="Meera Nair",
            disease="Cardiac Care",
            amount_needed=Decimal("40000.00"),
            status="APPROVED",
        )
        self.list_url = reverse("documents-list")

    @patch("documents.views.run_ocr")
    @patch("documents.views.BlockchainService.record_manual_verification", return_value="0xdoc_hash_123")
    @patch("documents.views.PinataIPFSService.upload_file", return_value="QmTestCid123")
    def test_owning_hospital_can_upload_medical_document(self, mock_ipfs, mock_chain, mock_ocr):
        self.client.force_authenticate(user=self.hosp_user)
        upload = SimpleUploadedFile("report.png", _dummy_png_bytes(), content_type="image/png")
        response = self.client.post(
            self.list_url,
            {
                "emergency_request": str(self.pending_case.id),
                "document_type": "MEDICAL_REPORT",
                "file": upload,
            },
            format="multipart",
        )
        self.assertEqual(response.status_code, status.HTTP_201_CREATED)
        doc = MedicalDocument.objects.get(id=response.data["id"])
        self.assertEqual(doc.ipfs_cid, "QmTestCid123")
        self.assertEqual(doc.blockchain_hash, "0xdoc_hash_123")
        mock_ipfs.assert_called_once()
        mock_chain.assert_called_once()
        mock_ocr.assert_called_once()

    def test_donor_cannot_upload_medical_document(self):
        self.client.force_authenticate(user=self.donor)
        upload = SimpleUploadedFile("report.png", _dummy_png_bytes(), content_type="image/png")
        response = self.client.post(
            self.list_url,
            {
                "emergency_request": str(self.pending_case.id),
                "document_type": "MEDICAL_REPORT",
                "file": upload,
            },
            format="multipart",
        )
        self.assertEqual(response.status_code, status.HTTP_403_FORBIDDEN)

    def test_donor_only_sees_documents_for_approved_cases(self):
        MedicalDocument.objects.create(
            emergency_request=self.pending_case,
            document_type="MEDICAL_REPORT",
            file="medical_documents/pending.png",
        )
        MedicalDocument.objects.create(
            emergency_request=self.approved_case,
            document_type="BILL",
            file="medical_documents/approved.png",
        )
        self.client.force_authenticate(user=self.donor)
        donor_resp = self.client.get(self.list_url)
        self.assertEqual(donor_resp.status_code, status.HTTP_200_OK)
        self.assertEqual(len(donor_resp.data), 1)
        self.assertEqual(donor_resp.data[0]["document_type"], "BILL")

        self.client.force_authenticate(user=self.reviewer)
        rev_resp = self.client.get(self.list_url)
        self.assertEqual(rev_resp.status_code, status.HTTP_200_OK)
        self.assertEqual(len(rev_resp.data), 2)
