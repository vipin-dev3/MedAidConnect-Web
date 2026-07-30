from rest_framework import viewsets
from rest_framework.decorators import action
from rest_framework.permissions import IsAuthenticated
from rest_framework.response import Response
from rest_framework import status
from .models import Hospital, Doctor
from .serializers import HospitalSerializer, DoctorSerializer
from accounts.permissions import IsHospitalAdmin, IsSuperAdmin

class HospitalViewSet(viewsets.ModelViewSet):
    queryset = Hospital.objects.all().order_by("-created_at")
    serializer_class = HospitalSerializer

    def get_queryset(self):
        user = self.request.user
        if not user.is_authenticated:
            return Hospital.objects.none()
        if getattr(user, "role", "") == "SUPER_ADMIN":
            return Hospital.objects.all().order_by("-created_at")
        if getattr(user, "role", "") == "HOSPITAL_ADMIN" and hasattr(user, "hospital"):
            return Hospital.objects.filter(id=user.hospital.id)
        return Hospital.objects.filter(verified=True).order_by("-created_at")

    def get_permissions(self):
        if self.action in ["approve", "reject"]:
            return [IsSuperAdmin()]
        if self.request.method in ["POST", "PATCH", "DELETE"]:
            return [IsSuperAdmin()]
        return [IsAuthenticated()]

    @action(detail=True, methods=["post"])
    def approve(self, request, pk=None):
        hospital = self.get_object()
        hospital.verified = True
        hospital.verification_status = "VERIFIED"
        hospital.rejection_reason = ""
        hospital.save(update_fields=["verified", "verification_status", "rejection_reason", "updated_at"])

        if hasattr(hospital, "bank_account"):
            hospital.bank_account.verified = True
            hospital.bank_account.verification_status = "VERIFIED"
            hospital.bank_account.save(update_fields=["verified", "verification_status", "updated_at"])

        hospital.user.is_verified = True
        hospital.user.save(update_fields=["is_verified"])

        return Response(self.get_serializer(hospital).data)

    @action(detail=True, methods=["post"])
    def reject(self, request, pk=None):
        hospital = self.get_object()
        reason = request.data.get("reason", "")
        hospital.verified = False
        hospital.verification_status = "REJECTED"
        hospital.rejection_reason = reason
        hospital.save(update_fields=["verified", "verification_status", "rejection_reason", "updated_at"])

        if hasattr(hospital, "bank_account"):
            hospital.bank_account.verified = False
            hospital.bank_account.verification_status = "REJECTED"
            hospital.bank_account.save(update_fields=["verified", "verification_status", "updated_at"])

        return Response(self.get_serializer(hospital).data, status=status.HTTP_200_OK)

    @action(detail=False, methods=["get"])
    def dashboard_stats(self, request):
        """
        Unified source of truth for hospital dashboard and profile financials.
        """
        if not hasattr(request.user, 'hospital'):
            return Response({"error": "No linked hospital profile"}, status=status.HTTP_400_BAD_REQUEST)
        
        hospital = request.user.hospital
        serializer = self.get_serializer(hospital)
        
        from emergency.models import EmergencyRequest
        emergencies = EmergencyRequest.objects.filter(hospital=hospital)
        
        return Response({
            "active_cases": emergencies.filter(status__in=["PENDING", "APPROVED", "UNDER_REVIEW"]).count(),
            "total_raised": serializer.data['total_received'], # Use the robust Profile math
            "total_cases": emergencies.count(),
        })


class DoctorViewSet(viewsets.ModelViewSet):
    queryset = Doctor.objects.all().order_by("-created_at")
    serializer_class = DoctorSerializer
    permission_classes = [IsAuthenticated]

    def get_queryset(self):
        user = self.request.user
        if getattr(user, "role", "") == "SUPER_ADMIN":
            return Doctor.objects.all().order_by("-created_at")
        if getattr(user, "role", "") == "HOSPITAL_ADMIN" and hasattr(user, "hospital"):
            return Doctor.objects.filter(hospital=user.hospital).order_by("-created_at")
        return Doctor.objects.none()

    def get_permissions(self):
        if self.request.method in ["POST", "PUT", "PATCH", "DELETE"]:
            return [IsHospitalAdmin()]
        return [IsAuthenticated()]

    def perform_create(self, serializer):
        # Automatically assign the hospital if the user is a Hospital Admin
        user = self.request.user
        if getattr(user, "role", "") == "HOSPITAL_ADMIN" and hasattr(user, "hospital"):
            serializer.save(hospital=user.hospital)
        else:
            serializer.save()
