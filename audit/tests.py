from decimal import Decimal
import uuid
from django.test import TestCase
from django.contrib.auth import get_user_model
from .models import AuditLog

User = get_user_model()


class AuditLogModelTests(TestCase):
    def setUp(self):
        self.admin = User.objects.create_user(
            username="audit_admin",
            password="password123",
            role="SUPER_ADMIN",
        )

    def test_create_audit_log_records_actor_and_details(self):
        target_id = uuid.uuid4()
        log = AuditLog.objects.create(
            actor=self.admin,
            action="HOSPITAL_APPROVED",
            entity_type="Hospital",
            entity_id=target_id,
            details={"hospital_name": "Apollo Care", "amount": str(Decimal("50000.00"))},
        )
        self.assertEqual(AuditLog.objects.count(), 1)
        self.assertEqual(log.actor, self.admin)
        self.assertEqual(log.action, "HOSPITAL_APPROVED")
        self.assertEqual(log.entity_id, target_id)
        self.assertEqual(log.details["hospital_name"], "Apollo Care")

    def test_audit_log_preserves_record_if_actor_deleted(self):
        log = AuditLog.objects.create(
            actor=self.admin,
            action="CASE_REJECTED",
            entity_type="EmergencyRequest",
            entity_id=uuid.uuid4(),
            details={"reason": "Incomplete signature"},
        )
        self.admin.delete()
        log.refresh_from_db()
        self.assertIsNone(log.actor)
        self.assertEqual(log.action, "CASE_REJECTED")
