from decimal import Decimal
from django.db import transaction
from django.utils import timezone
from rest_framework.views import APIView
from rest_framework.response import Response
from rest_framework.permissions import IsAuthenticated, AllowAny
from .models import EmergencyPool, PoolAllocation
from emergency.models import EmergencyRequest
from accounts.permissions import IsSuperAdmin
from blockchain.services import BlockchainService
from notifications.services import send_notification

class PoolStatusView(APIView):
    permission_classes = [AllowAny]

    def get(self, request):
        pool = EmergencyPool.objects.first()
        if not pool:
            pool = EmergencyPool.objects.create(
                current_balance=0,
                total_received=0,
                total_disbursed=0,
                max_capacity=2000000,
            )
        
        return Response({
            "current_balance": pool.current_balance,
            "total_received": pool.total_received,
            "total_disbursed": pool.total_disbursed,
            "max_capacity": pool.max_capacity,
            "fill_percentage": round(pool.fill_percentage(), 2)
        })

class AllocatePoolFundsView(APIView):
    permission_classes = [IsAuthenticated, IsSuperAdmin]

    def post(self, request):
        emergency_id = request.data.get("emergency_id")
        amount = request.data.get("amount")

        if not all([emergency_id, amount]):
            return Response({"error": "Missing data"}, status=400)

        try:
            amount = Decimal(str(amount))
            with transaction.atomic():
                # 1. System checks: Pool >= Requested Amount ?
                pool = EmergencyPool.objects.select_for_update().first()
                if not pool or pool.current_balance < amount:
                    return Response({"error": "Insufficient pool balance"}, status=400)

                emergency = EmergencyRequest.objects.select_for_update().get(id=emergency_id)
                
                # 2. Pool Balance Update
                pool.current_balance -= amount
                pool.total_disbursed += amount
                pool.save()

                # 3. Emergency Raised Update
                emergency.amount_pool += amount
                emergency.amount_raised = emergency.amount_direct + emergency.amount_pool
                
                if emergency.amount_raised >= emergency.amount_needed:
                    emergency.status = EmergencyRequest.Status.FUNDED
                    emergency.funded_at = timezone.now()
                emergency.save()

                # 4. Record Allocation Entry
                allocation = PoolAllocation.objects.create(
                    emergency=emergency,
                    hospital=emergency.hospital,
                    approved_by=request.user,
                    amount=amount
                )

                # 5. Hospital notified
                send_notification(
                    user=emergency.hospital.user,
                    title="Pool Funds Allocated",
                    message=f"₹{amount} has been allocated to patient {emergency.patient_name} from the Emergency Pool."
                )

                # 6. Blockchain transaction recorded
                blockchain_service = BlockchainService()
                tx_hash = blockchain_service.record_pool_allocation(
                    allocation_id=str(allocation.id),
                    hospital_name=emergency.hospital.name,
                    emergency_id=str(emergency.id),
                    emergency_title=emergency.patient_name,
                    amount=amount,
                    approved_by=request.user.username
                )
                allocation.blockchain_hash = tx_hash
                allocation.save()

            return Response({"status": "allocated", "tx_hash": tx_hash})
        except Exception as e:
            return Response({"error": str(e)}, status=400)
