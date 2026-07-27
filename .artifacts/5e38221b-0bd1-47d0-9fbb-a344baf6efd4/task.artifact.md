# Task List: Treatment Recovery Stories

- [x] **Backend: Data Model Updates**
    - [x] Add `recovery_image` and `thank_you_note` to `EmergencyRequest` in `emergency/models.py`
- [x] **Backend: Notification Payload Enhancement**
    - [x] Update `send_notification` in `notifications/services.py` to support `extra_data`
- [x] **Backend: Settlement Logic**
    - [x] Update `EmergencySettlementView` in `emergency/views.py` to handle rich media and WebSocket broadcast
- [x] **Frontend: Service Layer**
    - [x] Refactor `settleEmergency` in `hospital_service.dart` for file upload
- [x] **Frontend: Hospital UI**
    - [x] Enhance `EmergencySettlementScreen` with image picker and thank you note field
- [x] **Frontend: Donor UI**
    - [x] Implement "Impact Celebration Dialog" in `MainNavigationScreen` for real-time recovery alerts
- [x] **Verification**
    - [x] Verify end-to-end settlement flow with photo and notification
