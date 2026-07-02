# Frontend Alignment and Feature Implementation

This plan aligns the Flutter frontend with the analyzed Django backend features, specifically focusing on Phase 18 (Settlement & Impact) and financial transparency for hospitals.

## Proposed Changes

### [Frontend] Service Enhancements

#### [hospital_service.dart](file:///C:/Users/avata/MedAidConnect/frontend/lib/services/hospital_service.dart)
- Add `settleEmergency(String id, String summary, double extraExpenses)` method.
- Add `getReceivedPayments()` method to fetch funds released to the hospital.

### [Frontend] New Screens

#### [NEW] [emergency_settlement_screen.dart](file:///C:/Users/avata/MedAidConnect/frontend/lib/screens/hospital/emergency_settlement_screen.dart)
- Form for Hospital Admins to provide a treatment summary and extra expenses.
- Calls the `/emergencies/<id>/settle/` endpoint.

#### [NEW] [hospital_payments_hub_screen.dart](file:///C:/Users/avata/MedAidConnect/frontend/lib/screens/hospital/hospital_payments_hub_screen.dart)
- Displays a list of payments received by the hospital (linked to `/hospital/payments/`).

### [Frontend] Dashboard Updates

#### [hospital_dashboard_screen.dart](file:///C:/Users/avata/MedAidConnect/frontend/lib/screens/hospital/hospital_dashboard_screen.dart)
- Add a new Quick Action for "Payments Hub".
- Update the Case Item to allow clicking to navigate to the Settlement screen if the case is `APPROVED` or `FUNDED`.

---

## Verification Plan

### Manual Verification
1. **Migrations Check**: Verify that `python manage.py showmigrations` shows all migrations applied (already done).
2. **Dashboard Verification**:
   - Log in as a Donor and verify the `DonorDashboardScreen` loads without 500 errors.
   - Log in as a Hospital Admin and verify the `HospitalDashboardScreen` loads.
3. **Settlement Flow**:
   - As Hospital Admin, navigate to an active case and perform "Settlement".
   - Verify the case status changes to `CLOSED` in the backend.
   - Verify donors receive notifications.
4. **Payments Hub**:
   - Verify the list of received payments matches the `FundRelease` records in the backend.
