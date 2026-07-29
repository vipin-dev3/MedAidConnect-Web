# Controlled Fund Allocation and Testing Reset

The user reported that cases are automatically reaching 100% funding. This is due to the **Autonomous Fund Allocator** being triggered automatically upon case approval, which uses the global emergency pool to fully fund cases if enough balance exists.

## User Review Required

> [!IMPORTANT]
> **Change in Logic**: I will disable the automatic trigger of the "Autonomous Fund Allocator" upon case approval. This ensures that cases stay at 0% (or whatever the donor contributes) until an admin explicitly runs the allocation or a donor makes a contribution.

## Proposed Changes

### 1. Backend: Disable Auto-Allocation Trigger

#### [MODIFY] [ocr/services.py](file:///C:/Users/avata/MedAidConnect/ocr/services.py)
- Remove the call to `run_autonomous_allocation()` at the end of `evaluate_emergency_verification`.

#### [MODIFY] [emergency/views.py](file:///C:/Users/avata/MedAidConnect/emergency/views.py)
- Remove the call to `run_autonomous_allocation()` in the `approve` action.

#### [MODIFY] [emergency/signals.py](file:///C:/Users/avata/MedAidConnect/emergency/signals.py)
- Remove the `trigger_allocation_on_approval` signal receiver.

### 2. Backend: Data Fix (Correcting the current state)
I will execute a script to:
1.  **Revert Auto-Funding**:
    - For "Sunit Devi" and "Rakesh Kumar", I will subtract the amounts that were automatically released from the pool.
    - Specifically, set `amount_pool` and `amount_released` to 0.
2.  **Restore Pool Balance**: Add the auto-released amounts back to the `EmergencyPool.current_balance`.
3.  **Clean History**: Delete the `FundRelease` records created by the auto-allocator.
4.  **Set "Sunit Devi" to ₹15k**: Manually create an `EmergencyDonation` record for ₹15,000 for "Sunit Devi" and update its `amount_raised` accordingly.

## Verification Plan

### Manual Verification
1.  Verify that **"Sunit Devi"** shows roughly 44% progress (₹15,000 / ₹34,000).
2.  Verify that **"Rakesh Kumar"** shows 0% progress.
3.  Approve a new test case and verify it **remains at 0%** and doesn't get auto-funded.
