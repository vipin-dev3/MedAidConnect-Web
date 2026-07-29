# Reset Emergency Case Progress (Test Reset)

The user wants to reset the funding progress of all active emergency cases to 0% without deleting the cases themselves or the user accounts. This will allow for fresh end-to-end testing of the donation and allocation flows.

## Proposed Changes

### Data Reset Script
I will execute a backend command to:
1.  **Reset Financials**: Set `amount_raised`, `amount_direct`, `amount_pool`, and `amount_released` to `0.00` for all `EmergencyRequest` records.
2.  **Revert Status**: Change the status of all `FUNDED` or `APPROVED` cases to `APPROVED` to ensure they are visible for new donations.
3.  **Clear Transactions**: Delete `EmergencyDonation`, `PoolAllocation`, `FundRelease`, and `PendingDonation` records to ensure the case totals (0) match the transaction history.

> [!NOTE]
> This keeps the cases (patient info, diagnosis, hospital links) and AI verification results intact, but clears the "money" history for a clean test run.

## Verification Plan

### Manual Verification
1.  Verify the **Active Emergencies** screen shows 0% progress and ₹0 raised for all cases.
2.  Verify the **Hospital Profile** shows "Total Funds Received: ₹0".
3.  Verify the **Emergency Pool** balance remains or is also reset if needed (I will keep the pool balance as is unless requested otherwise, as it represents the "bank").
