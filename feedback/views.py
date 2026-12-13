from rest_framework import viewsets, status
from rest_framework.response import Response
from rest_framework.permissions import IsAuthenticated
from .models import Feedback
from .serializers import FeedbackSerializer, AdminFeedbackSerializer


class FeedbackViewSet(viewsets.ModelViewSet):
    serializer_class = FeedbackSerializer
    permission_classes = [IsAuthenticated]

    def get_serializer_class(self):
        if self.request.user.is_authenticated and getattr(self.request.user, "role", "") == "SUPER_ADMIN":
            return AdminFeedbackSerializer
        return FeedbackSerializer

    def get_queryset(self):
        user = self.request.user
        # SuperAdmin sees everything
        if user.role == "SUPER_ADMIN":
            queryset = Feedback.objects.all().order_by("-created_at")
            role_filter = self.request.query_params.get("role")
            if role_filter:
                queryset = queryset.filter(user_role=role_filter)
            return queryset

        # Regular users see their own feedback
        return Feedback.objects.filter(user=user).order_by("-created_at")

    def perform_create(self, serializer):
        # Auto-assign the user and their role
        serializer.save(
            user=self.request.user,
            user_role=self.request.user.role
        )

    def update(self, request, *args, **kwargs):
        # Only SuperAdmin can update (to mark as read or add response)
        if request.user.role != "SUPER_ADMIN":
            return Response(
                {"error": "Only admins can respond to feedback."},
                status=status.HTTP_403_FORBIDDEN
            )
        return super().update(request, *args, **kwargs)
