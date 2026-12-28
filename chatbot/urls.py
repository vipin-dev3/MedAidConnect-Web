from django.urls import path

from .views import ChatbotQueryView

urlpatterns = [
    path("chatbot/", ChatbotQueryView.as_view(), name="chatbot-query"),
]
