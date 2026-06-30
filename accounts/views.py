from rest_framework.generics import (
    CreateAPIView,
    ListAPIView
)
from rest_framework.views import APIView
from rest_framework.response import Response
from rest_framework.permissions import IsAuthenticated
from .serializers import RegisterSerializer, UserProfileSerializer
from .permissions import IsSuperAdmin
from django.contrib.auth import get_user_model

User = get_user_model()

class RegisterView(CreateAPIView):
    serializer_class = RegisterSerializer

class ProfileView(APIView):
    permission_classes = [IsAuthenticated]
    def get(self, request):
        serializer = UserProfileSerializer(request.user)
        return Response(serializer.data)

class AdminUserListView(ListAPIView):
    permission_classes = [IsSuperAdmin]
    serializer_class = UserProfileSerializer
    queryset = User.objects.all().order_by("-date_joined")
