# Fix Case Settlement Workflow

The user is experiencing a 400 Bad Request error during case settlement. I will resolve this by improving error reporting in the frontend and adding robustness and logging to the backend.

## Proposed Changes

### 1. Frontend: Enhanced Error Handling & UI Styling

#### [MODIFY] [emergency_settlement_screen.dart](file:///C:/Users/avata/MedAidConnect/frontend/lib/screens/hospital/emergency_settlement_screen.dart)
- Import `ToastUtils`.
- Replace `ScaffoldMessenger` with `ToastUtils.showError` and `ToastUtils.showSuccess`.
- Update the `catch` block to properly extract the server's error message from `DioException`.
- Fix potential data type issues by ensuring `extraExpenses` is passed as a string in the service call.

#### [MODIFY] [hospital_service.dart](file:///C:/Users/avata/MedAidConnect/frontend/lib/services/hospital_service.dart)
- Explicitly convert `extraExpenses` to a string in the `FormData` to avoid serialization issues.

### 2. Backend: Robust Settlement Logic

#### [MODIFY] [emergency/views.py](file:///C:/Users/avata/MedAidConnect/emergency/views.py)
- Add explicit type casting for `extra_expenses`.
- Add server-side logging for the settlement process to help diagnose failures in production.
- Improve the `Extra Payload` construction to be more resilient.

## Verification Plan

### Manual Verification
1.  Log in as a **Hospital Admin**.
2.  Navigate to an **Approved/Funded** case.
3.  Click "Settle Case".
4.  Fill in the summary and (optionally) upload a photo.
5.  Verify that the case is successfully settled and a professional success notification appears.
6.  If it fails, observe the **Professional Error Toast** which will now show the *actual* reason from the server.
