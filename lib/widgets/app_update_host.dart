import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:netyark/services/app_update/app_update_coordinator.dart';

/// Runs Play update checks on Android after first frame and on resume.
class AppUpdateHost extends StatefulWidget {
  const AppUpdateHost({super.key, required this.child});

  final Widget child;

  @override
  State<AppUpdateHost> createState() => _AppUpdateHostState();
}

class _AppUpdateHostState extends State<AppUpdateHost>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(AppUpdateCoordinator.instance.runStartupCheck());
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    AppUpdateCoordinator.instance.disposeFlexibleListener();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(AppUpdateCoordinator.instance.runResumeCheck());
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
