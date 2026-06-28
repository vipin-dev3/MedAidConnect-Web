from django.urls import path

from .views import PoolStatusView

urlpatterns = [

    path(
        'pool/status/',
        PoolStatusView.as_view()
    ),
]