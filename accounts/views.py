from rest_framework.generics import (
    CreateAPIView
)

from rest_framework.views import APIView

from rest_framework.response import (
    Response
)

from rest_framework.permissions import (
    IsAuthenticated
)

from .serializers import (
    RegisterSerializer,
    UserProfileSerializer
)


class RegisterView(
    CreateAPIView
):

    serializer_class = (
        RegisterSerializer
    )


class ProfileView(
    APIView
):

    permission_classes = [
        IsAuthenticated
    ]

    def get(
        self,
        request
    ):

        serializer = (
            UserProfileSerializer(
                request.user
            )
        )

        return Response(
            serializer.data
        )