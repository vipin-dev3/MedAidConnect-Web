from django.urls import path
from .views import PoolStatusView, AllocatePoolFundsView

urlpatterns = [
    path('pool/status/', PoolStatusView.as_view()),
    path('pool/allocate/', AllocatePoolFundsView.as_view()),
]
