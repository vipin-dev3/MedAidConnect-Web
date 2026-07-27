from django.db.models.signals import post_save
from django.dispatch import receiver
from blockchain.services import BlockchainService
from notifications.services import send_notification
from .models import PoolDonation, EmergencyDonation

@receiver(post_save, sender=PoolDonation)
def record_pool_donation_on_blockchain(sender, instance, created, **kwargs):
    if instance.status != "SUCCESS" or instance.blockchain_hash:
        return

    # Real-time alert to Super Admins (optional, but good for demo)
    from accounts.models import User
    for admin in User.objects.filter(role="SUPER_ADMIN"):
        send_notification(
            user=admin,
            title="Pool Contribution! 💰",
            message=f"A donor has contributed ₹{instance.amount} to the Emergency Pool."
        )

    try:
        blockchain_service = BlockchainService()
        tx_hash = blockchain_service.record_pool_deposit(
            donation_id=str(instance.id),
            donor_name=instance.donor.username,
            amount=instance.amount
        )
        if tx_hash:
            PoolDonation.objects.filter(id=instance.id).update(blockchain_hash=tx_hash)
    except Exception as e:
        print(f"Pool Blockchain error: {e}")

@receiver(post_save, sender=EmergencyDonation)
def record_emergency_donation_on_blockchain(sender, instance, created, **kwargs):
    if instance.status != "SUCCESS" or instance.blockchain_hash:
        return

    # Real-time alert to Hospital Admin
    if hasattr(instance.hospital, 'user'):
        send_notification(
            user=instance.hospital.user,
            title="Donation Received! 🏥",
            message=f"₹{instance.amount} was donated to patient {instance.emergency.patient_name}."
        )

    try:
        blockchain_service = BlockchainService()
        tx_hash = blockchain_service.record_emergency_donation(
            donation_id=str(instance.id),
            donor_name=instance.donor.username,
            hospital_name=instance.hospital.name,
            emergency_id=str(instance.emergency.id),
            emergency_title=instance.emergency.patient_name,
            amount=instance.amount
        )
        if tx_hash:
            EmergencyDonation.objects.filter(id=instance.id).update(blockchain_hash=tx_hash)
    except Exception as e:
        print(f"Direct Blockchain error: {e}")
