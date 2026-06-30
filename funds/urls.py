from django.urls import path
from .views import PlatformTransparencyStatsView, AdminDisbursementView, HospitalPaymentsHubView

urlpatterns = [
    path('transparency/stats/', PlatformTransparencyStatsView.as_view(), name='transparency-stats'),
    path('admin/disburse/', AdminDisbursementView.as_view(), name='admin-disburse'),
    path('hospital/payments/', HospitalPaymentsHubView.as_view(), name='hospital-payments'),
]
