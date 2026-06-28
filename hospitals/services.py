from .models import Hospital


def approve_hospital(
    hospital
):

    hospital.verified = True

    hospital.save()