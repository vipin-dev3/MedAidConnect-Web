from django.urls import path, include
from rest_framework.routers import DefaultRouter
from .views import (
    PoolDonationViewSet,
    EmergencyDonationViewSet,
    CreateOrderView,
    VerifyPaymentView,
    MyDonationStatsView,
    UnifiedDonationHistoryView,
    MonthlyDonationChartView,
    DonorBadgesView,
    PaymentFailedView,
    GlobalLeaderboardView
)

router = DefaultRouter()
router.register(r'pool-donations', PoolDonationViewSet, basename='pool-donation')
router.register(r'emergency-donations', EmergencyDonationViewSet, basename='emergency-donation')

urlpatterns = [
    path('create-order/', CreateOrderView.as_view(), name='create-order'),
    path('donations/create-order/', CreateOrderView.as_view(), name='donations-create-order'),
    path('verify-payment/', VerifyPaymentView.as_view(), name='verify-payment'),
    path('donations/verify/', VerifyPaymentView.as_view(), name='donations-verify'),
    path('donations/verify-payment/', VerifyPaymentView.as_view(), name='donations-verify-payment'),
    path('payment-failed/', PaymentFailedView.as_view(), name='payment-failed'),
    path('donations/my-stats/', MyDonationStatsView.as_view(), name='my-stats'),
    path('donations/my-history/', UnifiedDonationHistoryView.as_view(), name='my-history'),
    path('donations/monthly-chart/', MonthlyDonationChartView.as_view(), name='monthly-chart'),
    path('donations/badges/', DonorBadgesView.as_view(), name='donor-badges'),
    path('donations/leaderboard/', GlobalLeaderboardView.as_view(), name='global-leaderboard'),
    path('', include(router.urls)),
]
