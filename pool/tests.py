from django.urls import reverse
from rest_framework import status
from rest_framework.test import APITestCase
from django.contrib.auth import get_user_model
from emergency.models import EmergencyRequest
from hospitals.models import Hospital
from .models import EmergencyPool, PoolAllocation
from decimal import Decimal

User = get_user_model()

class PoolAllocationTests(APITestCase):
    def setUp(self):
        self.super_admin = User.objects.create_user(username="admin", password="password123", role="SUPER_ADMIN")
        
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
        self.pool = EmergencyPool.objects.create(current_balance=Decimal("5000.00"))
        self.url = reverse('allocate-pool-funds')

    def test_allocate_pool_funds_success(self):
        self.client.force_authenticate(user=self.super_admin)
        data = {
            "emergency_id": str(self.emergency.id),
            "amount": "1000.00"
        }
        response = self.client.post(self.url, data)
        self.assertEqual(response.status_code, status.HTTP_200_OK)
        
        self.pool.refresh_from_db()
        self.emergency.refresh_from_db()
        
        self.assertEqual(self.pool.current_balance, Decimal("4000.00"))
        self.assertEqual(self.emergency.amount_pool, Decimal("1000.00"))
        self.assertEqual(self.emergency.status, "FUNDED")
        self.assertEqual(PoolAllocation.objects.count(), 1)

    def test_insufficient_pool_fails(self):
        self.pool.current_balance = Decimal("100.00")
        self.pool.save()
        
        self.client.force_authenticate(user=self.super_admin)
        data = {
            "emergency_id": str(self.emergency.id),
            "amount": "500.00"
        }
        response = self.client.post(self.url, data)
        self.assertEqual(response.status_code, status.HTTP_400_BAD_REQUEST)
        self.assertIn("Insufficient pool balance", response.data['error'])
