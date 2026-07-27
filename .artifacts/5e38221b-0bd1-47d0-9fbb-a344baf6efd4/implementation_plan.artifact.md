# Implementation Plan: Fix Pool Allocation Display & Utilization Ledger

This plan addresses the issue where pool allocations show as "null" in the blockchain logs and ensures the "Live Utilization Ledger" correctly reflects both pool-to-case allocations and final hospital disbursements.

## User Review Required

> [!NOTE]
> I will be updating the backend to explicitly label the "Emergency Pool" as the donor for platform allocations. I will also unify the "Utilization Ledger" to show all internal fund movements for better transparency.

## Proposed Changes

### 1. Blockchain Service Enhancements

#### [MODIFY] [blockchain/services.py](file:///C:/Users/avata/MedAidConnect/blockchain/services.py)
- **Fix Log Formatting**: Add a `donor` field to `POOL_ALLOCATION` entries in `get_blockchain_logs` set to `"Emergency Pool"`. This will fix the "null contributed" display in the frontend.
- **Implement Missing Method**: Add `record_disbursement_on_blockchain` to `BlockchainService`. This method will map to the existing `recordPoolAllocation` contract function or a similar event-triggering function to ensure hospital payouts are recorded on-chain.

---

### 2. Transparency Dashboard Updates

#### [MODIFY] [funds/views.py](file:///C:/Users/avata/MedAidConnect/funds/views.py)
- **Unify Utilization Ledger**: Update `PlatformTransparencyStatsView` to include `PoolAllocation` records alongside `FundRelease` records. This ensures that every time the Super Admin moves money from the pool to a patient, it is visible in the "Utilization Ledger" as requested.

---

### 3. Frontend Polish

#### [MODIFY] [pooled_fund_screen.dart](file:///C:/Users/avata/MedAidConnect/frontend/lib/screens/welcome/pooled_fund_screen.dart)
- **Dynamic Log Text**: Update `_buildBlockchainLogs` to use smarter conditional logic for the text.
    - If type is `POOL_ALLOCATION`, show: `"Emergency Pool allocated ₹X to [Patient]"`
    - If type is `POOL_DEPOSIT`, show: `"[Donor] contributed ₹X to Pool"`
    - If type is `EMERGENCY_DONATION`, show: `"[Donor] contributed ₹X to [Patient]"`

## Verification Plan

### Manual Verification
1. **Blockchain Logs**:
    - Navigate to the **Transparency** screen.
    - Verify that the previous "null contributed" message is replaced with "Emergency Pool allocated...".
2. **Utilization Ledger**:
    - Verify that the ledger now shows recent allocations made by the Super Admin.
3. **End-to-End Flow**:
    - As Super Admin, allocate a small amount to a test case.
    - Check the Transparency screen instantly to see the "Live" update in both the Ledger and Blockchain Logs.
