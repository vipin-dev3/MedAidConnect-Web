import os
import logging
from decimal import Decimal
from django.core.management.base import BaseCommand
from django.core.management import call_command
from django.conf import settings
from django.contrib.auth import get_user_model
from hospitals.models import Hospital
from pool.models import EmergencyPool
from emergency.models import EmergencyRequest

logger = logging.getLogger(__name__)
User = get_user_model()

DEMO_USERS = [
    {
        'username': 'superadmin',
        'email': 'superadmin@test.com',
        'password': 'team@7',
        'role': User.Role.SUPER_ADMIN,
        'is_superuser': True,
        'is_staff': True,
        'is_verified': True,
    },
    {
        'username': 'vipin_donor',
        'email': 'donor@medaid.com',
        'password': 'team@7',
        'role': User.Role.DONOR,
        'is_superuser': False,
        'is_staff': False,
        'is_verified': True,
    },
    {
        'username': 'hospitaladmin',
        'email': 'hospitaladmin@test.com',
        'password': 'team@7',
        'role': User.Role.HOSPITAL_ADMIN,
        'is_superuser': False,
        'is_staff': False,
        'is_verified': True,
    },
    {
        'username': 'reviewadmin',
        'email': 'reviewadmin@test.com',
        'password': 'team@7',
        'role': User.Role.REVIEW_ADMIN,
        'is_superuser': False,
        'is_staff': False,
        'is_verified': True,
    },
]

class Command(BaseCommand):
    help = "Seeds database with initial fixture data and ensures demo credentials work"

    def handle(self, *args, **options):
        self.stdout.write("Starting initial database seeding process...")

        # Step 1: Load fixture if database is missing emergency cases
        seed_file = settings.BASE_DIR / "seed_data.json"
        has_cases = EmergencyRequest.objects.exists()
        user_count = User.objects.count()

        if seed_file.exists() and (not has_cases or user_count <= 1):
            self.stdout.write(f"Loading data fixture from {seed_file}...")
            try:
                call_command("loaddata", str(seed_file), verbosity=1)
                self.stdout.write(self.style.SUCCESS("Successfully loaded seed_data.json!"))
            except Exception as e:
                self.stdout.write(self.style.WARNING(f"Fixture load warning (continuing): {e}"))
        else:
            self.stdout.write(f"Database already has {EmergencyRequest.objects.count()} cases and {User.objects.count()} users.")

        # Step 2: Ensure demo accounts are created/updated with correct passwords and roles
        for cfg in DEMO_USERS:
            user = User.objects.filter(username=cfg['username']).first()
            if not user:
                user = User.objects.create(
                    username=cfg['username'],
                    email=cfg['email'],
                    role=cfg['role'],
                    is_superuser=cfg['is_superuser'],
                    is_staff=cfg['is_staff'],
                    is_verified=cfg['is_verified'],
                    is_active=True,
                )
                self.stdout.write(f"Created demo user: {cfg['username']}")
            else:
                user.role = cfg['role']
                user.is_superuser = cfg['is_superuser']
                user.is_staff = cfg['is_staff']
                user.is_verified = cfg['is_verified']
                user.is_active = True
                self.stdout.write(f"Updated demo user: {cfg['username']}")

            # Explicitly set password to ensure hash matches team@7
            user.set_password(cfg['password'])
            user.save()

        # Step 3: Ensure Emergency Pool singleton exists
        if not EmergencyPool.objects.exists():
            EmergencyPool.objects.create(
                current_balance=Decimal("250000.00"),
                total_received=Decimal("500000.00"),
                total_disbursed=Decimal("250000.00"),
                max_capacity=Decimal("2000000.00"),
            )
            self.stdout.write(self.style.SUCCESS("Initialized default Emergency Pool"))

        # Step 4: Ensure hospitaladmin has an approved hospital
        h_admin = User.objects.filter(username='hospitaladmin').first()
        if h_admin and not Hospital.objects.filter(user=h_admin).exists():
            Hospital.objects.create(
                user=h_admin,
                name="Apollo Multi-Speciality Hospital",
                registration_number="REG-APOLLO-98712",
                address="Plot 14, Greams Road, Thousand Lights, Chennai, TN",
                contact_email="apollo@medaid.org",
                contact_phone="+91 44 2829 0200",
                verified=True,
                verification_status="VERIFIED",
            )
            self.stdout.write(self.style.SUCCESS("Created verified hospital for hospitaladmin"))

        self.stdout.write(self.style.SUCCESS("All demo credentials & data seeding completed successfully!"))
