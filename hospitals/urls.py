from rest_framework.routers import DefaultRouter

from .views import HospitalViewSet, DoctorViewSet

router = DefaultRouter()

router.register(
    r'hospitals',
    HospitalViewSet
)

router.register(
    r'doctors',
    DoctorViewSet
)

urlpatterns = router.urls
