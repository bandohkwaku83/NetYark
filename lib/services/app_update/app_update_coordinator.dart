import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:in_app_update/in_app_update.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

/// Android-only: Google Play In-App Updates (flexible download + optional dialog).
///
/// No servers or hosted config — availability comes from Play when the app was
/// installed from the Play Store.
class AppUpdateCoordinator {
  AppUpdateCoordinator._(this.navigatorKey);

  static AppUpdateCoordinator? _instance;

  static void install(GlobalKey<NavigatorState> navigatorKey) {
    _instance = AppUpdateCoordinator._(navigatorKey);
  }

  static AppUpdateCoordinator get instance => _instance!;

  final GlobalKey<NavigatorState> navigatorKey;

  static const _kSnoozeUntil = 'app_update_optional_snooze_until_ms';
  static const _kLastOptionalMs = 'app_update_last_optional_check_ms';

  bool _runInFlight = false;
  StreamSubscription<InstallStatus>? _flexSubscription;
  bool _flexListenerAttached = false;

  Future<void> runStartupCheck() => _evaluate(fromResume: false);

  Future<void> runResumeCheck() => _evaluate(fromResume: true);

  void disposeFlexibleListener() {
    _flexSubscription?.cancel();
    _flexSubscription = null;
    _flexListenerAttached = false;
  }

  Future<void> _evaluate({required bool fromResume}) async {
    if (_runInFlight || kIsWeb) return;
    if (defaultTargetPlatform != TargetPlatform.android) return;

    _runInFlight = true;
    try {
      final prefs = await SharedPreferences.getInstance();

      AppUpdateInfo playInfo;
      try {
        playInfo = await InAppUpdate.checkForUpdate();
      } catch (e) {
        debugPrint('AppUpdate: checkForUpdate failed ($e)');
        return;
      }

      final playAvailable =
          playInfo.updateAvailability == UpdateAvailability.updateAvailable;
      if (!playAvailable) return;

      final snoozeUntil = prefs.getInt(_kSnoozeUntil) ?? 0;
      if (DateTime.now().millisecondsSinceEpoch < snoozeUntil) return;

      if (fromResume) {
        final last = prefs.getInt(_kLastOptionalMs) ?? 0;
        final elapsed = DateTime.now().millisecondsSinceEpoch - last;
        if (elapsed < const Duration(minutes: 15).inMilliseconds) return;
      }

      await prefs.setInt(
          _kLastOptionalMs, DateTime.now().millisecondsSinceEpoch);

      final packageInfo = await PackageInfo.fromPlatform();

      final ctx = navigatorKey.currentContext;
      if (ctx == null || !ctx.mounted) return;

      if (playInfo.flexibleUpdateAllowed) {
        await _attachFlexibleListenerIfNeeded();
        try {
          final started = await InAppUpdate.startFlexibleUpdate();
          if (started == AppUpdateResult.success) return;
        } catch (e) {
          debugPrint('AppUpdate: startFlexibleUpdate failed ($e)');
        }
      }

      if (!ctx.mounted) return;
      await _presentOptionalUpdate(
        context: ctx,
        packageInfo: packageInfo,
        playInfo: playInfo,
      );
    } finally {
      _runInFlight = false;
    }
  }

  Future<void> _attachFlexibleListenerIfNeeded() async {
    if (_flexListenerAttached) return;
    _flexListenerAttached = true;
    await _flexSubscription?.cancel();
    _flexSubscription = InAppUpdate.installUpdateListener.listen((status) {
      if (status != InstallStatus.downloaded) return;
      final ctx = navigatorKey.currentContext;
      if (ctx == null || !ctx.mounted) return;
      ScaffoldMessenger.maybeOf(ctx)?.showSnackBar(
        SnackBar(
          content: const Text('Update downloaded. Restart to finish.'),
          action: SnackBarAction(
            label: 'Restart',
            onPressed: () {
              unawaited(InAppUpdate.completeFlexibleUpdate());
            },
          ),
        ),
      );
    });
  }

  Future<void> _presentOptionalUpdate({
    required BuildContext context,
    required PackageInfo packageInfo,
    required AppUpdateInfo playInfo,
  }) async {
    const title = 'Update available';
    const body =
        'A newer version is on Google Play with improvements and fixes.';

    await showDialog<void>(
      context: context,
      useRootNavigator: true,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text(title),
          content: const Text(body),
          actions: [
            TextButton(
              onPressed: () async {
                final prefs = await SharedPreferences.getInstance();
                await prefs.setInt(
                  _kSnoozeUntil,
                  DateTime.now()
                      .add(const Duration(hours: 24))
                      .millisecondsSinceEpoch,
                );
                if (dialogContext.mounted) Navigator.of(dialogContext).pop();
              },
              child: const Text('Later'),
            ),
            FilledButton(
              onPressed: () async {
                final playAvailable = playInfo.updateAvailability ==
                    UpdateAvailability.updateAvailable;
                if (playAvailable && playInfo.immediateUpdateAllowed) {
                  try {
                    await InAppUpdate.performImmediateUpdate();
                  } catch (e) {
                    debugPrint('AppUpdate: optional immediate ($e)');
                    await _openPlayStore(packageInfo.packageName);
                  }
                } else {
                  await _openPlayStore(packageInfo.packageName);
                }
                if (dialogContext.mounted) Navigator.of(dialogContext).pop();
              },
              child: const Text('Update'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _openPlayStore(String packageName) async {
    final market = Uri.parse('market://details?id=$packageName');
    if (await canLaunchUrl(market)) {
      await launchUrl(market, mode: LaunchMode.externalApplication);
      return;
    }
    final https = Uri.parse(
      'https://play.google.com/store/apps/details?id=$packageName',
    );
    if (await canLaunchUrl(https)) {
      await launchUrl(https, mode: LaunchMode.externalApplication);
    }
  }
}
