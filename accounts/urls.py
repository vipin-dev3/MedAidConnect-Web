from django.urls import path

from .views import (
    RegisterView,
    HospitalRegisterView,
    ProfileView,
    AdminUserListView
)
from .admin_views import AdminRevenueStatsView, AdminKPIView
from .google_auth_view import GoogleLoginView

from rest_framework_simplejwt.views import (
    TokenObtainPairView,
    TokenRefreshView
)

urlpatterns = [

    path(
        "register/",
        RegisterView.as_view()
    ),

    path(
        "register/donor/",
        RegisterView.as_view()
    ),

    path(
        "register/hospital/",
        HospitalRegisterView.as_view()
    ),

    path(
        "login/",
        TokenObtainPairView.as_view()
    ),

    path(
        "refresh/",
        TokenRefreshView.as_view()
    ),

    path(
        "profile/",
        ProfileView.as_view()
    ),
    path(
        "admin/users/",
        AdminUserListView.as_view()
    ),
    path(
        "admin/revenue-stats/",
        AdminRevenueStatsView.as_view(),
        name="admin-revenue-stats"
    ),
    path(
        "admin/kpis/",
        AdminKPIView.as_view(),
        name="admin-kpis"
    ),
    path(
        "login/google/",
        GoogleLoginView.as_view(),
        name="google-login"
    ),
]
