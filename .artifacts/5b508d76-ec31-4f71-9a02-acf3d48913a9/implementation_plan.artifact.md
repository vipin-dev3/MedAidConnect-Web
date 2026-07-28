# Add Financial and Bank Account Details to Hospital Profile

This plan describes how to display bank account details and total funds received in the Hospital Admin profile.

## User Review Required

> [!IMPORTANT]
> The full bank account number will now be sent to the frontend for the hospital admin profile view. This is intended for the institutional admin's own record-keeping.

## Proposed Changes

### Backend: Enhanced Serializers
#### [MODIFY] [hospitals/serializers.py](file:///C:/Users/avata/MedAidConnect/hospitals/serializers.py)
- Update `HospitalBankAccountSerializer` to include the `account_number` field.
- Update `HospitalSerializer` to include `total_received` using a `SerializerMethodField`.
- Implement `get_total_received` to sum both direct donations (`EmergencyDonation`) and pool fund releases (`FundRelease`).

### Frontend: Data Model Update
#### [MODIFY] [hospital_model.dart](file:///C:/Users/avata/MedAidConnect/frontend/lib/models/hospital_model.dart)
- Define a `HospitalBankAccountModel` class to handle bank details.
- Add `bankAccount` and `totalReceived` fields to the `HospitalModel`.
- Update the `fromJson` factory to parse nested bank details and the total amount.

### Frontend: Profile UI Update
#### [MODIFY] [hospital_profile_screen.dart](file:///C:/Users/avata/MedAidConnect/frontend/lib/screens/hospital/hospital_profile_screen.dart)
- Add a **"Financial Summary"** section showing the total amount received from MedAidConnect (direct + pool).
- Add a **"Settlement Account"** card displaying the Hospital's registered bank details (Bank Name, Account Number, IFSC, UPI ID).
- Use professional typography and clear labels for financial data.

## Verification Plan

### Automated Tests
- I will check the `/api/hospitals/` response for a hospital admin user to verify `total_received` and `account_number` are correctly present.

### Manual Verification
1.  Log in as a **Hospital Admin**.
2.  Navigate to the **Profile** screen.
3.  Verify that the "Financial Summary" shows a correct total (sum of payments in the Payments Hub).
4.  Verify that the "Settlement Account" card displays the correct, unmasked account number and IFSC.
