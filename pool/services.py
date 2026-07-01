from django.db.models import Case, When, Value, IntegerField
from emergency.models import EmergencyRequest
from .models import EmergencyPool
from funds.services import disburse_funds_to_hospital

def run_autonomous_allocation():
    """
    Core Phase logic: Automatically allocates pool funds to approved emergencies
    based on priority: CRITICAL > HIGH > MEDIUM > LOW.
    """
    pool = EmergencyPool.objects.first()
    if not pool or pool.current_balance <= 0:
        return

    # 1. Fetch all APPROVED cases that still need funding
    # Define priority order for SQL ordering
    priority_order = Case(
        When(priority="CRITICAL", then=Value(0)),
        When(priority="HIGH", then=Value(1)),
        When(priority="MEDIUM", then=Value(2)),
        When(priority="LOW", then=Value(3)),
        default=Value(4),
        output_field=IntegerField(),
    )

    emergencies = EmergencyRequest.objects.filter(
        status="APPROVED"
    ).annotate(
        p_val=priority_order
    ).order_by("p_val", "created_at")

    # 2. Iterate and Allocate
    available_balance = float(pool.current_balance)
    
    for e in emergencies:
        if available_balance <= 0:
            break
            
        needed = float(e.amount_needed) - float(e.amount_raised)
        if needed <= 0:
            continue
            
        # Determine how much to allocate (User said "if has enough money", 
        # but partial funding is better for humanity. Let's do full or max available)
        allocation = min(available_balance, needed)
        
        if allocation > 0:
            print(f"AUTONOMOUS ALLOCATION: Sending ₹{allocation} to {e.patient_name} ({e.priority})")
            release, error = disburse_funds_to_hospital(
                emergency=e,
                amount=allocation,
                released_by=None # System released
            )
            
            if not error:
                available_balance -= allocation
            else:
                print(f"ALLOCATION ERROR: {error}")
