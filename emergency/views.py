from decimal import Decimal
from django.contrib.auth import get_user_model
from rest_framework import viewsets, status
from rest_framework.decorators import action
from rest_framework.views import APIView
from rest_framework.response import Response
from rest_framework.permissions import IsAuthenticated, AllowAny
from django.utils import timezone
from .models import EmergencyRequest
from .serializers import EmergencyRequestSerializer
from accounts.permissions import IsHospitalAdmin, IsSuperAdmin, IsReviewAdmin
from rest_framework.exceptions import ValidationError
from donations.models import EmergencyDonation
from notifications.services import send_notification

from rest_framework.parsers import MultiPartParser, FormParser

class EmergencyRequestViewSet(viewsets.ModelViewSet):
    queryset = EmergencyRequest.objects.all().order_by("-created_at")
    serializer_class = EmergencyRequestSerializer

    def get_queryset(self):
        user = self.request.user
        if not user.is_authenticated:
            return EmergencyRequest.objects.filter(status="APPROVED")

        role = getattr(user, 'role', 'DONOR')
        queryset = EmergencyRequest.objects.all()

        if role == "HOSPITAL_ADMIN" and hasattr(user, 'hospital'):
            queryset = queryset.filter(hospital=user.hospital)
        elif role not in ["REVIEW_ADMIN", "SUPER_ADMIN"]:
            # For Donors and public: show approved AND funded (success stories)
            queryset = queryset.filter(status__in=["APPROVED", "FUNDED"])

        requested_status = self.request.query_params.get("status")
        if requested_status:
            # If status=APPROVED is requested, also include FUNDED cases as they are also verified
            if requested_status == "APPROVED":
                queryset = queryset.filter(status__in=["APPROVED", "FUNDED"])
            else:
                queryset = queryset.filter(status=requested_status)

        return queryset.order_by("-created_at")

    def perform_create(self, serializer):
        if not hasattr(self.request.user, "hospital"):
            raise ValidationError("Authenticated user does not have a linked hospital profile.")
        hospital = self.request.user.hospital
        if not hospital.verified:
            raise ValidationError("Hospital must be verified before creating emergencies.")
        serializer.save(hospital=hospital, status=EmergencyRequest.Status.PENDING)

    def get_permissions(self):
        if self.action in ["approve", "reject"]:
            return [(IsSuperAdmin | IsReviewAdmin)()]
        if self.request.method == "POST":
            return [IsHospitalAdmin()]
        if self.request.method in ["PATCH", "PUT"]:
            # Allow both hospital admin and review admins to update
            return [(IsHospitalAdmin | IsSuperAdmin | IsReviewAdmin)()]
        if self.request.method == "DELETE":
            return [(IsSuperAdmin | IsReviewAdmin)()]
        if self.request.method in ["GET", "HEAD", "OPTIONS"]:
            return [AllowAny()]
        return [IsAuthenticated()]

    @action(detail=True, methods=["post"])
    def approve(self, request, pk=None):
        emergency = self.get_object()

        # Admin Override Logic: Update fields if provided manually
        overrides = {
            "patient_name": request.data.get("patient_name"),
            "disease": request.data.get("disease"),
            "amount_needed": request.data.get("amount_needed"),
            "priority": request.data.get("priority"),
        }

        update_fields = ["status", "ai_verified", "verification_score", "review_required", "reviewed_by", "reviewed_at", "rejection_reason", "updated_at"]

        for field, value in overrides.items():
            if value is not None and value != "":
                if field == "amount_needed":
                    try:
                        setattr(emergency, field, Decimal(str(value)))
                    except Exception:
                        continue
                else:
                    setattr(emergency, field, value)
                if field not in update_fields:
                    update_fields.append(field)

        # Handle Doctor Override
        doctor_name = request.data.get("doctor_name")
        if doctor_name:
            # Try to find or create a doctor for this hospital
            from hospitals.models import Doctor
            doc = Doctor.objects.filter(doctor_name__icontains=doctor_name, hospital=emergency.hospital).first()
            if doc:
                emergency.doctor = doc
                if "doctor" not in update_fields:
                    update_fields.append("doctor")

        new_score = request.data.get("verification_score")
        if new_score is not None:
            try:
                emergency.verification_score = int(new_score)
            except Exception:
                pass

        emergency.status = EmergencyRequest.Status.APPROVED
        emergency.ai_verified = True # Once human approved, it is verified
        emergency.review_required = False
        emergency.reviewed_by = request.user
        emergency.reviewed_at = timezone.now()
        emergency.rejection_reason = ""

        emergency.save(update_fields=update_fields)

        # Record manual verification on blockchain
        try:
            from blockchain.services import BlockchainService
            import time
            blockchain = BlockchainService()
            blockchain.record_manual_verification(
                verification_id=f"MANUAL_{int(time.time())}",
                emergency_id=str(emergency.id),
                patient_name=emergency.patient_name,
                result="APPROVED",
                reviewer_name=request.user.username
            )
        except Exception:
            pass

        # Real-time alert to Hospital
        if hasattr(emergency.hospital, 'user'):
            send_notification(
                user=emergency.hospital.user,
                title="Case Approved! ✅",
                message=f"The emergency case for {emergency.patient_name} has been approved and is now public."
            )

        return Response(self.get_serializer(emergency).data)

    @action(detail=True, methods=["post"])
    def reject(self, request, pk=None):
        reason = request.data.get("reason", "")
        if not reason:
            return Response(
                {"error": "Rejection reason is required."},
                status=status.HTTP_400_BAD_REQUEST
            )

        emergency = self.get_object()
        emergency.status = EmergencyRequest.Status.REJECTED
        emergency.ai_verified = False
        emergency.review_required = False
        emergency.reviewed_by = request.user
        emergency.reviewed_at = timezone.now()
        emergency.rejection_reason = reason
        emergency.save(update_fields=[
            "status",
            "ai_verified",
            "review_required",
            "reviewed_by",
            "reviewed_at",
            "rejection_reason",
            "updated_at",
        ])

        # Record manual rejection on blockchain
        try:
            from blockchain.services import BlockchainService
            import time
            blockchain = BlockchainService()
            blockchain.record_manual_verification(
                verification_id=f"REJECT_{int(time.time())}",
                emergency_id=str(emergency.id),
                patient_name=emergency.patient_name,
                result="REJECTED",
                reviewer_name=request.user.username
            )
        except Exception:
            pass

        return Response(self.get_serializer(emergency).data)

