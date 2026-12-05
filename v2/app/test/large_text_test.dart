import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:folderssok/core/domain/album.dart';
import 'package:folderssok/core/providers.dart';
import 'package:folderssok/design_system/design_system.dart';
import 'package:folderssok/core/data/device_services.dart';
import 'package:folderssok/features/albums/ui/album_list_screen.dart';
import 'package:folderssok/features/camera/ui/camera_view.dart';
import 'package:folderssok/features/settings/application/settings_providers.dart';
import 'package:folderssok/features/settings/ui/payment_dialog.dart';
import 'package:folderssok/features/settings/ui/settings_screen.dart';
import 'package:folderssok/features/shell/permission_gate.dart';
import 'package:folderssok/l10n/l10n.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _NoPermissions extends PermissionService {
  @override
  Future<PermissionSnapshot> status() async =>
      const PermissionSnapshot(camera: false, media: false, microphone: false);
}

/// Biggest phone text size (2.0) × "아주 크게" in a small 360×640 phone, in
/// every language: screens must lay out without overflow (screens.md §5).
void main() {
  Future<void> pumpScreen(WidgetTester tester, String lang, Widget screen, {Size size = const Size(360, 640)}) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final albums = [
      for (var i = 0; i < 5; i++)
        Album(
          id: 'a$i',
          folderName: 'Album $i',
          displayName: '아주긴앨범이름입니다여행사진$i',
          isVisible: i < 3,
          sortOrder: i,
          createdAt: DateTime(2026),
          relativePath: i.isEven ? 'DCIM/Album $i/' : null,
          isImported: i.isEven,
        ),
    ];
    SharedPreferences.setMockInitialValues({
      'v2.locale': lang,
      'v2.textScale': kTextScaleSteps.last,
      'v2.albums': jsonEncode([for (final a in albums) a.toJson()]),
    });
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          permissionServiceProvider.overrideWithValue(_NoPermissions()),
        ],
        child: Consumer(
          builder: (context, ref, _) => MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: ref.watch(localeProvider),
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(
                textScaler: AppTextScaler(
                  base: const TextScaler.linear(2.0),
                  factor: ref.watch(textScaleProvider),
                  maxScale: kMaxTextScale,
                ),
              ),
              child: child!,
            ),
            home: screen,
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  for (final lang in ['ko', 'en', 'ja', 'zh']) {
    testWidgets('camera screen fits with the largest text ($lang)', (tester) async {
      await pumpScreen(tester, lang, CameraView(expanded: false, onOpenAlbums: () {}, onOpenSettings: () {}));
      expect(tester.takeException(), isNull);
    });

    testWidgets('camera screen fits in landscape with the largest text ($lang)', (tester) async {
      await pumpScreen(
        tester,
        lang,
        CameraView(expanded: true, onOpenAlbums: () {}, onOpenSettings: () {}),
        size: const Size(780, 360),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('permission intro fits with the largest text ($lang)', (tester) async {
      await pumpScreen(tester, lang, const PermissionGate(child: SizedBox()));
      expect(tester.takeException(), isNull);
    });

    testWidgets('album list fits with the largest text ($lang)', (tester) async {
      await pumpScreen(tester, lang, AlbumListScreen(onOpenSettings: () {}));
      expect(tester.takeException(), isNull);
    });

    testWidgets('settings and the payment dialog fit with the largest text ($lang)', (tester) async {
      await pumpScreen(tester, lang, const SettingsScreen());
      expect(tester.takeException(), isNull);
      await tester.ensureVisible(find.byIcon(Icons.format_size));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.format_size));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      Navigator.of(tester.element(find.byType(SettingsScreen))).pop();
      await tester.pumpAndSettle();
      showPaymentDialog(tester.element(find.byType(SettingsScreen)));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }
}
