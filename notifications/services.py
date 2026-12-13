from django.conf import settings
from .models import Notification
from channels.layers import get_channel_layer
from asgiref.sync import async_to_sync

def send_notification(user, title, message, extra_data=None):
    """
    Sends a system notification to a specific user and pushes it via WebSocket.
    Includes optional extra_data (e.g., image URLs) for rich payloads.
    """
    # 1. Save to Database
    notification = Notification.objects.create(
        user=user,
        title=title,
        message=message
    )

    if getattr(settings, "TESTING", False) and not getattr(settings, "ENABLE_WS_IN_TESTS", False):
        return notification

    # 2. Push via WebSocket
    try:
        channel_layer = get_channel_layer()
        payload = {
            "type": "send_notification", 
            "title": title,
            "message": message,
            "created_at": str(notification.created_at)
        }
        if extra_data:
            payload.update(extra_data)

        async_to_sync(channel_layer.group_send)(
            f"user_{user.id}",
            payload
        )
    except Exception as e:
        print(f"WebSocket Push Error: {e}")
        
    return notification
