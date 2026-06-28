from rest_framework.routers import (

    DefaultRouter

)

from .views import (

    OCRResultViewSet

)

router = DefaultRouter()

router.register(

    "ocr-results",

    OCRResultViewSet,

    basename="ocr"

)

urlpatterns = router.urls