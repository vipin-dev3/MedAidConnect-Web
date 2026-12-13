from decimal import Decimal
from django.conf import settings
from django.db import transaction
from django.db.models import Sum
from django.utils import timezone
from rest_framework import viewsets, status
from rest_framework.permissions import IsAuthenticated
from rest_framework.views import APIView
from rest_framework.response import Response
from drf_spectacular.utils import extend_schema
from .models import PoolDonation, EmergencyDonation, PendingDonation
from .serializers import PoolDonationSerializer, EmergencyDonationSerializer, CreateOrderSerializer
from .services import create_order, verify_signature
from accounts.permissions import IsDonor, IsSuperAdmin
from accounts.models import User
from emergency.models import EmergencyRequest
from pool.models import EmergencyPool
from blockchain.services import BlockchainService
import logging

logger = logging.getLogger(__name__)

class PoolDonationViewSet(viewsets.ReadOnlyModelViewSet):
    queryset = PoolDonation.objects.all().order_by("-created_at")
    serializer_class = PoolDonationSerializer
    permission_classes = [IsAuthenticated]

class EmergencyDonationViewSet(viewsets.ReadOnlyModelViewSet):
    queryset = EmergencyDonation.objects.all().order_by("-created_at")
    serializer_class = EmergencyDonationSerializer
    permission_classes = [IsAuthenticated]

class CreateOrderView(APIView):
    permission_classes = [IsAuthenticated, IsDonor]
    @extend_schema(request=CreateOrderSerializer)
    def post(self, request):
        serializer = CreateOrderSerializer(data=request.data)
        if not serializer.is_valid():
            return Response(serializer.errors, status=status.HTTP_400_BAD_REQUEST)
        amount = serializer.validated_data["amount"]
        emergency_id = serializer.validated_data.get("emergency_id")
        try:
            if emergency_id:
                emergency = EmergencyRequest.objects.get(id=emergency_id)
                if emergency.status != EmergencyRequest.Status.APPROVED:
                    return Response({"error": "Case is not active."}, status=status.HTTP_400_BAD_REQUEST)
            else:
                emergency = None
            
            order = create_order(amount)
            
            # Record Pending Donation
            PendingDonation.objects.create(
                donor=request.user,
                emergency=emergency,
                amount=Decimal(str(amount)),
                razorpay_order_id=order["id"],
                status=PendingDonation.Status.PENDING
            )

            return Response({
                **order,
                "key_id": settings.RAZORPAY_KEY_ID,
            })
        except Exception as e:
            return Response({"error": str(e)}, status=status.HTTP_400_BAD_REQUEST)

class VerifyPaymentView(APIView):
    permission_classes = [IsAuthenticated, IsDonor]
    def post(self, request):
        order_id = request.data.get("razorpay_order_id")
        payment_id = request.data.get("razorpay_payment_id")
        signature = request.data.get("razorpay_signature")
        amount = request.data.get("amount")
        emergency_id = request.data.get("emergency_id")
        if not all([order_id, payment_id, signature, amount]):
            return Response({"error": "Missing data"}, status=status.HTTP_400_BAD_REQUEST)
        
        try:
            decimal_amount = Decimal(str(amount))
            donation_data = None

            # 1. Check if already verified
            pool_donation = PoolDonation.objects.filter(payment_id=payment_id).first()
            direct_donation = EmergencyDonation.objects.filter(payment_id=payment_id).select_related('emergency', 'hospital').first()

            if pool_donation or direct_donation:
                d = pool_donation or direct_donation
                if pool_donation:
                    donation_data = {
                        "id": str(d.id),
                        "patient_name": "Global Emergency Pool",
                        "disease": "General Platform Support",
                        "hospital": "MedAidConnect",
                        "amount": float(d.amount),
                        "payment_status": "SUCCESS",
                        "type": "POOL",
                        "blockchain_transaction_hash": d.blockchain_hash,
                        "created_at": d.created_at.isoformat()
                    }
                else:
                    donation_data = {
                        "id": str(d.id),
                        "patient_name": d.emergency.patient_name,
                        "disease": d.emergency.disease,
                        "hospital": d.hospital.name,
                        "amount": float(d.amount),
                        "payment_status": "SUCCESS",
                        "type": "EMERGENCY",
                        "blockchain_transaction_hash": d.blockchain_hash,
                        "created_at": d.created_at.isoformat()
                    }
                return Response({
                    "status": "Already Verified",
                    "type": "DIRECT" if direct_donation else "POOL",
                    "donation": donation_data
                })

            # 2. Verify signature
            verify_signature(order_id, payment_id, signature)
            
            # 3. Create records atomically
            with transaction.atomic():
                if emergency_id and str(emergency_id).strip():
                    emergency = EmergencyRequest.objects.select_for_update().get(id=emergency_id)
                    actual_donation = EmergencyDonation.objects.create(
                        donor=request.user, 
                        emergency=emergency, 
                        hospital=emergency.hospital, 
                        amount=decimal_amount, 
                        payment_id=payment_id
                    )
                    emergency.amount_direct += decimal_amount
                    emergency.amount_raised = emergency.amount_direct + emergency.amount_pool
                    emergency.save()
                    
                    donation_data = {
                        "id": str(actual_donation.id),
                        "patient_name": emergency.patient_name,
                        "disease": emergency.disease,
                        "hospital": emergency.hospital.name,
                        "amount": float(decimal_amount),
                        "payment_status": "SUCCESS",
                        "type": "EMERGENCY",
                        "blockchain_transaction_hash": None,
                        "created_at": actual_donation.created_at.isoformat()
                    }
                else:
                    actual_donation = PoolDonation.objects.create(
                        donor=request.user, 
                        amount=decimal_amount, 
                        payment_id=payment_id
                    )
                    pool = EmergencyPool.objects.select_for_update().first()
                    if not pool: pool = EmergencyPool.objects.create()
                    pool.current_balance += decimal_amount
                    pool.total_received += decimal_amount
                    pool.save()
                    
                    donation_data = {
                        "id": str(actual_donation.id),
                        "patient_name": "Global Emergency Pool",
                        "disease": "General Platform Support",
                        "hospital": "MedAidConnect",
                        "amount": float(decimal_amount),
                        "payment_status": "SUCCESS",
                        "type": "POOL",
                        "blockchain_transaction_hash": None,
                        "created_at": actual_donation.created_at.isoformat()
                    }
                
                # Update Pending record status AFTER successful donation creation
                PendingDonation.objects.filter(razorpay_order_id=order_id).update(
                    status=PendingDonation.Status.SUCCESS,
                    verified=True
                )
                    
            return Response({
                "status": "verified", 
                "type": "DIRECT" if (emergency_id and str(emergency_id).strip()) else "POOL",
                "donation": donation_data
            })
        except Exception as e:
            logger.exception("Error verifying donation payment")
            return Response({"error": str(e)}, status=status.HTTP_400_BAD_REQUEST)

