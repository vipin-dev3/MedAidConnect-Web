from rest_framework import viewsets

from rest_framework.permissions import (

    IsAuthenticated

)

from .models import OCRResult

from .serializers import (

    OCRResultSerializer

)


class OCRResultViewSet(

    viewsets.ReadOnlyModelViewSet

):

    queryset = (

        OCRResult.objects.all()

    )

    serializer_class = (

        OCRResultSerializer

    )

    permission_classes = [

        IsAuthenticated

    ]

    def get_queryset(self):
        user = self.request.user
        role = getattr(user, "role", "")
        if role in ["SUPER_ADMIN", "REVIEW_ADMIN"]:
            return OCRResult.objects.all()
        if role == "HOSPITAL_ADMIN" and hasattr(user, "hospital"):
            return OCRResult.objects.filter(
                document__emergency_request__hospital=user.hospital
            )
        return OCRResult.objects.none()
