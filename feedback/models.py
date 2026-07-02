from django.db import models
from core.base_models import BaseModel
from accounts.models import User

class Feedback(BaseModel):
    user = models.ForeignKey(
        User,
        on_delete=models.CASCADE,
        related_name="feedbacks"
    )
    subject = models.CharField(max_length=255)
    message = models.TextField()
    
    # We can infer the role from the user, but storing it explicitly 
    # makes queries easier for the superadmin dashboard.
    user_role = models.CharField(max_length=50) 
    
    is_read = models.BooleanField(default=False)
    admin_response = models.TextField(blank=True, default="")

    def __str__(self):
        return f"{self.user_role}: {self.subject}"
