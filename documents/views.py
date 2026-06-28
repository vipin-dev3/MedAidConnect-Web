from rest_framework import viewsets

from rest_framework.permissions import (
    IsAuthenticated
)

from rest_framework.parsers import (
    MultiPartParser,
    FormParser
)

from rest_framework.response import (
    Response
)

from drf_spectacular.utils import (
    extend_schema
)

from .models import (
    MedicalDocument
)

from .serializers import (
    MedicalDocumentSerializer
)

from ocr.services import (
    run_ocr
)


class MedicalDocumentViewSet(
    viewsets.ModelViewSet
):

    queryset = (
        MedicalDocument.objects.all()
    )

    serializer_class = (
        MedicalDocumentSerializer
    )

    permission_classes = [
        IsAuthenticated
    ]

    parser_classes = [
        MultiPartParser,
        FormParser,
    ]

    @extend_schema(
        request={
            "multipart/form-data": {
                "type": "object",
                "properties": {
                    "document_type": {
                        "type": "string"
                    },

                    "file": {
                        "type": "string",
                        "format": "binary"
                    },

                    "emergency_request": {
                        "type": "string",
                        "format": "uuid"
                    }
                },

                "required": [
                    "document_type",
                    "file",
                    "emergency_request"
                ]
            }
        }
    )

    def create(
        self,
        request,
        *args,
        **kwargs
    ):

        response = super().create(
            request,
            *args,
            **kwargs
        )

        document_id = response.data.get(
            "id"
        )

        document = MedicalDocument.objects.get(
            id=document_id
        )

        run_ocr(
            document
        )

        return response