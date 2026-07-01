from django.db.models.signals import post_save
from django.dispatch import receiver
from .models import EmergencyRequest
from pool.services import run_autonomous_allocation

@receiver(post_save, sender=EmergencyRequest)
def trigger_allocation_on_approval(sender, instance, created, **kwargs):
    """
    Triggers the autonomous fund allocator whenever a case is approved.
    """
    # Only run if status changed to APPROVED
    if instance.status == "APPROVED":
        # Using a small delay or background task is better, but for this demo 
        # we run it directly while ensuring we don't cause infinite recursion.
        # The allocator uses .update() or careful .save() which we need to be wary of.
        # But here run_autonomous_allocation calls disburse_funds_to_hospital 
        # which sets status to FUNDED (not APPROVED), so it won't re-trigger this block.
        print(f"SIGNAL: Emergency {instance.id} approved. Running Allocator...")
        run_autonomous_allocation()
