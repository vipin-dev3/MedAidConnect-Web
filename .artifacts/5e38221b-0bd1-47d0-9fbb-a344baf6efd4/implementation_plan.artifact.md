# Implementation Plan: Navigation Refinement & UUID Cleanup

This plan addresses the UI issue where hospital UUIDs were displayed instead of names, and improves the navigation experience by preventing accidental app exits and ensuring smooth transitions.

## User Review Required

> [!IMPORTANT]
> **Back Button Behavior**: I will implement a "Double Tap to Exit" or "Switch to Home Tab" logic on the main dashboards. This prevents the app from closing immediately when the user is on a secondary tab or accidentally presses back.
> **Transitions**: I will add a standardized page transition theme to the entire app for a more premium, "smooth" feel.

## Proposed Changes

### 🛡️ Dashboard Navigation (Prevent Accidental Exit)

#### [MODIFY] [main_navigation_screen.dart](file:///C:/Users/avata/MedAidConnect/frontend/lib/screens/main/main_navigation_screen.dart)
- Wrap the `Scaffold` with `PopScope`.
- Logic: If `currentIndex != 0`, pressing back will switch to index 0. If `currentIndex == 0`, show a snackbar "Press back again to exit".

#### [MODIFY] [hospital_dashboard_screen.dart](file:///C:/Users/avata/MedAidConnect/frontend/lib/screens/hospital/hospital_dashboard_screen.dart)
#### [MODIFY] [review_dashboard_screen.dart](file:///C:/Users/avata/MedAidConnect/frontend/lib/screens/review/review_dashboard_screen.dart)
#### [MODIFY] [super_admin_dashboard_screen.dart](file:///C:/Users/avata/MedAidConnect/frontend/lib/screens/admin/super_admin_dashboard_screen.dart)
- Wrap with `PopScope` to require a double-tap (or confirmation) before exiting the app from the root dashboard.

---

### 🎨 Visual Smoothness

#### [MODIFY] [app_theme.dart](file:///C:/Users/avata/MedAidConnect/frontend/lib/core/theme/app_theme.dart)
- Add `pageTransitionsTheme` to `ThemeData`.
- Use `CupertinoPageTransitionsBuilder` or `SharedAxisPageTransitionsBuilder` for a consistent, high-quality transition effect across Android and iOS.

---

### 🧹 Final UUID Cleanup (Donor View)

#### [MODIFY] [profile_screen.dart](file:///C:/Users/avata/MedAidConnect/frontend/lib/screens/profile/profile_screen.dart)
- Ensure `item.hospital` used in the impact history card displays the name. (The model already handles this, but I'll verify the field usage).

## Verification Plan

### Manual Verification
1. **UUID Check**: Open the Review Console and Donor Impact history; verify "City General Hospital" (example) appears instead of "dfd252e0...".
2. **Back Button (Tabs)**: Go to the "Emergencies" tab -> Press back -> Verify it switches to "Home" instead of exiting.
3. **Back Button (Exit)**: On "Home" tab -> Press back -> Verify snackbar appears. Press back again -> Verify app exits.
4. **Transitions**: Navigate between screens and observe the animation smoothness.
