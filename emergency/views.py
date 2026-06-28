from rest_framework import (
    viewsets
)

from rest_framework.permissions import (
    IsAuthenticated
)

from .models import (
    EmergencyRequest
)

from .serializers import (
    EmergencyRequestSerializer
)

from accounts.permissions import (
    IsHospitalAdmin
)


from rest_framework.exceptions import ValidationError

class EmergencyRequestViewSet(
    viewsets.ModelViewSet
):

    queryset = (
        EmergencyRequest.objects.all()
    )

    serializer_class = (
        EmergencyRequestSerializer
    )

    def perform_create(self, serializer):
        try:
            # Safely get the hospital linked to the user
            hospital = self.request.user.hospital
            serializer.save(hospital=hospital)
        except Exception:
            raise ValidationError("Authenticated user does not have a linked hospital profile.")

    def get_permissions(self):

        if self.request.method == "POST":

            return [
                IsHospitalAdmin()
            ]

        return [
            IsAuthenticated()
        ]