import 'package:flutter/material.dart';
import '../../services/websocket_service.dart';
import '../../services/auth_service.dart';

class LifecycleManager extends StatefulWidget {
  final Widget child;
  const LifecycleManager({super.key, required this.child});

  @override
  State<LifecycleManager> createState() => _LifecycleManagerState();
}

class _LifecycleManagerState extends State<LifecycleManager> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    debugPrint("APP LIFECYCLE STATE: $state");
    if (state == AppLifecycleState.resumed) {
      _handleAppResumed();
    }
  }

  Future<void> _handleAppResumed() async {
    final bool loggedIn = await AuthService().isLoggedIn();
    if (loggedIn) {
      debugPrint("LIFECYCLE: App resumed, reconnecting services...");
      WebSocketService().connect();
      // Optional: Add logic here to refresh active dashboard data if needed
    }
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}
