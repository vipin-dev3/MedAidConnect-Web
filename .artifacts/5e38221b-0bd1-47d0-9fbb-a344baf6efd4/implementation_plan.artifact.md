# Implementation Plan: Treatment Recovery Stories

This plan implements a "Recovery Story" feature where hospitals can upload a "Thank You" note and a recovery photo upon settling an emergency case. This rich content is then pushed in real-time via WebSockets to all donors who supported the case, providing them with "Emotional ROI."

## Proposed Changes

### ⚙️ Backend (Django)

#### [MODIFY] [emergency/models.py](file:///C:/Users/avata/MedAidConnect/emergency/models.py)
- Add `recovery_image = models.ImageField(upload_to="recovery_stories/", null=True, blank=True)` to `EmergencyRequest`.
- Add `thank_you_note = models.TextField(blank=True, default="")` to `EmergencyRequest`.

#### [MODIFY] [emergency/views.py](file:///C:/Users/avata/MedAidConnect/emergency/views.py)
- Update `EmergencySettlementView` to:
    - Support `multipart/form-data` for image uploads.
    - Save the `recovery_image` and `thank_you_note`.
    - Include the image URL and thank you note in the real-time notification payload sent to donors.

#### [MODIFY] [notifications/services.py](file:///C:/Users/avata/MedAidConnect/notifications/services.py)
- Update `send_notification` to accept an optional `metadata` or `extra_data` dictionary to pass image URLs and other rich content to the WebSocket.

---

### 📱 Frontend (Flutter)

#### [MODIFY] [hospital_service.dart](file:///C:/Users/avata/MedAidConnect/frontend/lib/services/hospital_service.dart)
- Update `settleEmergency` to accept a `File? recoveryImage` and use `FormData` for the request.

#### [MODIFY] [emergency_settlement_screen.dart](file:///C:/Users/avata/MedAidConnect/frontend/lib/screens/hospital/emergency_settlement_screen.dart)
- Add an image picker to allow hospitals to upload a recovery photo.
- Add a field for the "Thank You" note (can reuse or rename the treatment summary field).

#### [MODIFY] [main_navigation_screen.dart](file:///C:/Users/avata/MedAidConnect/frontend/lib/screens/main/main_navigation_screen.dart) (or shared listener)
- Update the WebSocket message handler to detect "RECOVERY_STORY" events.
- Implement a rich "Impact Dialog" that pops up for donors, displaying the patient's recovery photo, the thank you note, and a "Share Impact" button.

---

## 🛡️ Emotional ROI Workflow
1. **Hospital**: Submits treatment summary + Photo + Thank you note.
2. **Backend**: Saves data, marks case as `CLOSED`.
3. **WebSocket**: Broadcasts to all unique donors of that case: `{ type: "RECOVERY", patient: "Name", image: "...", note: "..." }`.
4. **Donor App**: Instantly shows a celebratory popup with the recovery story.

## Verification Plan

### Manual Verification
1. **Hospital Side**:
    - Select an approved/funded case.
    - Fill in the recovery summary, note, and upload a photo.
    - Submit and verify success snackbar.
2. **Donor Side**:
    - Have the donor account logged in on a second device.
    - Verify that as soon as the hospital submits, the donor receives a rich popup with the photo and note.
    - Verify the story is also accessible in the donor's impact history.
