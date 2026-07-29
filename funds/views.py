from rest_framework.views import APIView
from rest_framework.response import Response
from rest_framework.permissions import IsAuthenticated, AllowAny
from rest_framework import status
from .models import FundRelease
from pool.models import EmergencyPool, PoolAllocation
from emergency.models import EmergencyRequest
from donations.models import EmergencyDonation
from accounts.permissions import IsSuperAdmin, IsHospitalAdmin
from django.db.models import Sum
from .services import disburse_funds_to_hospital

class PlatformTransparencyStatsView(APIView):
    permission_classes = [AllowAny]

    def get(self, request):
        total_disbursed = FundRelease.objects.aggregate(total=Sum("amount"))["total"] or 0
        total_allocated = PoolAllocation.objects.aggregate(total=Sum("amount"))["total"] or 0
        
        latest_releases = FundRelease.objects.all().order_by("-created_at")[:5]
        latest_allocations = PoolAllocation.objects.all().order_by("-created_at")[:5]
        
        ledger_data = []
        
        # 1. Add final payouts
        for r in latest_releases:
            ledger_data.append({
                "patient": r.emergency.patient_name,
                "hospital": r.emergency.hospital.name,
                "amount": float(r.amount),
                "date": r.created_at.strftime("%d %b %Y"),
                "type": "PAYOUT",
                "blockchain_hash": r.blockchain_hash
            })
            
        # 2. Add pool allocations
        for a in latest_allocations:
            ledger_data.append({
                "patient": a.emergency.patient_name,
                "hospital": a.hospital.name,
                "amount": float(a.amount),
                "date": a.created_at.strftime("%d %b %Y"),
                "type": "ALLOCATION",
                "blockchain_hash": a.blockchain_hash
            })

        # Sort combined ledger by date (approximation by latest first)
        return Response({
            "total_disbursed": float(total_disbursed + total_allocated),
            "utilization_ledger": ledger_data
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
            emergency = EmergencyRequest.objects.get(id=emergency_id)
            release, error = disburse_funds_to_hospital(
                emergency=emergency,
                amount=amount,
                released_by=request.user
            )

            if error:
                return Response({"error": error}, status=status.HTTP_400_BAD_REQUEST)

            return Response({
                "status": "success",
                "release_id": str(release.id),
                "blockchain_hash": release.blockchain_hash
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
        Includes Pool Fund Releases, Manual Pool Allocations, and Direct Emergency Donations.
        """
        hospital = request.user.hospital
        
        # 1. Get Pool Fund Releases (Final payouts)
        releases = FundRelease.objects.filter(hospital=hospital, status="SUCCESS").order_by("-created_at")
        
        # 2. Get Direct Case Donations
        direct_donations = EmergencyDonation.objects.filter(hospital=hospital, status="SUCCESS").order_by("-created_at")

        # 3. Get Pool Allocations (Committed from global pool)
        allocations = PoolAllocation.objects.filter(hospital=hospital, status="SUCCESS").order_by("-created_at")
        
        data = []
        
        # Add Releases to data
        for p in releases:
            data.append({
                "id": f"REL_{str(p.id)[:8]}",
                "patient": p.emergency.patient_name,
                "amount": float(p.amount),
                "date": p.created_at.strftime("%d %b %Y"),
                "blockchain_hash": p.blockchain_hash,
                "type": "POOL_RELEASE"
            })
            
        # Add Direct Donations to data
        for d in direct_donations:
            data.append({
                "id": f"DIR_{str(d.id)[:8]}",
                "patient": d.emergency.patient_name,
                "amount": float(d.amount),
                "date": d.created_at.strftime("%d %b %Y"),
                "blockchain_hash": d.blockchain_hash,
                "type": "DIRECT_DONATION"
            })

        # Add Allocations to data
        for a in allocations:
            data.append({
                "id": f"ALC_{str(a.id)[:8]}",
                "patient": a.emergency.patient_name,
                "amount": float(a.amount),
                "date": a.created_at.strftime("%d %b %Y"),
                "blockchain_hash": a.blockchain_hash,
                "type": "POOL_ALLOCATION"
            })
            
        return Response(data)
