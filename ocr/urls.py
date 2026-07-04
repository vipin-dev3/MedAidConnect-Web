from django.urls import path
from rest_framework.routers import DefaultRouter
from .views import (
    OCRResultViewSet,
    VerifyDocumentView
)

router = DefaultRouter()
router.register(
    "ocr-results",
    OCRResultViewSet,
    basename="ocr"
)

urlpatterns = [
    path('verify-document/', VerifyDocumentView.as_view(), name='verify-document'),
] + router.urls
