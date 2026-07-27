from django.urls import reverse
from rest_framework import status
from rest_framework.test import APITestCase
from django.contrib.auth import get_user_model
from .models import Notification

User = get_user_model()

class NotificationTests(APITestCase):
    def setUp(self):
        self.super_admin = User.objects.create_user(username="admin", password="password123", role="SUPER_ADMIN")
        self.donor1 = User.objects.create_user(username="donor1", password="password123", role="DONOR")
        self.donor2 = User.objects.create_user(username="donor2", password="password123", role="DONOR")
        self.hospital = User.objects.create_user(username="hosp", password="password123", role="HOSPITAL_ADMIN")
        
        self.list_url = reverse('notifications-list')
        self.broadcast_url = reverse('notifications-broadcast')

    def test_broadcast_to_all(self):
        self.client.force_authenticate(user=self.super_admin)
        data = {
            "title": "Platform Maintenance",
            "message": "We will be down for 2 hours tonight."
        }
        response = self.client.post(self.broadcast_url, data)
        self.assertEqual(response.status_code, status.HTTP_200_OK)
        # 4 users: admin, donor1, donor2, hospital
        self.assertEqual(Notification.objects.count(), 4)

    def test_broadcast_to_donors_only(self):
        self.client.force_authenticate(user=self.super_admin)
        data = {
            "title": "New Features for Donors",
            "message": "Check out the impact dashboard.",
            "role": "DONOR"
        }
        response = self.client.post(self.broadcast_url, data)
        self.assertEqual(response.status_code, status.HTTP_200_OK)
        # 2 donors
        self.assertEqual(Notification.objects.filter(user__role="DONOR").count(), 2)
        self.assertEqual(Notification.objects.count(), 2)

    def test_user_gets_own_notifications(self):
        Notification.objects.create(user=self.donor1, title="Test", message="Msg")
        self.client.force_authenticate(user=self.donor1)
        response = self.client.get(self.list_url)
        self.assertEqual(response.status_code, status.HTTP_200_OK)
        self.assertEqual(len(response.data), 1)
