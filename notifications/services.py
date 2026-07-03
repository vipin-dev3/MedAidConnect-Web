from .models import Notification

def send_notification(user, title, message):
    """
    Sends a system notification to a specific user.
    """
    return Notification.objects.create(
        user=user,
        title=title,
        message=message
    )
