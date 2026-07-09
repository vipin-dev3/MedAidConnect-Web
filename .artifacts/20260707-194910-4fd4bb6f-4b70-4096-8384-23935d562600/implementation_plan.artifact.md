# Implementation Plan - Fix OCR Accuracy & Review Console

Improving the precision of AI data extraction and resolving the empty list issue in the Review Console.

## Proposed Changes

### 1. Improve OCR Parsing & Scoring (Backend)

#### [ocr/parser.py](file:///C:/Users/avata/MedAidConnect/ocr/parser.py)
- **Patient Name**: Improve regex to handle "Arjun" being missed or noise like "INFORMATION". Use a more flexible name pattern.
- **Amount**:
    - Implement `is_phone_number` check to exclude 10-digit numbers from amount extraction.
    - Improve "Total Amount" targeting.
- **Scoring**: Update `calculate_score` to accept `form_data` and perform a comparison (Name match, Amount match) rather than just presence.

#### [ocr/services.py](file:///C:/Users/avata/MedAidConnect/ocr/services.py)
- Pass `form_data` to `calculate_score` so the "Match Score" reflects actual data integrity.

---

### 2. Debug & Fix Review Console (Frontend)

#### [admin_service.dart](file:///C:/Users/avata/MedAidConnect/frontend/lib/services/admin_service.dart)
- Add `debugPrint` to `getReviewAnalyticsQueue` to log the status, response status code, and data length. This will help identify if the issue is API-related, authorization-related, or parsing-related.

#### [review_dashboard_screen.dart](file:///C:/Users/avata/MedAidConnect/frontend/lib/screens/review/review_dashboard_screen.dart)
- Add a SnackBar to display the error message if `_loadAllStats` fails, instead of silently showing an empty list.

## Verification Plan

### Manual Verification
- **Test OCR**:
    1. Upload the provided "City General Hospital" document.
    2. Verify **Patient Name** is "Arjun Patel".
    3. Verify **Amount** is "26,800.00" (ignoring the phone number).
    4. Verify **Match Score** is close to 100% when data matches the form.
- **Test Review Console**:
    1. Log in as `reviewadmin`.
    2. Check the "Pending" tab.
    3. Verify "Arjun Patel" case appears in the list.
    4. If it still doesn't appear, check the debug logs for the logged error.
