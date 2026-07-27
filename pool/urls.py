from django.urls import path
from .views import PoolStatusView, AllocatePoolFundsView

urlpatterns = [
    path('pool/status/', PoolStatusView.as_view(), name='pool-status'),
    path('pool/allocate/', AllocatePoolFundsView.as_view(), name='allocate-pool-funds'),
]
