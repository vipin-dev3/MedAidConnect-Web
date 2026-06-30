from django.urls import path

from rest_framework.routers import DefaultRouter


from .views import (
    DonationViewSet,
    CreateOrderView,
    VerifyPaymentView,
    MyDonationStatsView,
    MyDonationHistoryView,
    MonthlyDonationChartView,
    DonorBadgeView,
    AdminDonationListView,
    AdminRevenueStatsView,
)
router = DefaultRouter()

router.register(
    r'donations',
    DonationViewSet,
    basename='donations'
)

urlpatterns = [

    path(
        'create-order/',
        CreateOrderView.as_view(),
        name='create-order',
    ),

    path(
        'verify-payment/',
        VerifyPaymentView.as_view(),
        name='verify-payment',
    ),

    path(
        "donations/my-stats/",
        MyDonationStatsView.as_view(),
        name="my-stats",
    ),

    path(
        "donations/my-history/",
        MyDonationHistoryView.as_view(),
        name="my-history",
    ),

    path(
        "donations/monthly-chart/",
        MonthlyDonationChartView.as_view(),
        name="monthly-chart",
    ),

    path(
        "donations/badges/",
        DonorBadgeView.as_view(),
        name="badges",
    ),
    path(
        "admin/donations/",
        AdminDonationListView.as_view()
    ),
    path(
        "admin/revenue-stats/",
        AdminRevenueStatsView.as_view()
    ),

]

urlpatterns += router.urls