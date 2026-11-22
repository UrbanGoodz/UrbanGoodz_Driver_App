import 'package:android_intent_plus/android_intent.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Shown once, the first time a driver goes online or starts a route. Doze
/// mode can widen the gap between location pings to several minutes once the
/// screen has been off a while, even with the foreground service running -
/// exempting the app from battery optimization keeps that gap closer to the
/// configured interval. Declining is never blocking; the driver can proceed
/// either way.
Future<void> offerBatteryOptimizationExemption(BuildContext context) async {
  final prefs = await SharedPreferences.getInstance();
  const key = 'battery_optimization_prompt_shown';
  if (prefs.getBool(key) == true) return;
  await prefs.setBool(key, true);

  if (!context.mounted) return;
  final allow = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Keep location updates reliable'),
      content: const Text(
        'Android may pause location updates a few minutes after your '
        'screen turns off to save battery. Letting Urban Goodz run '
        'without battery optimization keeps your location current for '
        'dispatch. You can skip this and continue either way.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: const Text('Not now'),
        ),
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(true),
          child: const Text('Open Settings'),
        ),
      ],
    ),
  );

  if (allow == true) {
    const intent = AndroidIntent(
      action: 'android.settings.IGNORE_BATTERY_OPTIMIZATION_SETTINGS',
    );
    try {
      await intent.launch();
    } catch (_) {
      // Some OEM builds (or non-Android platforms in tests) don't expose
      // this settings screen; there's nothing useful to recover into.
    }
  }
}
