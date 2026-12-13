from django.urls import reverse
from django.contrib.auth import get_user_model
from rest_framework import status
from rest_framework.test import APITestCase
from .models import Feedback

User = get_user_model()


class FeedbackApiTests(APITestCase):
    def setUp(self):
        self.donor = User.objects.create_user(
            username="fb_donor",
            password="password123",
            role="DONOR",
        )
        self.hospital = User.objects.create_user(
            username="fb_hospital",
            password="password123",
            role="HOSPITAL_ADMIN",
        )
        self.super_admin = User.objects.create_user(
            username="fb_super",
            password="password123",
            role="SUPER_ADMIN",
        )
        self.list_url = reverse("feedback-list")

    def test_donor_can_submit_and_view_own_feedback_only(self):
        Feedback.objects.create(
            user=self.hospital,
            subject="Hospital Inquiry",
            message="Escrow settlement query",
            user_role="HOSPITAL_ADMIN",
        )
        self.client.force_authenticate(user=self.donor)
        create_resp = self.client.post(
            self.list_url,
            {"subject": "Receipt Question", "message": "How do I download receipts?"},
        )
        self.assertEqual(create_resp.status_code, status.HTTP_201_CREATED)

        list_resp = self.client.get(self.list_url)
        self.assertEqual(list_resp.status_code, status.HTTP_200_OK)
        self.assertEqual(len(list_resp.data), 1)
        self.assertEqual(list_resp.data[0]["subject"], "Receipt Question")

    def test_only_super_admin_can_respond_to_feedback(self):
        fb = Feedback.objects.create(
            user=self.donor,
            subject="Receipt Question",
            message="Need help",
            user_role="DONOR",
        )
        detail_url = reverse("feedback-detail", args=[fb.id])

        self.client.force_authenticate(user=self.donor)
        forbidden_resp = self.client.patch(detail_url, {"admin_response": "Self-approved"})
        self.assertEqual(forbidden_resp.status_code, status.HTTP_403_FORBIDDEN)

        self.client.force_authenticate(user=self.super_admin)
        admin_resp = self.client.patch(
            detail_url,
            {"is_read": True, "admin_response": "Download available in Donor Dashboard."},
        )
        self.assertEqual(admin_resp.status_code, status.HTTP_200_OK)
        fb.refresh_from_db()
        self.assertTrue(fb.is_read)
        self.assertIn("Donor Dashboard", fb.admin_response)
