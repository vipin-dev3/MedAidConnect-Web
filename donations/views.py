from decimal import Decimal
from django.db.models import Sum, Count
from django.db.models.functions import TruncMonth
from rest_framework import viewsets, status
from rest_framework.permissions import IsAuthenticated
from rest_framework.views import APIView
from rest_framework.response import Response
from drf_spectacular.utils import extend_schema
from .models import Donation, PendingDonation
from .serializers import DonationSerializer, CreateOrderSerializer, DonationHistorySerializer
from .services import create_order, verify_signature
from accounts.permissions import IsDonor, IsSuperAdmin
from emergency.models import EmergencyRequest
import logging

logger = logging.getLogger(__name__)

class DonationViewSet(viewsets.ModelViewSet):
    queryset = Donation.objects.all().order_by("-created_at")
    serializer_class = DonationSerializer
    def get_permissions(self):
        if self.request.method == "POST":
            return [IsDonor()]
        return [IsAuthenticated()]

class CreateOrderView(APIView):
    permission_classes = [IsAuthenticated, IsDonor]
    @extend_schema(request=CreateOrderSerializer)
    def post(self, request):
        logger.info(f"CREATE ORDER REQUEST DATA => {request.data}")
        serializer = CreateOrderSerializer(data=request.data)
        if not serializer.is_valid():
            logger.error(f"SERIALIZER ERRORS => {serializer.errors}")
            return Response(serializer.errors, status=status.HTTP_400_BAD_REQUEST)

        amount = serializer.validated_data["amount"]
        emergency_id = serializer.validated_data["emergency_id"]

        try:
            emergency = EmergencyRequest.objects.get(id=emergency_id)
            order = create_order(amount)
            
            PendingDonation.objects.create(
                donor=request.user,
                emergency=emergency,
                amount=amount,
                razorpay_order_id=order["id"],
            )
            return Response(order)
        except EmergencyRequest.DoesNotExist:
            return Response({"error": f"Emergency case {emergency_id} not found"}, status=status.HTTP_404_NOT_FOUND)
        except Exception as e:
            logger.exception("Razorpay Order Creation Failed")
            return Response({"error": f"Razorpay Order Error: {str(e)}"}, status=status.HTTP_400_BAD_REQUEST)

class VerifyPaymentView(APIView):
    permission_classes = [IsAuthenticated, IsDonor]
    def post(self, request):
        try:
            order_id = request.data.get("razorpay_order_id")
            payment_id = request.data.get("razorpay_payment_id")
            signature = request.data.get("razorpay_signature")
            
            if not all([order_id, payment_id, signature]):
                return Response({"error": "Missing payment details"}, status=status.HTTP_400_BAD_REQUEST)

            verify_signature(order_id, payment_id, signature)
            pending = PendingDonation.objects.get(razorpay_order_id=order_id, donor=request.user)
            
            donation = Donation.objects.create(
                donor=request.user,
                emergency=pending.emergency,
                amount=pending.amount,
                payment_status=Donation.PaymentStatus.SUCCESS,
                transaction_id=payment_id,
                payment_gateway="RAZORPAY",
                razorpay_order_id=order_id,
                razorpay_payment_id=payment_id,
                razorpay_signature=signature,
            )
            
            emergency = pending.emergency
            emergency.amount_raised += pending.amount
            emergency.save()
            pending.delete()
            return Response({"status": "verified", "donation_id": str(donation.id)}, status=status.HTTP_200_OK)
        except Exception as e:
            return Response({"status": "failed", "error": str(e)}, status=status.HTTP_400_BAD_REQUEST)

class AdminDonationListView(APIView):
    permission_classes = [IsSuperAdmin]
    def get(self, request):
        donations = Donation.objects.all().order_by("-created_at")
        serializer = DonationHistorySerializer(donations, many=True)
        return Response(serializer.data)

class AdminRevenueStatsView(APIView):
    permission_classes = [IsSuperAdmin]
    def get(self, request):
        total_revenue = Donation.objects.filter(payment_status="SUCCESS").aggregate(total=Sum("amount"))["total"] or 0
        monthly = Donation.objects.filter(payment_status="SUCCESS").annotate(month=TruncMonth("created_at")).values("month").annotate(total=Sum("amount")).order_by("month")
        daily_data = []
        for row in monthly:
            daily_data.append({"day": row["month"].strftime("%b"), "value": float(row["total"])})
        return Response({"total_revenue": float(total_revenue), "revenue_trend": "+0%", "daily_data": daily_data})

class MyDonationStatsView(APIView):
    permission_classes = [IsAuthenticated, IsDonor]
    def get(self, request):
        donations = Donation.objects.filter(donor=request.user, payment_status=Donation.PaymentStatus.SUCCESS)
        total_donated = donations.aggregate(total=Sum("amount"))["total"] or 0
        patients_supported = donations.values("emergency").distinct().count()
        hospitals_supported = donations.values("emergency__hospital").distinct().count()
        return Response({
            "total_donated": float(total_donated),
            "patients_supported": patients_supported,
            "hospitals_supported": hospitals_supported,
            "successful_donations": donations.count(),
        })

class MyDonationHistoryView(APIView):
    permission_classes = [IsAuthenticated, IsDonor]
    def get(self, request):
        donations = Donation.objects.filter(donor=request.user).select_related("emergency", "emergency__hospital").order_by("-created_at")
        serializer = DonationHistorySerializer(donations, many=True)
        return Response(serializer.data)

class MonthlyDonationChartView(APIView):
    permission_classes = [IsAuthenticated, IsDonor]
    def get(self, request):
        monthly = Donation.objects.filter(donor=request.user, payment_status=Donation.PaymentStatus.SUCCESS).annotate(month=TruncMonth("created_at")).values("month").annotate(total=Sum("amount")).order_by("month")
        chart = []
        for row in monthly:
            chart.append({"month": row["month"].strftime("%b %Y"), "amount": row["total"]})
        return Response(chart)

class DonorBadgeView(APIView):
    permission_classes = [IsAuthenticated, IsDonor]
    def get(self, request):
        total = float(Donation.objects.filter(donor=request.user, payment_status=Donation.PaymentStatus.SUCCESS).aggregate(total=Sum("amount"))["total"] or 0)
        badge = "Bronze"
        if total >= 100000: badge = "Platinum"
        elif total >= 50000: badge = "Gold"
        elif total >= 10000: badge = "Silver"
        return Response({"badge": badge, "total_donated": total})
