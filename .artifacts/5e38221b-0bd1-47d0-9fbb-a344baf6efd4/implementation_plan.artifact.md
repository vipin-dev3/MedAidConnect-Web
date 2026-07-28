# Implementation Plan: Fix Google SSO & Network Connectivity

This plan addresses the non-working Google SSO by resolving a critical URL syntax error and improving the backend's robustness for social authentication.

## User Review Required

> [!CAUTION]
> **Syntax Error Detected**: I noticed a space in your `baseUrl` (`http:// 10.176...`). This space makes the URL invalid and will cause all network requests from the app to fail immediately. I will fix this first.

> [!IMPORTANT]
> **SHA-1 Fingerprint**: For Google Login to work on a physical device, you must ensure that your local machine's **SHA-1 fingerprint** is added to the Firebase/Google Cloud Console.
> 1. Run `keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android -keypass android`
> 2. Copy the SHA-1 and add it to your project settings in the [Google Cloud Console](https://console.cloud.google.com/).

## Proposed Changes

### 📱 Frontend (Flutter)

#### [MODIFY] [api_constants.dart](file:///C:/Users/avata/MedAidConnect/frontend/lib/core/constants/api_constants.dart)
- Remove the accidental space in the `baseUrl` string.

#### [MODIFY] [auth_service.dart](file:///C:/Users/avata/MedAidConnect/frontend/lib/services/auth_service.dart)
- Add enhanced logging to capture the exact error message returned by the backend during Google SSO.

---

### ⚙️ Backend (Django)

#### [MODIFY] [google_auth_view.py](file:///C:/Users/avata/MedAidConnect/accounts/google_auth_view.py)
- **Username Safety**: Implement a collision-resistant username generator (email prefix + random suffix) to prevent `IntegrityError` if two people have similar email names.
- **Enhanced Validation**: Add try-except blocks to catch and log specific Google API verification errors.

## Verification Plan

### Manual Verification
1. **Connectivity Test**: Open the app and try a standard login or registration to verify that fixing the `baseUrl` restored basic connectivity.
2. **SSO Test**: Tap "Continue with Google" and monitor the terminal for:
    - Successful token verification.
    - Automatic user creation in the `DONOR` role.
3. **Log Check**: Verify that `GOOGLE LOGIN SUCCESSFUL` appears in the Flutter debug console.
