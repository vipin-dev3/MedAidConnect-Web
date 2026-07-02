from django.contrib import admin

from .models import Hospital, HospitalBankAccount


@admin.register(Hospital)
class HospitalAdmin(admin.ModelAdmin):
    list_display = (
        "name",
        "registration_number",
        "verified",
        "verification_status",
        "created_at",
    )
    search_fields = ("name", "registration_number", "contact_email")
    list_filter = ("verified", "verification_status")


@admin.register(HospitalBankAccount)
class HospitalBankAccountAdmin(admin.ModelAdmin):
    list_display = (
        "hospital",
        "bank_name",
        "ifsc_code",
        "verified",
        "verification_status",
    )
    search_fields = ("hospital__name", "bank_name", "ifsc_code")
    list_filter = ("verified", "verification_status")
