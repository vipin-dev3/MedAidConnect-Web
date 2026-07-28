# Fix "Global Emergency Ledger" Date and Time Bug

The "Global Emergency Ledger" screen incorrectly displays the current system time as the submission time for all emergency cases. This is because the UI falls back to `DateTime.now()` since the `createdAt` field is missing from the data model.

## User Review Required

> [!NOTE]
> The backend already sends the `created_at` field, so the fix is primarily in the frontend data model and UI logic.

## Proposed Changes

### 1. Data Model Update

#### [MODIFY] [emergency_model.dart](file:///C:/Users/avata/MedAidConnect/frontend/lib/models/emergency_model.dart)
- Add a `DateTime createdAt` field to the `EmergencyModel` class.
- Update the `fromJson` factory to parse the `created_at` string from the API response.

### 2. UI Logic Update

#### [MODIFY] [emergency_ledger_screen.dart](file:///C:/Users/avata/MedAidConnect/frontend/lib/screens/admin/emergency_ledger_screen.dart)
- Update `_buildEmergencyCard` to use the `e.createdAt` field instead of `DateTime.now()`.
- Ensure proper formatting using `DateFormat`.

## Verification Plan

### Manual Verification
1.  Open the **Global Emergency Ledger** screen.
2.  Verify that different cases (e.g., Sunit Devi and Rakesh Kumar) now show their distinct, actual submission dates and times.
3.  Cross-reference the shown times with the actual creation times in the database (if possible).
