from django.urls import path
from rest_framework.routers import DefaultRouter
from .views import (
    EmergencyRequestViewSet,
    EmergencySettlementView
)

router = DefaultRouter()
router.register(r'emergencies', EmergencyRequestViewSet)

urlpatterns = [
    path('emergencies/<uuid:pk>/settle/', EmergencySettlementView.as_view(), name='emergency-settle'),
]

urlpatterns += router.urls
