from decimal import Decimal
from django.db.models import Sum, Count
from django.db.models.functions import TruncMonth

from .serializers import DonorStatsSerializer
from rest_framework import viewsets

from rest_framework.permissions import (
    IsAuthenticated
)

from rest_framework.views import APIView

from rest_framework.response import Response

from rest_framework import status

from drf_spectacular.utils import (
    extend_schema
)

from .models import Donation, PendingDonation

from .serializers import (
    DonationSerializer,
    CreateOrderSerializer
)

from .services import (
    create_order,
    verify_signature
)

from accounts.permissions import (
    IsDonor
)

from emergency.models import (
    EmergencyRequest
)



class DonationViewSet(
    viewsets.ModelViewSet
):

    queryset = Donation.objects.all()

    serializer_class = DonationSerializer

    def get_permissions(self):

        if self.request.method == "POST":

            return [
                IsDonor()
            ]

        return [
            IsAuthenticated()
        ]


class CreateOrderView(APIView):

    permission_classes = [
        IsAuthenticated,
        IsDonor
    ]

    @extend_schema(
        request=CreateOrderSerializer
    )
    def post(self, request):

        serializer = CreateOrderSerializer(
            data=request.data
        )

        serializer.is_valid(
            raise_exception=True
        )

        amount = serializer.validated_data["amount"]
        emergency_id = serializer.validated_data["emergency_id"]

        order = create_order(amount)

        emergency = EmergencyRequest.objects.get(
            id=emergency_id
        )

        PendingDonation.objects.create(
            donor=request.user,
            emergency=emergency,
            amount=amount,
            razorpay_order_id=order["id"],
        )

        return Response(order)


class VerifyPaymentView(APIView):

    permission_classes = [
        IsAuthenticated,
        IsDonor
    ]

    def post(self, request):

        try:

            order_id = request.data["razorpay_order_id"]
            payment_id = request.data["razorpay_payment_id"]
            signature = request.data["razorpay_signature"]

            verify_signature(
                order_id,
                payment_id,
                signature
            )

            pending = PendingDonation.objects.get(
                razorpay_order_id=order_id,
                donor=request.user
            )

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

            return Response(

                {

                    "status": "verified",

                    "donation_id": str(donation.id),

                    "amount": str(donation.amount),

                    "patient": emergency.patient_name,

                },

                status=status.HTTP_200_OK,

            )

        except PendingDonation.DoesNotExist:

            return Response(

                {

                    "status": "failed",

                    "error": "Pending donation not found."

                },

                status=status.HTTP_400_BAD_REQUEST,

            )

        except Exception as e:

            return Response(

                {

                    "status": "failed",

                    "error": str(e),

                },

                status=status.HTTP_400_BAD_REQUEST,

            )

# ============================================
# DONOR ANALYTICS
# ============================================

class MyDonationStatsView(APIView):

    permission_classes = [
        IsAuthenticated,
        IsDonor,
    ]

    def get(self, request):

        donations = Donation.objects.filter(
            donor=request.user,
            payment_status=Donation.PaymentStatus.SUCCESS
        )

        total_donated = (
                donations.aggregate(
                    total=Sum("amount")
                )["total"] or 0
        )

        patients_supported = (
            donations.values(
                "emergency"
            ).distinct().count()
        )

        hospitals_supported = (
            donations.values(
                "emergency__hospital"
            ).distinct().count()
        )

        total_donations = donations.count()

        return Response({

            "total_donated": float(total_donated),

            "patients_supported": patients_supported,

            "hospitals_supported": hospitals_supported,

            "successful_donations": total_donations,

        })


# ============================================

class MyDonationHistoryView(APIView):

    permission_classes = [
        IsAuthenticated,
        IsDonor,
    ]

    def get(self, request):

        donations = (
            Donation.objects.filter(
                donor=request.user,
                payment_status=Donation.PaymentStatus.SUCCESS,
            )
            .select_related("emergency", "emergency__hospital")
            .order_by("-created_at")
        )

        history = []

        for donation in donations:

            history.append({

                "id": str(donation.id),

                "patient_name": donation.emergency.patient_name,

                "disease": donation.emergency.disease,

                "hospital": donation.emergency.hospital.name,

                "amount": float(donation.amount),

                "payment_status": donation.payment_status,

                "blockchain_transaction_hash": donation.blockchain_transaction_hash,

                "created_at": donation.created_at,

            })

        return Response(history)
#============================================

class MonthlyDonationChartView(APIView):

    permission_classes = [
        IsAuthenticated,
        IsDonor,
    ]

    def get(self, request):

        monthly = (

            Donation.objects.filter(

                donor=request.user,

                payment_status=Donation.PaymentStatus.SUCCESS

            )

            .annotate(

                month=TruncMonth("created_at")

            )

            .values("month")

            .annotate(

                total=Sum("amount")

            )

            .order_by("month")

        )

        chart = []

        for row in monthly:

            chart.append({

                "month": row["month"].strftime("%b %Y"),

                "amount": row["total"],

            })

        return Response(chart)


# ============================================

class DonorBadgeView(APIView):

    permission_classes = [
        IsAuthenticated,
        IsDonor,
    ]

    def get(self, request):

        total = (

                Donation.objects.filter(

                    donor=request.user,

                    payment_status=Donation.PaymentStatus.SUCCESS

                )

                .aggregate(

                    total=Sum("amount")

                )["total"] or 0

        )

        total = float(total)

        if total >= 100000:

            badge = "Platinum"

        elif total >= 50000:

            badge = "Gold"

        elif total >= 10000:

            badge = "Silver"

        else:

            badge = "Bronze"

        return Response({

            "badge": badge,

            "total_donated": total,

        })
