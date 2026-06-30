from django.urls import path
from .views import BlockchainLogsView

urlpatterns = [
    path('blockchain/logs/', BlockchainLogsView.as_view(), name='blockchain-logs'),
]
