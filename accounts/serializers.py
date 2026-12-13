from django.db.models import Sum
from rest_framework import serializers
from django.contrib.auth import get_user_model
from hospitals.models import Hospital, HospitalBankAccount
from donations.models import PoolDonation, EmergencyDonation

User = get_user_model()


class RegisterSerializer(serializers.ModelSerializer):

    password = serializers.CharField(
        write_only=True
    )

    class Meta:
        model = User

        fields = [
            "username",
            "email",
            "password",
            "phone",
        ]

    def create(self, validated_data):

        user = User.objects.create_user(
            username=validated_data["username"],
            email=validated_data["email"],
            password=validated_data["password"],
            phone=validated_data.get("phone"),
            role=User.Role.DONOR
        )

        return user

class HospitalRegisterSerializer(serializers.Serializer):
    username = serializers.CharField(max_length=150)
    password = serializers.CharField(write_only=True)
    hospital_name = serializers.CharField(max_length=255)
    registration_number = serializers.CharField(max_length=100)
    address = serializers.CharField()
    email = serializers.EmailField()
    phone = serializers.CharField(max_length=20)
    license = serializers.FileField(required=False)
    account_holder_name = serializers.CharField(max_length=255)
    bank_name = serializers.CharField(max_length=255)
    account_number = serializers.CharField(max_length=64)
    ifsc_code = serializers.CharField(max_length=32)
    upi_id = serializers.CharField(max_length=100, required=False, allow_blank=True)

    def validate_username(self, value):
        if User.objects.filter(username=value).exists():
            raise serializers.ValidationError("Username already exists.")
        return value

    def validate_registration_number(self, value):
        if Hospital.objects.filter(registration_number=value).exists():
            raise serializers.ValidationError("Hospital registration number already exists.")
        return value

    def create(self, validated_data):
        license_file = validated_data.pop("license", None)
        account_holder_name = validated_data.pop("account_holder_name")
        bank_name = validated_data.pop("bank_name")
        account_number = validated_data.pop("account_number")
        ifsc_code = validated_data.pop("ifsc_code")
        upi_id = validated_data.pop("upi_id", "")

        user = User.objects.create_user(
            username=validated_data["username"],
            email=validated_data["email"],
            password=validated_data["password"],
            phone=validated_data["phone"],
            role=User.Role.HOSPITAL_ADMIN,
            is_verified=False,
        )

        hospital = Hospital.objects.create(
            user=user,
            name=validated_data["hospital_name"],
            registration_number=validated_data["registration_number"],
            address=validated_data["address"],
            contact_email=validated_data["email"],
            contact_phone=validated_data["phone"],
            license_file=license_file,
            verified=False,
        )

        HospitalBankAccount.objects.create(
            hospital=hospital,
            account_holder_name=account_holder_name,
            bank_name=bank_name,
            account_number=account_number,
            ifsc_code=ifsc_code,
            upi_id=upi_id,
        )

        return user

    def to_representation(self, instance):
        hospital = getattr(instance, "hospital", None)
        return {
            "id": str(instance.id),
            "username": instance.username,
            "email": instance.email,
            "role": instance.role,
            "hospital_id": str(hospital.id) if hospital else None,
            "verification_status": hospital.verification_status if hospital else None,
        }


class UserProfileSerializer(
    serializers.ModelSerializer
):
    donated = serializers.SerializerMethodField()
    status = serializers.SerializerMethodField()

    class Meta:
        model = User

        fields = [
            "id",
            "username",
            "email",
            "phone",
            "role",
            "is_verified",
            "donated",
            "status",
            "created_at"
        ]

    def get_donated(self, obj):
        pool_total = PoolDonation.objects.filter(donor=obj, status="SUCCESS").aggregate(Sum('amount'))['amount__sum'] or 0
        emergency_total = EmergencyDonation.objects.filter(donor=obj, status="SUCCESS").aggregate(Sum('amount'))['amount__sum'] or 0
        total = pool_total + emergency_total
        return f"₹{total:,.0f}"

    def get_status(self, obj):
        if obj.is_staff or obj.role == User.Role.SUPER_ADMIN:
            return "Admin"

        # Calculate rank based on total donated
        pool_total = PoolDonation.objects.filter(donor=obj, status="SUCCESS").aggregate(Sum('amount'))['amount__sum'] or 0
        emergency_total = EmergencyDonation.objects.filter(donor=obj, status="SUCCESS").aggregate(Sum('amount'))['amount__sum'] or 0
        total = pool_total + emergency_total

        if total >= 100000:
            return "Platinum"
        if total >= 50000:
            return "Gold"
        if total >= 10000:
            return "Silver"
        return "Active"
