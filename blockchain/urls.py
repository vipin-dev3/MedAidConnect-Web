from django.urls import path
from .views import BlockchainLogsView, BlockchainPoolGrowthView

urlpatterns = [
    path('blockchain/logs/', BlockchainLogsView.as_view(), name='blockchain-logs'),
    path('blockchain/pool-growth/', BlockchainPoolGrowthView.as_view(), name='blockchain-pool-growth'),
]
