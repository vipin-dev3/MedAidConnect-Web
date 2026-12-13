from django.urls import reverse
from rest_framework import status
from rest_framework.test import APITestCase
from django.contrib.auth import get_user_model
from donations.models import PoolDonation, EmergencyDonation
from hospitals.models import Hospital
from emergency.models import EmergencyRequest
from decimal import Decimal

User = get_user_model()

class AuthTests(APITestCase):
    def setUp(self):
        self.register_url = reverse('register')
        self.login_url = reverse('token_obtain_pair')
        self.profile_url = reverse('profile')

        self.user_data = {
            "username": "testuser",
            "email": "test@example.com",
            "password": "password123",
            "phone": "1234567890"
        }
        self.user = User.objects.create_user(**self.user_data)

    def test_user_registration(self):
        data = {
            "username": "newuser",
            "email": "new@example.com",
            "password": "password123",
            "phone": "0987654321"
        }
        response = self.client.post(self.register_url, data)
        self.assertEqual(response.status_code, status.HTTP_201_CREATED)
        self.assertEqual(User.objects.filter(username="newuser").count(), 1)

    def test_user_login_success(self):
        data = {
            "username": "testuser",
            "password": "password123"
        }
        response = self.client.post(self.login_url, data)
        self.assertEqual(response.status_code, status.HTTP_200_OK)
        self.assertIn('access', response.data)

    def test_user_login_fail(self):
        data = {
            "username": "testuser",
            "password": "wrongpassword"
        }
        response = self.client.post(self.login_url, data)
        self.assertEqual(response.status_code, status.HTTP_401_UNAUTHORIZED)

    def test_profile_retrieval(self):
        self.client.force_authenticate(user=self.user)
        response = self.client.get(self.profile_url)
        self.assertEqual(response.status_code, status.HTTP_200_OK)
        self.assertEqual(response.data['username'], "testuser")

class AdminRevenueStatsViewTest(APITestCase):
    def setUp(self):
        self.super_admin = User.objects.create_user(
            username="superadmin_test",
            password="password123",
            role="SUPER_ADMIN"
        )
        self.donor = User.objects.create_user(
            username="donor_test",
            password="password123",
            role="DONOR"
        )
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
            contact_email="test@hospital.com",
            contact_phone="1234567890"
        )

        self.emergency = EmergencyRequest.objects.create(
            hospital=self.hospital,
            patient_name="Test Patient",
            disease="Test Disease",
            description="Test Description",
            amount_needed=Decimal("1000.00")
        )

        # Create some donations
        PoolDonation.objects.create(donor=self.donor, amount=Decimal("500.00"), status="SUCCESS")
        EmergencyDonation.objects.create(
            donor=self.donor,
            emergency=self.emergency,
            hospital=self.hospital,
            amount=Decimal("1200.00"),
            status="SUCCESS"
        )

        self.url = reverse('admin-revenue-stats')

    def test_get_revenue_stats_as_super_admin(self):
        self.client.force_authenticate(user=self.super_admin)
        response = self.client.get(self.url)
        self.assertEqual(response.status_code, status.HTTP_200_OK)
        self.assertEqual(response.data['total_revenue'], 1700.0)
        self.assertTrue(len(response.data['recent_transactions']) > 0)

    def test_get_revenue_stats_as_donor_fails(self):
        self.client.force_authenticate(user=self.donor)
        response = self.client.get(self.url)
        self.assertEqual(response.status_code, status.HTTP_403_FORBIDDEN)

    def test_get_admin_kpis_as_super_admin(self):
        self.client.force_authenticate(user=self.super_admin)
        response = self.client.get(reverse('admin-kpis'))
        self.assertEqual(response.status_code, status.HTTP_200_OK)
        self.assertIn('active_cases', response.data)
        self.assertIn('total_donors', response.data)
        self.assertEqual(response.data['total_donors'], 1)
