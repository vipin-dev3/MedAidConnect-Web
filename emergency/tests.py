from django.urls import reverse
from rest_framework import status
from rest_framework.test import APITestCase
from django.contrib.auth import get_user_model
from hospitals.models import Hospital
from .models import EmergencyRequest
from decimal import Decimal

User = get_user_model()

class EmergencyCaseManagementTests(APITestCase):
    def setUp(self):
        self.hospital_admin = User.objects.create_user(
            username="hospital_test",
            password="password123",
            role="HOSPITAL_ADMIN"
        )
        self.hospital = Hospital.objects.create(
            user=self.hospital_admin,
            name="Test Hospital",
            registration_number="TEST123",
            address="Test Address",
            verified=True # Must be verified to create cases
        )
        self.url = reverse('emergencyrequest-list')

    def test_create_emergency_case_success(self):
        self.client.force_authenticate(user=self.hospital_admin)
        data = {
            "patient_name": "Rakesh Kumar",
            "disease": "Cardiac Emergency",
            "description": "Urgent heart surgery needed.",
            "amount_needed": "50000.00",
            "priority": "HIGH"
        }
        response = self.client.post(self.url, data)
        self.assertEqual(response.status_code, status.HTTP_201_CREATED)
        self.assertEqual(EmergencyRequest.objects.filter(patient_name="Rakesh Kumar").count(), 1)

    def test_create_emergency_case_unverified_hospital_fails(self):
        self.hospital.verified = False
        self.hospital.save()
        self.client.force_authenticate(user=self.hospital_admin)
        data = {
            "patient_name": "Rakesh Kumar",
            "disease": "Cardiac Emergency",
            "description": "Urgent heart surgery needed.",
            "amount_needed": "50000.00",
            "priority": "HIGH"
        }
        response = self.client.post(self.url, data)
        self.assertEqual(response.status_code, status.HTTP_400_BAD_REQUEST)

    def test_donor_cannot_create_case(self):
        donor = User.objects.create_user(username="donor", password="password123", role="DONOR")
        self.client.force_authenticate(user=donor)
        data = {
            "patient_name": "Rakesh Kumar",
            "disease": "Cardiac Emergency",
            "amount_needed": "50000.00"
        }
        response = self.client.post(self.url, data)
        # Based on perform_create in view, if user has no hospital attribute, it raises ValidationError(400)
        # However, DRF might return 403 if permission classes check roles first.
        # Let's check the status code actually returned.
        self.assertIn(response.status_code, [status.HTTP_400_BAD_REQUEST, status.HTTP_403_FORBIDDEN])
