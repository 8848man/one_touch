import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:folderssok/app.dart';
import 'package:folderssok/core/data/device_services.dart';
import 'package:folderssok/core/providers.dart';
import 'package:folderssok/design_system/design_system.dart';
import 'package:folderssok/l10n/l10n.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// No permissions yet, without touching platform channels.
class _NoPermissions extends PermissionService {
  @override
  Future<PermissionSnapshot> status() async =>
      const PermissionSnapshot(camera: false, media: false, microphone: false);
}

Map<String, dynamic> _arb(String lang) =>
    jsonDecode(File('lib/l10n/app_$lang.arb').readAsStringSync()) as Map<String, dynamic>;

Set<String> _keys(Map<String, dynamic> arb) => {for (final k in arb.keys) if (!k.startsWith('@')) k};

void main() {
  test('every language has every message of the Korean source', () {
    final source = _keys(_arb('ko'));
    for (final lang in ['en', 'ja', 'zh']) {
      final keys = _keys(_arb(lang));
      expect(source.difference(keys), isEmpty, reason: '$lang is missing messages');
      expect(keys.difference(source), isEmpty, reason: '$lang has messages not in ko');
    }
  });

  test('phone languages resolve to a supported one, else English', () {
    const supported = [Locale('en'), Locale('ja'), Locale('ko'), Locale('zh')];
    expect(resolveAppLocale(const [Locale('ja', 'JP')], supported), const Locale('ja'));
    expect(resolveAppLocale(const [Locale('fr'), Locale('ko', 'KR')], supported), const Locale('ko'));
    expect(resolveAppLocale(const [Locale('zh', 'TW')], supported), const Locale('zh'));
    expect(resolveAppLocale(const [Locale('de')], supported), const Locale('en'));
    expect(resolveAppLocale(null, supported), const Locale('en'));
  });

  test('app text size multiplies the phone size and is capped', () {
    const scaler = AppTextScaler(base: TextScaler.linear(1.2), factor: 1.15, maxScale: 1.6);
    expect(scaler.scale(10), closeTo(13.8, 1e-9));
    const big = AppTextScaler(base: TextScaler.linear(2.0), factor: 1.3, maxScale: 1.6);
    expect(big.scale(10), 16);
  });

  testWidgets('the chosen language is applied app-wide', (tester) async {
    SharedPreferences.setMockInitialValues({'v2.locale': 'en'});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          permissionServiceProvider.overrideWithValue(_NoPermissions()),
        ],
        child: const OneTouchApp(),
      ),
    );
    await tester.pumpAndSettle();
    // Nothing granted yet, so the permission intro is shown.
    expect(find.text('Allow and start'), findsOneWidget);
    expect(find.text('허용하고 시작하기'), findsNothing);
  });
}
