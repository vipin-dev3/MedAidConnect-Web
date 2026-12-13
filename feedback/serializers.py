from rest_framework import serializers
from .models import Feedback

class FeedbackSerializer(serializers.ModelSerializer):
    username = serializers.CharField(source="user.username", read_only=True)

    class Meta:
        model = Feedback
        fields = [
            "id", "username", "subject", "message",
            "user_role", "is_read", "admin_response", "created_at"
        ]
        read_only_fields = ["user", "user_role", "is_read", "admin_response"]


class AdminFeedbackSerializer(FeedbackSerializer):
    class Meta(FeedbackSerializer.Meta):
        read_only_fields = ["user", "user_role"]
