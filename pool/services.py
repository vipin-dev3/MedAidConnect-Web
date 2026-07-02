from django.db.models import Case, IntegerField, Value, When

from emergency.models import EmergencyRequest
from funds.services import disburse_funds_to_hospital
from .models import EmergencyPool


def run_autonomous_allocation():
    """
    Releases funds immediately when a verified emergency can be fully covered
    by the Medical Emergency Pool.
    """
    pool = EmergencyPool.objects.first()
    if not pool or pool.current_balance <= 0:
        return

    priority_order = Case(
        When(priority="CRITICAL", then=Value(0)),
        When(priority="HIGH", then=Value(1)),
        When(priority="MEDIUM", then=Value(2)),
        When(priority="LOW", then=Value(3)),
        default=Value(4),
        output_field=IntegerField(),
    )

    emergencies = (
        EmergencyRequest.objects.filter(
            status=EmergencyRequest.Status.APPROVED,
            hospital__verified=True,
            hospital__bank_account__verified=True,
        )
        .annotate(priority_value=priority_order)
        .order_by("priority_value", "created_at")
    )

    available_balance = pool.current_balance

    for emergency in emergencies:
        if available_balance <= 0:
            break

        unreleased_amount = emergency.amount_needed - emergency.amount_released
        if unreleased_amount <= 0:
            continue

        if available_balance < unreleased_amount:
            continue

        release, error = disburse_funds_to_hospital(
            emergency=emergency,
            amount=unreleased_amount,
            released_by=None,
        )

        if error:
            print(f"ALLOCATION ERROR: {error}")
            continue

        available_balance -= release.amount
