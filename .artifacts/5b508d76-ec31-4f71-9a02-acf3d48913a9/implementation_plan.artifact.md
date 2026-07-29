# Standardize Case Verification Workflow and Admin Dashboard Overhaul

This plan transitions MedAidConnect to a **Manual-Override Verification Model**, where AI provides insights but never auto-approves. It also overhauls the Review Admin experience for better professionalism and data control.

## Proposed Changes

### 1. Backend: Mandatory Review Workflow

#### [MODIFY] [ocr/services.py](file:///C:/Users/avata/MedAidConnect/ocr/services.py)
- Update `evaluate_emergency_verification`:
  - Disable auto-approval logic.
  - Even if AI verification is successful (low fraud, high confidence), set the status to `UNDER_REVIEW` instead of `APPROVED`.
  - Set `review_required = True`.

#### [MODIFY] [emergency/views.py](file:///C:/Users/avata/MedAidConnect/emergency/views.py)
- Update `approve` action:
  - Add support for accepting override fields: `patient_name`, `disease`, `amount_needed`, and `doctor_name`.
  - Logic: If these fields are provided in the request, update the `EmergencyRequest` object before marking it as `APPROVED`.
  - For `doctor_name`, attempt to find a matching `Doctor` record to update the foreign key.

---

### 2. Frontend: Admin Dashboard Standardizations

#### [MODIFY] [review_dashboard_screen.dart](file:///C:/Users/avata/MedAidConnect/frontend/lib/screens/review/review_dashboard_screen.dart)
- **Top Stats Widgets**: Add 3 widgets for quick overview:
  1. **Pending Review** (Count of cases needing human eyes).
  2. **AI Confidence Avg** (Avg match score).
  3. **High Risk Flag** (Count of cases with HIGH fraud level).
- **Professional Case Cards**: Redesign cards to show diagnosis, hospital, and a clear "AI MATCH: XX%" badge.

#### [MODIFY] [verification_detail_screen.dart](file:///C:/Users/avata/MedAidConnect/frontend/lib/screens/admin/verification_detail_screen.dart)
- **Data Editing Console**: Add editable TextFields for:
  - Patient Name
  - Disease/Diagnosis
  - Requested Amount
  - Doctor Name
- **AI Debug Insight**:
  - Add a dedicated section to view "Raw OCR Extracted Text" for each document, allowing admins to verify why AI made certain decisions.
- **Workflow Update**: Update the "Verify & Approve" button to send any modified fields to the backend.

---

### 3. Frontend: Hospital UI Cleanup

#### [MODIFY] [hospital_ocr_history_screen.dart](file:///C:/Users/avata/MedAidConnect/frontend/lib/screens/hospital/hospital_ocr_history_screen.dart)
- Remove the "Debug: Raw AI Data" section to keep the institutional view clean and non-technical.

---

### 4. Data Models

#### [MODIFY] [emergency_model.dart](file:///C:/Users/avata/MedAidConnect/frontend/lib/models/emergency_model.dart)
- Update `MedicalDocumentModel` to store the `extractedText` from the OCR result.
- Update `EmergencyModel.fromJson` to correctly map this new field.

## Verification Plan

### Manual Verification
1.  **Workflow Check**: Create a new case. Verify that even with perfect AI scores, it stays in the Review Console and is **NOT** automatically visible to donors.
2.  **Edit Check**: As Review Admin, change the patient name and amount of a pending case. Approve it and verify the changes are reflected on the blockchain and in the donor list.
3.  **UI Check**: Verify the Review Dashboard shows the new stats widgets and the Hospital OCR history is clean.
4.  **Admin Debug**: Verify raw AI text is visible in the Admin Detail screen.