class EmergencySettlementView(APIView):
    permission_classes = [IsAuthenticated, IsHospitalAdmin]
    parser_classes = [MultiPartParser, FormParser]

    def post(self, request, pk):
        """
        Hospital Admin marks treatment as complete and submits final financial status.
        Includes optional recovery photo and thank you note.
        """
        import logging
        logger = logging.getLogger(__name__)

        try:
            emergency = EmergencyRequest.objects.get(id=pk, hospital=request.user.hospital)
            summary = request.data.get("treatment_summary")
            thank_you = request.data.get("thank_you_note", "")
            recovery_img = request.FILES.get("recovery_image")

            # Robust extraction of extra_expenses
            raw_extra = request.data.get("extra_expenses", 0)
            try:
                extra = Decimal(str(raw_extra))
            except Exception:
                extra = Decimal("0.00")

            if not summary:
                return Response({"error": "Treatment summary is required."}, status=status.HTTP_400_BAD_REQUEST)

            emergency.treatment_summary = summary
            emergency.thank_you_note = thank_you
            if recovery_img:
                emergency.recovery_image = recovery_img
            emergency.extra_expenses = extra
            emergency.is_settled = True
            emergency.status = EmergencyRequest.Status.CLOSED
            emergency.save()

            logger.info(f"SETTLEMENT: Case {pk} settled by {request.user.username}")

            # Find all unique donors for this case
            User = get_user_model()
            donor_users = User.objects.filter(
                id__in=EmergencyDonation.objects.filter(
                    emergency=emergency,
                    status="SUCCESS"
                ).values_list('donor', flat=True).distinct()
            )

            # Send personalized impact messages with rich metadata
            try:
                recovery_image_url = request.build_absolute_uri(emergency.recovery_image.url) if emergency.recovery_image else None
            except Exception:
                recovery_image_url = None

            extra_payload = {
                "event_type": "RECOVERY_STORY",
                "patient_name": emergency.patient_name,
                "thank_you_note": thank_you,
                "recovery_image_url": recovery_image_url
            }

            for donor in donor_users:
                send_notification(
                    user=donor,
                    title="Treatment Complete! ❤️",
                    message=f"Success! The treatment for {emergency.patient_name} is now complete. Your donation helped save this life.",
                    extra_data=extra_payload
                )

            return Response({
                "status": "success",
                "message": f"Case for {emergency.patient_name} settled and donors notified with recovery story."
            })

        except EmergencyRequest.DoesNotExist:
            return Response({"error": "Emergency case not found or unauthorized."}, status=status.HTTP_404_NOT_FOUND)
        except Exception as e:
            return Response({"error": str(e)}, status=status.HTTP_400_BAD_REQUEST)
