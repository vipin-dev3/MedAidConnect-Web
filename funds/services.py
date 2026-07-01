from django.db import transaction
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
        pool = EmergencyPool.objects.first()
        if not pool or pool.current_balance < amount_val:
            return None, "Insufficient pool balance"

        # 1. Update Pool
        pool.current_balance -= amount_val
        pool.total_released += amount_val
        pool.save()

        # 2. Update Emergency Progress
        # We treat pool disbursement as an automatic contribution to the case goal
        emergency.amount_raised += amount_val
        if emergency.amount_raised >= emergency.amount_needed:
            emergency.status = "FUNDED"
        emergency.save()

        # 3. Record on Blockchain (Immutable Outflow)
        blockchain = BlockchainService()
        tx_hash = blockchain.record_disbursement_on_blockchain(
            emergency_id=str(emergency.id),
            hospital_name=emergency.hospital.name,
            amount=float(amount_val) # Convert to float for web3 JSON serialization
        )

        # 4. Create Release Record
        release = FundRelease.objects.create(
            emergency=emergency,
            amount=amount_val,
            released_by=released_by,
            blockchain_hash=tx_hash
        )
        
        return release, None
