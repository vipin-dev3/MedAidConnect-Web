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
        RegisterView.as_view(),
        name="register"
    ),

    path(
        "register/hospital/",
        HospitalRegisterView.as_view(),
        name="register-hospital"
    ),

    path(
        "login/",
        TokenObtainPairView.as_view(),
        name="token_obtain_pair"
    ),

    path(
        "refresh/",
        TokenRefreshView.as_view(),
        name="token_refresh"
    ),

    path(
        "profile/",
        ProfileView.as_view(),
        name="profile"
    ),
    path(
        "admin/users/",
        AdminUserListView.as_view(),
        name="admin-user-list"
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
