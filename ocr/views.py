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