from django.db.models.signals import post_save
from django.dispatch import receiver

from blockchain.services import BlockchainService
from .models import Donation


@receiver(post_save, sender=Donation)
def record_donation_ledger(sender, instance, created, **kwargs):
    if (
        instance.payment_status != Donation.PaymentStatus.SUCCESS
        or instance.blockchain_transaction_hash
    ):
        return

    try:
        blockchain_service = BlockchainService()
        tx_hash = blockchain_service.record_donation_on_blockchain(
            donation_id=str(instance.id),
            donor_name=instance.donor.username,
            hospital_name=instance.emergency.hospital.name,
            amount=int(instance.amount),
            emergency_id=str(instance.emergency.id),
        )

        if tx_hash:
            Donation.objects.filter(id=instance.id).update(
                blockchain_transaction_hash=tx_hash
            )
    except Exception as exc:
        print(f"Blockchain recording failed: {exc}")
