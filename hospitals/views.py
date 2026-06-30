from rest_framework import viewsets
from rest_framework.permissions import IsAuthenticated
from .models import Hospital
from .serializers import HospitalSerializer
from accounts.permissions import IsHospitalAdmin, IsSuperAdmin

class HospitalViewSet(viewsets.ModelViewSet):
    queryset = Hospital.objects.all().order_by("-created_at")
    serializer_class = HospitalSerializer

    def get_permissions(self):
        if self.request.method in ["POST", "PATCH", "DELETE"]:
            return [(IsSuperAdmin | IsHospitalAdmin)()]
        return [IsAuthenticated()]
