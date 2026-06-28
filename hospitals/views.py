from rest_framework import (
    viewsets
)

from rest_framework.permissions import (
    IsAuthenticated
)

from .models import Hospital

from .serializers import (
    HospitalSerializer
)

from accounts.permissions import (
    IsHospitalAdmin
)


class HospitalViewSet(
    viewsets.ModelViewSet
):

    queryset = (
        Hospital.objects.all()
    )

    serializer_class = (
        HospitalSerializer
    )

    def get_permissions(self):

        if self.request.method == "POST":

            return [
                IsHospitalAdmin()
            ]

        return [
            IsAuthenticated()
        ]