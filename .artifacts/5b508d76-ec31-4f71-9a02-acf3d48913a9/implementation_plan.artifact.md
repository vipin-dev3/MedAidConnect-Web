# Hospital Approval and UI Responsiveness Fix

This plan addresses the UI overflow issue in the "Manage Hospitals" screen, adds the missing `license_file` to the frontend data model, and enables Super Admins to review and approve hospital institutions.

## User Review Required

> [!IMPORTANT]
> I will be adding an "Approve" button to the hospital management screen. Once approved, a hospital will be able to create emergency cases that can be funded.
> The license document will be viewable via a "View License" button that opens the document URL.

## Proposed Changes

### 1. Data Model Update

#### [MODIFY] [hospital_model.dart](file:///C:/Users/avata/MedAidConnect/frontend/lib/models/hospital_model.dart)
- Add `licenseFile` field to the `HospitalModel` class.
- Update `fromJson` to parse the `license_file` URL from the backend response.

### 2. UI Responsiveness Fix

#### [MODIFY] [manage_hospitals_screen.dart](file:///C:/Users/avata/MedAidConnect/frontend/lib/screens/admin/manage_hospitals_screen.dart)
- Wrap the mini-metrics ("Reg No" and "Contact") in `Expanded` widgets within the `Row` to prevent right-side overflow on smaller screens.
- Use `TextOverflow.ellipsis` to ensure long registration numbers don't break the layout.

### 3. Super Admin Approval Workflow

#### [MODIFY] [admin_edit_hospital_screen.dart](file:///C:/Users/avata/MedAidConnect/frontend/lib/screens/admin/admin_edit_hospital_screen.dart)
- **Document Viewer**: Add a section to show the status of the "Medical License" with a button to "View Document" using `url_launcher`.
- **Approval Actions**: Add an "Approve Institution" button (visible only if `verified` is false).
- **Implementation**: Connect the button to a new `approveHospital` method in `AdminService`.

#### [MODIFY] [admin_service.dart](file:///C:/Users/avata/MedAidConnect/frontend/lib/services/admin_service.dart)
- Implement `approveHospital(String id)` and `rejectHospital(String id)` methods that call the backend endpoints (`/hospitals/{id}/approve/` and `/hospitals/{id}/reject/`).

## Verification Plan

### Manual Verification
1.  **Layout Check**: Open "Manage Hospitals" on a device and verify that "St. Mary's Specialty Hospital" (and other long entries) no longer cause a pixel overflow error.
2.  **License View**: Open a hospital's management page and click "View License". Verify that it opens the browser/viewer.
3.  **Approval Flow**: Click "Approve Institution" for a pending hospital. Verify the status changes to "Verified" and a success snackbar appears.
