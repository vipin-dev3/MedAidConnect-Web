# Implementation Plan - UI Glitch & Overflow Fixes

This plan addresses the "black background" glitch in the dashboard impact chart and the right overflow in the Transparency screen's "LIVE" indicator.

## Proposed Changes

### Dashboard
#### [donor_dashboard_screen.dart](file:///C:/Users/avata/MedAidConnect/frontend/lib/screens/home/donor_dashboard_screen.dart)
- **Impact Chart Background Fix**:
    - Explicitly set `LineChartData.backgroundColor` to `Colors.white`.
    - Update `LineTouchTooltipData` to ensure the tooltip doesn't trigger a full-screen or large-area color shift.
    - **Fixed**: Removed undefined `tooltipRoundedRadius` parameter that was causing a build failure.

### Transparency
#### [pooled_fund_screen.dart](file:///C:/Users/avata/MedAidConnect/frontend/lib/screens/welcome/pooled_fund_screen.dart)
- **Right Overflow Fix**:
    - Wrap the "Blockchain Verified Pool" text in an `Expanded` widget to ensure it doesn't push the "LIVE" indicator off-screen.
    - Ensure the `Row` has proper `MainAxisAlignment`.
    - Adjust the horizontal padding/margins to prevent pixel-level overflows.

## Verification Plan

### Manual Verification
- **Dashboard Chart**: Verify the background of the chart is clean white and the black glitch is gone.
- **Transparency Overflow**: Verify no red "overflow" banners appear on the Transparency screen.
- **Responsiveness**: Re-test on multiple screen sizes to ensure the `Expanded` text behaves correctly on smaller devices.
