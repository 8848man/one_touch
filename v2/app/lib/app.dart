import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'design_system/design_system.dart';
import 'features/settings/application/settings_providers.dart';
import 'features/shell/home_shell.dart';
import 'features/shell/permission_gate.dart';
import 'l10n/l10n.dart';


class OneTouchApp extends ConsumerWidget {
  const OneTouchApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeProvider);
    final textScale = ref.watch(textScaleProvider);
    return MaterialApp(
      // Shown in the recent-apps screen. Per-language names come from the
      // `appName` message; the home screen name is res/values*/strings.xml.
      onGenerateTitle: (context) => context.l10n.appName,
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      // Languages: ko (source), en, ja, zh-Hans. Null [locale] follows the
      // phone; unsupported phone languages fall back to English.
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: locale,
      localeListResolutionCallback: resolveAppLocale,
      builder: (context, child) {
        final media = MediaQuery.of(context);
        return MediaQuery(
          data: media.copyWith(
            textScaler: AppTextScaler(base: media.textScaler, factor: textScale, maxScale: kMaxTextScale),
          ),
          child: child!,
        );
      },
      home: const PermissionGate(child: HomeShell()),
    );
  }
}
