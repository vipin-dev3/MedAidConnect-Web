from rest_framework.views import APIView
from rest_framework.response import Response
from rest_framework.permissions import IsAuthenticated
from rest_framework import status
from .models import FundRelease
from pool.models import EmergencyPool
from emergency.models import EmergencyRequest
from accounts.permissions import IsSuperAdmin, IsHospitalAdmin
from blockchain.services import BlockchainService
from django.db import transaction
from django.db.models import Sum

class PlatformTransparencyStatsView(APIView):
    permission_classes = [IsAuthenticated]

    def get(self, request):
        total_disbursed = FundRelease.objects.aggregate(total=Sum("amount"))["total"] or 0
        latest_releases = FundRelease.objects.all().order_by("-created_at")[:10]
        
        releases_data = []
        for r in latest_releases:
            releases_data.append({
                "patient": r.emergency.patient_name,
                "hospital": r.emergency.hospital.name,
                "amount": float(r.amount),
                "date": r.created_at.strftime("%d %b %Y"),
                "blockchain_hash": r.blockchain_hash
            })

        return Response({
            "total_disbursed": float(total_disbursed),
            "utilization_ledger": releases_data
        })

class AdminDisbursementView(APIView):
    permission_classes = [IsAuthenticated, IsSuperAdmin]

    def post(self, request):
        """
        Releases funds from the global Emergency Pool directly to a hospital.
        """
        emergency_id = request.data.get("emergency_id")
        amount = request.data.get("amount")

        if not emergency_id or not amount:
            return Response({"error": "Missing emergency_id or amount"}, status=status.HTTP_400_BAD_REQUEST)

        try:
            with transaction.atomic():
                emergency = EmergencyRequest.objects.get(id=emergency_id)
                pool = EmergencyPool.objects.first()
                amount_decimal = float(amount)

                if pool.current_balance < amount_decimal:
                    return Response({"error": "Insufficient pool balance"}, status=status.HTTP_400_BAD_REQUEST)

                # 1. Update Pool
                pool.current_balance -= amount_decimal
                pool.total_released += amount_decimal
                pool.save()

                # 2. Record on Blockchain (Immutable Outflow)
                blockchain = BlockchainService()
                tx_hash = blockchain.record_disbursement_on_blockchain(
                    emergency_id=str(emergency.id),
                    hospital_name=emergency.hospital.name,
                    amount=amount_decimal
                )

                # 3. Create Release Record
                release = FundRelease.objects.create(
                    emergency=emergency,
                    amount=amount_decimal,
                    released_by=request.user,
                    blockchain_hash=tx_hash
                )

                return Response({
                    "status": "success",
                    "release_id": str(release.id),
                    "blockchain_hash": tx_hash
                })

        except EmergencyRequest.DoesNotExist:
            return Response({"error": "Emergency not found"}, status=status.HTTP_404_NOT_FOUND)
        except Exception as e:
            return Response({"error": str(e)}, status=status.HTTP_400_BAD_REQUEST)

class HospitalPaymentsHubView(APIView):
    permission_classes = [IsAuthenticated, IsHospitalAdmin]

    def get(self, request):
        """
        Returns all funds received by the authenticated hospital institution.
        """
        hospital = request.user.hospital
        payments = FundRelease.objects.filter(emergency__hospital=hospital).order_by("-created_at")
        
        data = []
        for p in payments:
            data.append({
                "id": str(p.id),
                "patient": p.emergency.patient_name,
                "amount": float(p.amount),
                "date": p.created_at.strftime("%d %b %Y"),
                "blockchain_hash": p.blockchain_hash
            })
        return Response(data)
