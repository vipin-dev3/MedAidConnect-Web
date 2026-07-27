from django.urls import reverse
from rest_framework import status
from rest_framework.test import APITestCase
from django.contrib.auth import get_user_model
from .models import Hospital
import io
from PIL import Image

User = get_user_model()

class HospitalRegistrationTests(APITestCase):
    def setUp(self):
        self.url = reverse('register-hospital')
        
    def generate_dummy_image(self):
        file = io.BytesIO()
        image = Image.new('RGB', (100, 100))
        image.save(file, 'png')
        file.name = 'test.png'
        file.seek(0)
        return file

    def test_hospital_registration(self):
        data = {
            "username": "testhospital",
            "email": "hosp@test.com",
            "password": "password123",
            "phone": "1234567890",
            "hospital_name": "Life Care Hospital",
            "registration_number": "REG456",
            "address": "123 Health St",
            "license": self.generate_dummy_image(),
            "account_holder_name": "Hospital Admin",
            "bank_name": "Health Bank",
            "account_number": "123456789",
            "ifsc_code": "HBK0001"
        }
        response = self.client.post(self.url, data, format='multipart')
        self.assertEqual(response.status_code, status.HTTP_201_CREATED)
        self.assertEqual(Hospital.objects.filter(name="Life Care Hospital").count(), 1)
        hospital = Hospital.objects.get(name="Life Care Hospital")
        self.assertFalse(hospital.verified) # Should be unverified by default

    def test_duplicate_registration_fails(self):
        # Create a user first
        User.objects.create_user(username="testhospital", password="password123")
        data = {
            "username": "testhospital",
            "email": "hosp2@test.com",
            "password": "password123",
            "phone": "1234567890",
            "hospital_name": "Life Care Hospital 2",
            "registration_number": "REG457",
            "address": "123 Health St",
            "account_holder_name": "Hospital Admin",
            "bank_name": "Health Bank",
            "account_number": "1234567890",
            "ifsc_code": "HBK0001"
        }
        response = self.client.post(self.url, data)
        self.assertEqual(response.status_code, status.HTTP_400_BAD_REQUEST)