class MyDonationStatsView(APIView):
    permission_classes = [IsAuthenticated]
    def get(self, request):
        pool_qs = PoolDonation.objects.filter(donor=request.user)
        emergency_qs = EmergencyDonation.objects.filter(donor=request.user)
        pool_total = pool_qs.aggregate(Sum('amount'))['amount__sum'] or 0
        direct_total = emergency_qs.aggregate(Sum('amount'))['amount__sum'] or 0
        return Response({
            "pool_donations": float(pool_total),
            "emergency_donations": float(direct_total),
            "total_donated": float(pool_total + direct_total),
            "lives_impacted": emergency_qs.values('emergency').distinct().count(),
            "hospitals_supported": emergency_qs.values('emergency__hospital').distinct().count(),
            "total_donations_count": pool_qs.count() + emergency_qs.count()
        })

class UnifiedDonationHistoryView(APIView):
    permission_classes = [IsAuthenticated]
    def get(self, request):
        pool_donations = PoolDonation.objects.filter(donor=request.user).order_by("-created_at")
        emergency_donations = EmergencyDonation.objects.filter(donor=request.user).select_related('emergency', 'emergency__hospital').order_by("-created_at")
        
        # Identify order IDs that are already successful to avoid showing them as 'Pending' duplicates
        successful_order_ids = PendingDonation.objects.filter(
            donor=request.user, 
            status=PendingDonation.Status.SUCCESS
        ).values_list('razorpay_order_id', flat=True)

        # Include ONLY Pending, Failed and Cancelled attempts that didn't result in a success record
        other_attempts = PendingDonation.objects.filter(
            donor=request.user
        ).exclude(
            razorpay_order_id__in=successful_order_ids
        ).order_by("-created_at")

        history = []
        for d in pool_donations:
            history.append({"id": str(d.id), "patient_name": "Global Emergency Pool", "disease": "General Platform Support", "hospital": "MedAidConnect", "amount": float(d.amount), "payment_status": "SUCCESS", "type": "POOL", "blockchain_transaction_hash": d.blockchain_hash, "created_at": d.created_at})
        for d in emergency_donations:
            history.append({"id": str(d.id), "patient_name": d.emergency.patient_name, "disease": d.emergency.disease, "hospital": d.hospital.name, "amount": float(d.amount), "payment_status": "SUCCESS", "type": "EMERGENCY", "blockchain_transaction_hash": d.blockchain_hash, "created_at": d.created_at})
        
        for f in other_attempts:
            name = f.emergency.patient_name if f.emergency else "Global Emergency Pool"
            hosp = f.emergency.hospital.name if f.emergency else "MedAidConnect"
            history.append({
                "id": str(f.id), 
                "patient_name": name, 
                "disease": "Payment Attempt", 
                "hospital": hosp, 
                "amount": float(f.amount), 
                "payment_status": f.status, 
                "type": "POOL" if not f.emergency else "EMERGENCY", 
                "blockchain_transaction_hash": None, 
                "created_at": f.created_at
            })

        history.sort(key=lambda x: x['created_at'], reverse=True)
        return Response(history)

