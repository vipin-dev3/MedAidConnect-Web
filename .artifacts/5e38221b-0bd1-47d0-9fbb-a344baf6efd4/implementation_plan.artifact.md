# Implementation Plan: Hospital Emergency Case Details Screen

This plan introduces a dedicated "Emergency Case Details" screen for Hospital Administrators. This screen provides a comprehensive view of an emergency case immediately after submission and from the hospital dashboard, showing patient info, medical condition, financial progress, and verification status.

## Proposed Changes

### 📱 New Screen

#### [NEW] [hospital_emergency_detail_screen.dart](file:///C:/Users/avata/MedAidConnect/frontend/lib/screens/hospital/hospital_emergency_detail_screen.dart)
- Create a modern, professional detail view tailored for Hospital Admins.
- **Header**: Patient name and case ID.
- **Medical Summary**: Display disease, condition description, and priority level.
- **Financial Status**: Show treatment cost (₹), raised amount, and a progress bar.
- **Verification Audit**: Display the current status (PENDING, UNDER_REVIEW, APPROVED, etc.) and AI/Doctor verification scores.
- **Actions**: Add quick buttons for "Upload Medical Reports" and "Settle Case" (if applicable).

### 📱 Dashboard & Creation Flow

#### [MODIFY] [hospital_dashboard_screen.dart](file:///C:/Users/avata/MedAidConnect/frontend/lib/screens/hospital/hospital_dashboard_screen.dart)
- Update the `_caseItem` `onTap` logic.
- All cases will now navigate to the new `HospitalEmergencyDetailScreen`.
- If a case is ready for settlement, the settlement action will be available within the detail screen.

#### [MODIFY] [create_emergency_screen.dart](file:///C:/Users/avata/MedAidConnect/frontend/lib/screens/hospital/create_emergency_screen.dart)
- Update `_submitRequest` logic.
- After successful creation, instead of just popping back, navigate the user directly to the new `HospitalEmergencyDetailScreen` for the newly created case.

## Verification Plan

### Manual Verification
1. **Creation Flow**:
    - Create a new emergency case.
    - Verify that upon success, the app navigates to the "Case Details" screen instead of the dashboard.
    - Confirm all submitted data (patient name, disease, amount) is correctly displayed.
2. **Dashboard Navigation**:
    - From the Hospital Dashboard, tap on an existing case.
    - Verify it opens the `HospitalEmergencyDetailScreen`.
3. **Data Integrity**:
    - Ensure the progress bar and "Raised Amount" match the actual backend data.
    - Verify the "Verification Status" badge reflects the current state (e.g., PENDING).
