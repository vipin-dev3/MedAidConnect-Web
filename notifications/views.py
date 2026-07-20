from rest_framework import viewsets, status
from rest_framework.decorators import action
from rest_framework.response import Response
from rest_framework.permissions import IsAuthenticated
from .models import Notification
from .serializers import NotificationSerializer
from accounts.permissions import IsSuperAdmin
from accounts.models import User

class NotificationViewSet(viewsets.ModelViewSet):
    serializer_class = NotificationSerializer
    permission_classes = [IsAuthenticated]

    def get_queryset(self):
        return Notification.objects.filter(user=self.request.user).order_by("-created_at")

    @action(detail=False, methods=["post"])
    def mark_all_read(self, request):
        """
        Marks all notifications for the current user as read.
        """
        Notification.objects.filter(user=request.user, is_read=False).update(is_read=True)
        return Response({"status": "success"})

    @action(detail=False, methods=["post"], permission_classes=[IsAuthenticated, IsSuperAdmin])
    def broadcast(self, request):
        """
        Super Admin sends a notification to all users or specific roles.
        """
        title = request.data.get("title")
        message = request.data.get("message")
        role = request.data.get("role") # Optional filter: DONOR, HOSPITAL_ADMIN, etc.

        if not title or not message:
            return Response({"error": "Title and message are required"}, status=status.HTTP_400_BAD_REQUEST)

        users = User.objects.all()
        if role:
            users = users.filter(role=role)

        notifications = [
            Notification(user=user, title=title, message=message)
            for user in users
        ]
        
        Notification.objects.bulk_create(notifications)
        
        return Response({"status": "success", "sent_to": users.count()})
