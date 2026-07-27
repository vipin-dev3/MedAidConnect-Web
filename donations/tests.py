from django.urls import reverse
from rest_framework import status
from rest_framework.test import APITestCase
from unittest.mock import patch
from django.contrib.auth import get_user_model
from emergency.models import EmergencyRequest
from hospitals.models import Hospital
from decimal import Decimal

User = get_user_model()

class DonationPaymentTests(APITestCase):
    def setUp(self):
        self.donor = User.objects.create_user(username="donor", password="password123", role="DONOR")
        
        self.hosp_user = User.objects.create_user(username="hosp_user", password="password123", role="HOSPITAL_ADMIN")
        self.hospital = Hospital.objects.create(
            user=self.hosp_user,
            name="Health Center", 
            registration_number="HC001", 
            verified=True
        )
        self.emergency = EmergencyRequest.objects.create(
            hospital=self.hospital,
            patient_name="John Doe",
            disease="Fever",
            amount_needed=Decimal("1000.00"),
            status="APPROVED"
        )
        self.order_url = reverse('create-order')
        self.verify_url = reverse('verify-payment')

    @patch('donations.views.create_order')
    def test_create_razorpay_order(self, mock_create_order):
        self.client.force_authenticate(user=self.donor)
        mock_create_order.return_value = {"id": "order_test_123", "amount": 50000, "currency": "INR"}
        
        data = {"amount": 500.00, "emergency_id": str(self.emergency.id)}
        response = self.client.post(self.order_url, data)
        
        self.assertEqual(response.status_code, status.HTTP_200_OK)
        self.assertEqual(response.data['id'], "order_test_123")

    @patch('donations.views.verify_signature')
    def test_verify_payment_success(self, mock_verify):
        self.client.force_authenticate(user=self.donor)
        mock_verify.return_value = True # Simulate signature success
        
        data = {
            "razorpay_order_id": "order_test_123",
            "razorpay_payment_id": "pay_test_123",
            "razorpay_signature": "sig_test_123",
            "amount": 500.00,
            "emergency_id": str(self.emergency.id)
        }
        
        response = self.client.post(self.verify_url, data)
        # If it returns 400, it might be due to order_id validation or other logic
        self.assertEqual(response.status_code, status.HTTP_200_OK)
        self.assertEqual(response.data['status'], "verified")
        
        # Check if emergency amount updated
        self.emergency.refresh_from_db()
        self.assertEqual(self.emergency.amount_raised, Decimal("500.00"))
