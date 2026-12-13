from rest_framework.routers import (
    DefaultRouter
)

from .views import (
    MedicalDocumentViewSet
)

router = DefaultRouter()

router.register(
    r'documents',
    MedicalDocumentViewSet,
    basename='documents'
)

urlpatterns = router.urls
