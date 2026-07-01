from django.db.models.signals import post_save
from django.dispatch import receiver
from .models import Donation
from pool.models import EmergencyPool
from blockchain.services import BlockchainService
from pool.services import run_autonomous_allocation

@receiver(post_save, sender=Donation)
def update_pool(sender, instance, created, **kwargs):
    """
    Signal to handle post-payment processing:
    1. Update the central Emergency Pool balance.
    2. Record the donation on the Blockchain (Immutable Ledger).
    3. Auto-Complete Emergency if fully funded.
    4. TRIGGER AUTONOMOUS ALLOCATION: Check if new pool money can fund pending cases.
    """
    
    # 1. Update Pool Balance (Atomic check using 'added_to_pool' field)
    if (
        instance.payment_status == "SUCCESS" and 
        not instance.added_to_pool
    ):
        pool = EmergencyPool.objects.first()
        if pool:
            pool.current_balance += instance.amount
            pool.total_donations += instance.amount
            pool.save()
            
            # Mark as added to prevent double-counting on next save
            Donation.objects.filter(id=instance.id).update(added_to_pool=True)
            
            # TRIGGER ALLOCATOR: New funds are available!
            print("SIGNAL: Pool updated with new donation. Running Allocator...")
            run_autonomous_allocation()

    # 2. Phase 11: Auto-Complete Emergency if fully funded
    if instance.payment_status == "SUCCESS":
        emergency = instance.emergency
        emergency.refresh_from_db()
        
        if emergency.amount_raised >= emergency.amount_needed:
            if emergency.status != "FUNDED":
                emergency.status = "FUNDED"
                emergency.save()

    # 3. Phase 15: Record on Immutable Blockchain Ledger
    if (
        instance.payment_status == "SUCCESS" and 
        not instance.blockchain_transaction_hash
    ):
        try:
            blockchain_service = BlockchainService()
            tx_hash = blockchain_service.record_donation_on_blockchain(
                donation_id=str(instance.id),
                donor_name=instance.donor.username,
                hospital_name=instance.emergency.hospital.name,
                amount=int(instance.amount),
                emergency_id=str(instance.emergency.id)
            )

            if tx_hash:
                Donation.objects.filter(id=instance.id).update(
                    blockchain_transaction_hash=tx_hash
                )
        except Exception as e:
            print(f"Blockchain recording failed: {e}")
