import 'package:flutter/foundation.dart';

class DashboardRefreshService {

  static final ValueNotifier<bool> refreshNotifier =
  ValueNotifier(false);

  static void notifyDonationSuccess() {
    refreshNotifier.value = !refreshNotifier.value;
  }
}
