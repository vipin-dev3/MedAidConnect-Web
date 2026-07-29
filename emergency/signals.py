from django.db.models.signals import post_save
from django.dispatch import receiver
from .models import EmergencyRequest

# Autonomous allocation on approval disabled for manual testing control.