class MonthlyDonationChartView(APIView):
    permission_classes = [IsAuthenticated]
    def get(self, request):
        from django.db.models.functions import ExtractMonth
        from django.utils import timezone
        import calendar

        current_year = timezone.now().year
        
        # Get data for current year
        pool_data = PoolDonation.objects.filter(
            donor=request.user, 
            status="SUCCESS",
            created_at__year=current_year
        ).annotate(month=ExtractMonth('created_at')).values('month').annotate(total=Sum('amount')).values('month', 'total')
        
        emergency_data = EmergencyDonation.objects.filter(
            donor=request.user, 
            status="SUCCESS",
            created_at__year=current_year
        ).annotate(month=ExtractMonth('created_at')).values('month').annotate(total=Sum('amount')).values('month', 'total')

        # Combine and format
        monthly_totals = {i: 0 for i in range(1, 13)}
        for d in pool_data:
            monthly_totals[d['month']] += float(d['total'])
        for d in emergency_data:
            monthly_totals[d['month']] += float(d['total'])

        response_data = []
        for month_idx, total in monthly_totals.items():
            if total > 0 or month_idx <= timezone.now().month:
                response_data.append({
                    "date": calendar.month_name[month_idx][:3],
                    "amount": total
                })

        return Response(response_data)

class DonorBadgesView(APIView):
    permission_classes = [IsAuthenticated]
    def get(self, request):
        # 1. Rank based on total amount
        pool_sum = PoolDonation.objects.filter(donor=request.user).aggregate(Sum('amount'))['amount__sum'] or 0
        direct_sum = EmergencyDonation.objects.filter(donor=request.user).aggregate(Sum('amount'))['amount__sum'] or 0
        total = float(pool_sum + direct_sum)
        
        badge = "Bronze"
        if total >= 50000: badge = "Platinum"
        elif total >= 10000: badge = "Gold"
        elif total >= 5000: badge = "Silver"

        # 2. Streak Calculation (Consecutive days of donation)
        pool_dates = set(PoolDonation.objects.filter(donor=request.user).values_list('created_at__date', flat=True))
        direct_dates = set(EmergencyDonation.objects.filter(donor=request.user).values_list('created_at__date', flat=True))
        all_dates = sorted(pool_dates.union(direct_dates), reverse=True)
        
        streak = 0
        if all_dates:
            from datetime import date, timedelta
            today = date.today()
            # If the user hasn't donated today or yesterday, streak is broken
            if all_dates[0] >= today - timedelta(days=1):
                streak = 1
                current = all_dates[0]
                for d in all_dates[1:]:
                    if d == current - timedelta(days=1):
                        streak += 1
                        current = d
                    else:
                        break
        
        return Response({
            "badge": badge,
            "total_contributed": total,
            "streak": streak
        })

class GlobalLeaderboardView(APIView):
    permission_classes = [IsAuthenticated]

    def get(self, request):
        # 1. Get all donors
        donors = User.objects.filter(role=User.Role.DONOR)
        
        leaderboard = []
        for donor in donors:
            pool_total = PoolDonation.objects.filter(donor=donor, status="SUCCESS").aggregate(Sum('amount'))['amount__sum'] or 0
            direct_total = EmergencyDonation.objects.filter(donor=donor, status="SUCCESS").aggregate(Sum('amount'))['amount__sum'] or 0
            total = float(pool_total + direct_total)
            
            if total > 0:
                # Rank logic consistent with DonorBadgesView
                badge = "Bronze"
                if total >= 50000: badge = "Platinum"
                elif total >= 10000: badge = "Gold"
                elif total >= 5000: badge = "Silver"

                leaderboard.append({
                    "username": donor.username,
                    "total_impact": total,
                    "rank": badge,
                    "is_me": donor == request.user
                })
        
        # 2. Sort by total impact descending
        leaderboard.sort(key=lambda x: x['total_impact'], reverse=True)
        
        return Response(leaderboard[:10])

class PaymentFailedView(APIView):
    permission_classes = [IsAuthenticated, IsDonor]

    def post(self, request):
        order_id = request.data.get("order_id")
        reason = request.data.get("reason", "Unknown failure")
        status_val = request.data.get("status", "FAILED")

        pending = PendingDonation.objects.filter(razorpay_order_id=order_id).first()
        if pending:
            pending.status = status_val
            pending.failure_reason = reason
            pending.save()
            logger.warning(f"Payment {status_val}: Order {order_id}, Reason: {reason}")
        
        return Response({"status": "recorded"})
