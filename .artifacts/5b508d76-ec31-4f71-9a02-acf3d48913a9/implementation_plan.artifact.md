# Synchronize Financials and Add Case Editing for Hospitals

This plan ensures hospital financial totals are consistent across all screens and empowers hospital admins to edit their case details (before they are fully funded).

## Proposed Changes

### 1. Backend: Unified Dashboard Stats API

#### [MODIFY] [hospitals/views.py](file:///C:/Users/avata/MedAidConnect/hospitals/views.py)
- Add a `@action(detail=False, methods=['get'])` named `dashboard_stats` to the `HospitalViewSet`.
- Logic:
    1.  Get the hospital linked to the user.
    2.  Calculate `total_raised` using the **same robust formula** as the Profile: Sum of `EmergencyDonation` + `FundRelease` + `PoolAllocation`.
    3.  Count `active_cases` and other relevant institutional metrics.
- Benefit: This creates a single source of truth for the institutional "Top Line" number.

### 2. Backend: Enable Case Editing

#### [MODIFY] [emergency/views.py](file:///C:/Users/avata/MedAidConnect/emergency/views.py)
- The `EmergencyRequestViewSet` already supports `PATCH` for admins, but we need to ensure Hospital Admins can edit their own cases.
- Update `get_permissions` or `perform_update` to allow `HOSPITAL_ADMIN` to modify fields like `patient_name`, `disease`, `description`, `amount_needed`, and `priority` if the case is in `PENDING` or `UNDER_REVIEW` status.

---

### 3. Frontend: Editing Interface

#### [NEW] [edit_emergency_screen.dart](file:///C:/Users/avata/MedAidConnect/frontend/lib/screens/hospital/edit_emergency_screen.dart)
- Create a new screen (refactored from `CreateEmergencyScreen`) that allows editing existing case details.
- It will pre-fill with existing data and call a new `updateEmergencyRequest` service method.

#### [MODIFY] [hospital_service.dart](file:///C:/Users/avata/MedAidConnect/frontend/lib/services/hospital_service.dart)
- Implement `updateEmergencyRequest(String id, ...)` to perform a `PATCH` request to the backend.
- Update `getHospitalDashboardStats` to use the new backend `dashboard_stats` endpoint.

#### [MODIFY] [hospital_emergency_detail_screen.dart](file:///C:/Users/avata/MedAidConnect/frontend/lib/screens/hospital/hospital_emergency_detail_screen.dart)
- Add an **"Edit Case"** button (pencil icon) in the AppBar or as a floating action button.
- Logic: Only show the button if the case status allows for editing.

### 4. Frontend: Dashboard Synchronization

#### [MODIFY] [hospital_dashboard_screen.dart](file:///C:/Users/avata/MedAidConnect/frontend/lib/screens/hospital/hospital_dashboard_screen.dart)
- Update the "Total Raised" card to display the exact value returned by the backend stats API.

## Verification Plan

### Manual Verification
1.  **Sync Check**: Log in as a Hospital Admin. Verify that the **Dashboard Total** and **Profile Total** match exactly.
2.  **Edit Flow**: Open an existing `PENDING` case. Click "Edit", change the patient name, and save. Verify the update is reflected in the list and on the backend.
3.  **Security Check**: Verify that a hospital admin **cannot** edit a case belonging to a different hospital.
