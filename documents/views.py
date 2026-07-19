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
from rest_framework.exceptions import PermissionDenied, ValidationError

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
from blockchain.ipfs_service import PinataIPFSService
from blockchain.services import BlockchainService
import time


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

    def get_queryset(self):
        user = self.request.user
        if not user.is_authenticated:
            return MedicalDocument.objects.none()
        role = getattr(user, "role", "")
        if role in ["SUPER_ADMIN", "REVIEW_ADMIN"]:
            return MedicalDocument.objects.all()
        if role == "HOSPITAL_ADMIN" and hasattr(user, "hospital"):
            return MedicalDocument.objects.filter(
                emergency_request__hospital=user.hospital
            )
        return MedicalDocument.objects.filter(
            emergency_request__status__in=["APPROVED", "FUNDED", "CLOSED"]
        )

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
        emergency_id = request.data.get("emergency_request")
        if not emergency_id:
            raise ValidationError("emergency_request is required.")

        from emergency.models import EmergencyRequest
        try:
            emergency = EmergencyRequest.objects.get(id=emergency_id)
        except EmergencyRequest.DoesNotExist:
            raise ValidationError("Emergency request not found.")

        if (
            getattr(request.user, "role", "") != "HOSPITAL_ADMIN"
            or not hasattr(request.user, "hospital")
            or emergency.hospital_id != request.user.hospital.id
        ):
            raise PermissionDenied("Only the owning hospital can upload documents.")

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

        try:
            # 1. Upload to IPFS
            cid = PinataIPFSService.upload_file(document.file.path, document.file.name)
            if cid:
                document.ipfs_cid = cid
                document.save()

                # 2. Record CID on Blockchain
                blockchain = BlockchainService()
                tx_hash = blockchain.record_manual_verification(
                    verification_id=str(document.id),
                    emergency_id=str(emergency.id),
                    patient_name=emergency.patient_name,
                    result=f"DOC_UPLOADED:{document.document_type}",
                    reviewer_name=f"HOSPITAL:{emergency.hospital.name}"
                )
                document.blockchain_hash = tx_hash
                document.save()
        except Exception as e:
            print(f"Blockchain/IPFS Error: {e}")

        try:
            run_ocr(document)
        except Exception as e:
            # Prevent 500 error on document upload if OCR fails
            print(f"OCR Async Error: {e}")

        return response
