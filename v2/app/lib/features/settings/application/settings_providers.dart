import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../../core/providers.dart';

/// Premium = bought on Google Play (cached, see BillingController), or —
/// in debug builds only — the "프리미엄 체험 (테스트)" switch.
class PremiumNotifier extends Notifier<bool> {
  @override
  bool build() {
    final prefs = ref.read(appPrefsProvider);
    return prefs.premiumOwned || (kPremiumTrialEnabled && prefs.premium);
  }

  /// Debug-only test switch.
  Future<void> setPremium(bool value) async {
    if (!kPremiumTrialEnabled) return;
    await ref.read(appPrefsProvider).setPremium(value);
    state = build();
  }

  /// Result of a Play purchase / ownership check.
  Future<void> setOwned(bool owned) async {
    await ref.read(appPrefsProvider).setPremiumOwned(owned);
    state = build();
  }

  bool get owned => ref.read(appPrefsProvider).premiumOwned;
}

/// The test switch exists only in debug builds, never in a Play release.
const bool kPremiumTrialEnabled = kDebugMode;

final premiumProvider = NotifierProvider<PremiumNotifier, bool>(PremiumNotifier.new);

final appVersionProvider = FutureProvider<String>((ref) async {
  final info = await PackageInfo.fromPlatform();
  return '${info.version} (${info.buildNumber})';
});

/// App language chosen in Settings; null follows the phone (screens.md §5).
class LocaleNotifier extends Notifier<Locale?> {
  @override
  Locale? build() {
    final code = ref.read(appPrefsProvider).localeCode;
    return code == null ? null : Locale(code);
  }

  Future<void> setLanguage(String? code) async {
    state = code == null ? null : Locale(code);
    await ref.read(appPrefsProvider).setLocaleCode(code);
  }
}

final localeProvider = NotifierProvider<LocaleNotifier, Locale?>(LocaleNotifier.new);

/// Text size steps in Settings, multiplied with the phone's text size.
const kTextScaleSteps = <double>[0.85, 1.0, 1.15, 1.3];

/// Upper bound for phone size × app size, so layouts stay usable.
const double kMaxTextScale = 1.6;

/// Camera screen controls sit in fixed-size bars; they grow less.
const double kMaxCameraTextScale = 1.3;

class TextScaleNotifier extends Notifier<double> {
  @override
  double build() {
    final saved = ref.read(appPrefsProvider).textScale;
    return kTextScaleSteps.contains(saved) ? saved : 1.0;
  }

  Future<void> setScale(double value) async {
    state = value;
    await ref.read(appPrefsProvider).setTextScale(value);
  }
}

final textScaleProvider = NotifierProvider<TextScaleNotifier, double>(TextScaleNotifier.new);
