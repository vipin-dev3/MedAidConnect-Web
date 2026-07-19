import 'package:flutter/foundation.dart';

class DashboardRefreshService {
  static final ValueNotifier<bool> refreshNotifier = ValueNotifier(false);

  // General notification for any data change (Donations, Verification, Status)
  static void triggerRefresh() {
    refreshNotifier.value = !refreshNotifier.value;
    debugPrint("GLOBAL REFRESH TRIGGERED");
  }

  static void notifyDonationSuccess() => triggerRefresh();
  static void notifyVerificationUpdate() => triggerRefresh();
}
