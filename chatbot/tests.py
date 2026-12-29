from decimal import Decimal
from unittest.mock import Mock, patch

from django.test import override_settings
from rest_framework import status
from rest_framework.test import APITestCase

from accounts.models import User
from donations.models import EmergencyDonation
from emergency.models import EmergencyRequest
from hospitals.models import Hospital
from pool.models import EmergencyPool


class ChatbotAPITests(APITestCase):
    def setUp(self):
        self.pool = EmergencyPool.objects.create(
            current_balance=Decimal("125000.00"),
            total_received=Decimal("200000.00"),
            total_disbursed=Decimal("75000.00"),
            max_capacity=Decimal("2000000.00"),
        )
        self.hosp_user = User.objects.create_user(
            username="hosp_bot",
            password="Password!123",
            role=User.Role.HOSPITAL_ADMIN,
        )
        self.hospital = Hospital.objects.create(
            user=self.hosp_user,
            name="Apollo Heart Center",
            registration_number="HOSP-BOT-01",
            address="MG Road, Bengaluru",
            contact_email="apollo@example.org",
            contact_phone="9876543210",
            verified=True,
        )
        self.approved_case = EmergencyRequest.objects.create(
            hospital=self.hospital,
            patient_name="Meera Nair",
            disease="Valve Replacement",
            amount_needed=Decimal("150000.00"),
            amount_raised=Decimal("50000.00"),
            priority="CRITICAL",
            status=EmergencyRequest.Status.APPROVED,
        )
        self.pending_case = EmergencyRequest.objects.create(
            hospital=self.hospital,
            patient_name="Confidential Pending Patient",
            disease="Secret Internal Case",
            amount_needed=Decimal("90000.00"),
            priority="HIGH",
            status=EmergencyRequest.Status.PENDING,
        )
        self.donor = User.objects.create_user(
            username="donor_bot",
            password="Password!123",
            role=User.Role.DONOR,
        )
        EmergencyDonation.objects.create(
            donor=self.donor,
            emergency=self.approved_case,
            hospital=self.hospital,
            amount=Decimal("4000.00"),
            status="SUCCESS",
        )

    @override_settings(GEMINI_API_KEY="")
    def test_public_pool_and_case_isolation(self):
        pool_resp = self.client.post(
            "/api/chatbot/",
            {"message": "What is the Emergency Pool balance?"},
            format="json",
        )
        self.assertEqual(pool_resp.status_code, status.HTTP_200_OK)
        self.assertEqual(pool_resp.data["engine"], "fallback")
        self.assertEqual(pool_resp.data["role"], "PUBLIC")
        self.assertIn("125,000", pool_resp.data["reply"])

        case_resp = self.client.post(
            "/api/chatbot/",
            {"message": "Show active emergency cases"},
            format="json",
        )
        self.assertEqual(case_resp.status_code, status.HTTP_200_OK)
        self.assertIn("Meera Nair", case_resp.data["reply"])
        self.assertNotIn("Confidential Pending Patient", case_resp.data["reply"])

    @override_settings(GEMINI_API_KEY="")
    def test_donor_scoped_summary_and_medical_guardrail(self):
        self.client.force_authenticate(user=self.donor)
        resp = self.client.post(
            "/api/chatbot/",
            {"message": "Show my donations"},
            format="json",
        )
        self.assertEqual(resp.status_code, status.HTTP_200_OK)
        self.assertEqual(resp.data["role"], User.Role.DONOR)
        self.assertIn("4,000", resp.data["reply"])

        med_resp = self.client.post(
            "/api/chatbot/",
            {"message": "What medicine dosage should I take?"},
            format="json",
        )
        self.assertEqual(med_resp.status_code, status.HTTP_200_OK)
        self.assertIn("cannot provide medical diagnoses", med_resp.data["reply"])

    @override_settings(GEMINI_API_KEY="")
    def test_hospital_admin_scoped_summary(self):
        self.client.force_authenticate(user=self.hosp_user)
        resp = self.client.post(
            "/api/chatbot/",
            {"message": "What is my hospital status?"},
            format="json",
        )
        self.assertEqual(resp.status_code, status.HTTP_200_OK)
        self.assertEqual(resp.data["role"], User.Role.HOSPITAL_ADMIN)
        self.assertIn("Apollo Heart Center", resp.data["reply"])
        self.assertIn("1 case(s) in draft/pending review", resp.data["reply"])

    @override_settings(GEMINI_API_KEY="fake-gemini-key", GEMINI_MODEL="gemini-3.5-flash-lite")
    @patch("chatbot.services.requests.post")
    def test_gemini_integration_and_graceful_fallback_on_error(self, mock_post):
        mock_ok = Mock()
        mock_ok.status_code = 200
        mock_ok.json.return_value = {
            "candidates": [
                {
                    "content": {
                        "parts": [
                            {
                                "text": (
                                    '{"reply": "Funds go directly to Apollo Heart Center escrow.", '
                                    '"follow_ups": ["Check pool balance", "Compare urgent cases"]}'
                                )
                            }
                        ]
                    }
                }
            ]
        }
        mock_post.return_value = mock_ok

        resp = self.client.post(
            "/api/chatbot/",
            {
                "message": "How does escrow work?",
                "history": [{"role": "user", "content": "Hi"}],
            },
            format="json",
        )
        self.assertEqual(resp.status_code, status.HTTP_200_OK)
        self.assertEqual(resp.data["engine"], "gemini")
        self.assertIn("Apollo Heart Center escrow", resp.data["reply"])
        self.assertEqual(
            resp.data["suggestions"],
            ["Check pool balance", "Compare urgent cases"],
        )

        mock_post.side_effect = RuntimeError("Network timeout")
        fallback_resp = self.client.post(
            "/api/chatbot/",
            {"message": "How does escrow work?"},
            format="json",
        )
        self.assertEqual(fallback_resp.status_code, status.HTTP_200_OK)
        self.assertEqual(fallback_resp.data["engine"], "fallback")

    @override_settings(GEMINI_API_KEY="fake-gemini-key", GEMINI_MODEL="gemini-2.5-flash")
    @patch("chatbot.services.requests.post")
    def test_gemini_retries_fallback_model_on_404(self, mock_post):
        mock_404 = Mock()
        mock_404.status_code = 404

        mock_ok = Mock()
        mock_ok.status_code = 200
        mock_ok.json.return_value = {
            "candidates": [
                {
                    "content": {
                        "parts": [
                            {"text": "internal scratch", "thought": True},
                            {"text": "Recovered on newer Flash Lite model."},
                        ]
                    }
                }
            ]
        }
        mock_post.side_effect = [mock_404, mock_ok]

        resp = self.client.post(
            "/api/chatbot/",
            {"message": "How does escrow work?"},
            format="json",
        )
        self.assertEqual(resp.status_code, status.HTTP_200_OK)
        self.assertEqual(resp.data["engine"], "gemini")
        self.assertEqual(resp.data["reply"], "Recovered on newer Flash Lite model.")

    @override_settings(GEMINI_API_KEY="")
    def test_crisis_escalation_and_compact_table_fallback(self):
        crisis_resp = self.client.post(
            "/api/chatbot/",
            {"message": "My father has sudden chest pain right now"},
            format="json",
        )
        self.assertEqual(crisis_resp.status_code, status.HTTP_200_OK)
        self.assertIn("112", crisis_resp.data["reply"])

        table_resp = self.client.post(
            "/api/chatbot/",
            {"message": "can you make table of active cases"},
            format="json",
        )
        self.assertEqual(table_resp.status_code, status.HTTP_200_OK)
        self.assertIn("| Patient | Condition | Progress |", table_resp.data["reply"])
        self.assertIn("₹50,000 / ₹150,000", table_resp.data["reply"])

        pool_table_resp = self.client.post(
            "/api/chatbot/",
            {"message": "show pool balance table"},
            format="json",
        )
        self.assertEqual(pool_table_resp.status_code, status.HTTP_200_OK)
        self.assertIn("| Metric | Value |", pool_table_resp.data["reply"])
        self.assertIn("₹125,000", pool_table_resp.data["reply"])

        rbac_resp = self.client.post(
            "/api/chatbot/",
            {"message": "How do roles and RBAC work?"},
            format="json",
        )
        self.assertEqual(rbac_resp.status_code, status.HTTP_200_OK)
        self.assertIn("4-role RBAC", rbac_resp.data["reply"])

    def test_rejects_empty_message(self):
        resp = self.client.post("/api/chatbot/", {"message": ""}, format="json")
        self.assertEqual(resp.status_code, status.HTTP_400_BAD_REQUEST)
