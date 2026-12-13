from decimal import Decimal
from unittest.mock import patch
from django.urls import reverse
from django.contrib.auth import get_user_model
from rest_framework import status
from rest_framework.test import APITestCase
from emergency.models import EmergencyRequest
from hospitals.models import Hospital, HospitalBankAccount
from pool.models import EmergencyPool
from .models import FundRelease

User = get_user_model()


class FundReleaseApiTests(APITestCase):
    def setUp(self):
        self.super_admin = User.objects.create_user(
            username="funds_admin",
            password="password123",
            role="SUPER_ADMIN",
        )
        self.donor = User.objects.create_user(
            username="funds_donor",
            password="password123",
            role="DONOR",
        )
        self.hosp_user = User.objects.create_user(
            username="funds_hosp",
            password="password123",
            role="HOSPITAL_ADMIN",
        )
        self.hospital = Hospital.objects.create(
            user=self.hosp_user,
            name="Apex Trauma Hospital",
            registration_number="ATH-101",
            verified=True,
        )
        self.bank_account = HospitalBankAccount.objects.create(
            hospital=self.hospital,
            account_holder_name="Apex Trauma Trust",
            bank_name="HDFC Bank",
            account_number="123456789012",
            ifsc_code="HDFC0000123",
            verified=True,
        )
        self.emergency = EmergencyRequest.objects.create(
            hospital=self.hospital,
            patient_name="Suresh Verma",
            disease="Neurosurgery",
            amount_needed=Decimal("20000.00"),
            status="APPROVED",
        )
        self.pool = EmergencyPool.objects.create(current_balance=Decimal("50000.00"))
        self.disburse_url = reverse("admin-disburse")
        self.stats_url = reverse("transparency-stats")
        self.hospital_payments_url = reverse("hospital-payments")

    @patch("funds.services.BlockchainService.record_disbursement_on_blockchain", return_value="0xrelease_hash_999")
    def test_super_admin_can_disburse_funds_and_snapshot_bank_account(self, mock_chain):
        self.client.force_authenticate(user=self.super_admin)
        resp = self.client.post(
            self.disburse_url,
            {"emergency_id": str(self.emergency.id), "amount": "20000.00"},
        )
        self.assertEqual(resp.status_code, status.HTTP_200_OK)
        self.assertEqual(resp.data["blockchain_hash"], "0xrelease_hash_999")
        mock_chain.assert_called_once()

        self.pool.refresh_from_db()
        self.emergency.refresh_from_db()
        self.assertEqual(self.pool.current_balance, Decimal("30000.00"))
        self.assertEqual(self.emergency.status, "FUNDED")

        release = FundRelease.objects.get(id=resp.data["release_id"])
        self.assertEqual(release.bank_account_snapshot["masked_account_number"], "****9012")

        # Public transparency endpoint reflects disbursement without exposing bank account details
        self.client.force_authenticate(user=None)
        stats_resp = self.client.get(self.stats_url)
        self.assertEqual(stats_resp.status_code, status.HTTP_200_OK)
        self.assertEqual(stats_resp.data["total_disbursed"], 20000.0)

        # Hospital payments hub exposes payout record to owning hospital
        self.client.force_authenticate(user=self.hosp_user)
        hub_resp = self.client.get(self.hospital_payments_url)
        self.assertEqual(hub_resp.status_code, status.HTTP_200_OK)
        self.assertEqual(len(hub_resp.data), 1)
        self.assertEqual(hub_resp.data[0]["type"], "POOL_RELEASE")

    def test_donor_cannot_trigger_disbursement(self):
        self.client.force_authenticate(user=self.donor)
        resp = self.client.post(
            self.disburse_url,
            {"emergency_id": str(self.emergency.id), "amount": "5000.00"},
        )
        self.assertEqual(resp.status_code, status.HTTP_403_FORBIDDEN)
