from rest_framework.permissions import (
    BasePermission
)


class IsDonor(
    BasePermission
):

    def has_permission(
        self,
        request,
        view
    ):

        return (
            request.user.is_authenticated
            and request.user.role == "DONOR"
        )


class IsHospitalAdmin(
    BasePermission
):

    def has_permission(
        self,
        request,
        view
    ):

        return (
            request.user.is_authenticated
            and request.user.role
            == "HOSPITAL_ADMIN"
        )


class IsReviewAdmin(
    BasePermission
):

    def has_permission(
        self,
        request,
        view
    ):

        return (
            request.user.is_authenticated
            and request.user.role
            == "REVIEW_ADMIN"
        )


class IsSuperAdmin(
    BasePermission
):

    def has_permission(
        self,
        request,
        view
    ):

        return (
            request.user.is_authenticated
            and request.user.role
            == "SUPER_ADMIN"
        )


class IsReviewer(
    BasePermission
):

    def has_permission(
        self,
        request,
        view
    ):

        return (
            request.user.is_authenticated
            and request.user.role in [
                "REVIEW_ADMIN",
                "SUPER_ADMIN"
            ]
        )
