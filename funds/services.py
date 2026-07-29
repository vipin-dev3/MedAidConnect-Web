from django.db import transaction
from django.utils import timezone
from decimal import Decimal
from .models import FundRelease
from pool.models import EmergencyPool
from blockchain.services import BlockchainService

def disburse_funds_to_hospital(emergency, amount, released_by=None):
    """
    Shared service to handle fund outflow from the global pool to a hospital.
    Used by both Manual Admin action and Autonomous Allocator.
    """
    # Ensure amount is a Decimal for arithmetic consistency with model fields
    amount_val = Decimal(str(amount))
    
    with transaction.atomic():
        pool = EmergencyPool.objects.select_for_update().first()
        if not pool or pool.current_balance < amount_val:
            return None, "Insufficient pool balance"

        emergency = type(emergency).objects.select_for_update().select_related(
            "hospital"
        ).get(id=emergency.id)

        hospital = emergency.hospital
        if not hospital.verified:
            return None, "Hospital is not verified"

        if not hasattr(hospital, "bank_account") or not hospital.bank_account.verified:
            return None, "Hospital bank account is not verified"

        unreleased_amount = emergency.amount_needed - emergency.amount_released
        if unreleased_amount <= 0:
            return None, "Emergency is already fully released"

        if amount_val > unreleased_amount:
            amount_val = unreleased_amount

        # 1. Update Pool
        pool.current_balance -= amount_val
        pool.total_disbursed += amount_val
        pool.save()

        # 2. Update Emergency Progress
        emergency.amount_released += amount_val
        emergency.amount_pool += amount_val # Funds from pool contribute to amount_pool
        
        # Total raised is the sum of direct donor contributions and pool allocations
        emergency.amount_raised = emergency.amount_direct + emergency.amount_pool
        
        if emergency.amount_released >= emergency.amount_needed:
            emergency.status = "FUNDED"
            emergency.amount_raised = emergency.amount_needed
            emergency.funded_at = timezone.now()
        emergency.save(update_fields=[
            "amount_released",
            "amount_pool",
            "amount_raised",
            "status",
            "funded_at",
            "updated_at",
        ])

        # 3. Record on Blockchain (Immutable Outflow)
        blockchain = BlockchainService()
        tx_hash = blockchain.record_disbursement_on_blockchain(
            emergency_id=str(emergency.id),
            hospital_name=emergency.hospital.name,
            amount=float(amount_val) # Convert to float for web3 JSON serialization
        )

        # 4. Create Release Record
        bank = hospital.bank_account
        release = FundRelease.objects.create(
            emergency=emergency,
            hospital=hospital,
            amount=amount_val,
            released_by=released_by,
            status="SUCCESS",
            payout_reference=f"internal_pool_release_{emergency.id}",
            bank_account_snapshot={
                "account_holder_name": bank.account_holder_name,
                "bank_name": bank.bank_name,
                "masked_account_number": bank.masked_account_number(),
                "ifsc_code": bank.ifsc_code,
                "upi_id": bank.upi_id,
            },
            blockchain_hash=tx_hash
        )
        
        return release, None
