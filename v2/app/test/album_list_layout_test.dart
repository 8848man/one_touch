import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:folderssok/core/domain/album.dart';
import 'package:folderssok/core/providers.dart';
import 'package:folderssok/design_system/widgets/long_press.dart';
import 'package:folderssok/features/albums/ui/album_list_screen.dart';
import 'package:folderssok/l10n/l10n.dart';
import 'package:shared_preferences/shared_preferences.dart';

const double _row = 60; // AppSize.listRowHeight + row padding

/// The album list is one scroll view: "꺼 둔 앨범" follows right after the
/// last active album (no divider between the sections).
void main() {
  late SharedPreferences prefs;

  Future<void> pumpList(WidgetTester tester, {required int on, required int off, Size size = const Size(400, 800)}) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final albums = [
      for (var i = 0; i < on + off; i++)
        Album(
          id: 'a$i',
          folderName: 'F$i',
          displayName: i < on ? 'on$i' : 'off$i',
          isVisible: i < on,
          sortOrder: i,
          createdAt: DateTime(2026),
        ),
    ];
    SharedPreferences.setMockInitialValues({
      'v2.locale': 'en',
      'v2.premium': true,
      'v2.albums': jsonEncode([for (final a in albums) a.toJson()]),
    });
    prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: AlbumListScreen(onOpenSettings: () {}),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  double top(WidgetTester tester, String text) => tester.getTopLeft(find.text(text)).dy;

  testWidgets('one scroll view, no divider between the sections', (tester) async {
    await pumpList(tester, on: 5, off: 2);
    expect(find.byType(CustomScrollView), findsOneWidget);
    expect(find.byKey(const ValueKey('sectionResizeHandle')), findsNothing);
  });

  testWidgets('inactive header comes right after the last active row', (tester) async {
    await pumpList(tester, on: 5, off: 2);
    // Rows are evenly spaced, and the inactive header sits one row step
    // (minus nothing in between) under the last active row.
    expect(top(tester, 'on1') - top(tester, 'on0'), _row);
    final lastActive = top(tester, 'on4');
    final header = top(tester, 'Off');
    expect(header, greaterThan(lastActive));
    expect(header - lastActive, lessThan(_row + 30));
    expect(top(tester, 'off5'), greaterThan(header));
  });

  testWidgets('with many active albums the inactive ones are reached by scrolling', (tester) async {
    await pumpList(tester, on: 14, off: 3, size: const Size(360, 640));
    expect(find.text('off16').hitTestable(), findsNothing);
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -2000));
    await tester.pumpAndSettle();
    expect(find.text('off16').hitTestable(), findsOneWidget);
  });

  testWidgets('switching an album off moves it into the inactive part', (tester) async {
    await pumpList(tester, on: 2, off: 1);
    await tester.tap(find.byType(Switch).first);
    await tester.pumpAndSettle();
    expect(top(tester, 'on0'), greaterThan(top(tester, 'Off')));
  });

  testWidgets('dragging an active row below the "Off" header switches it off', (tester) async {
    await pumpList(tester, on: 3, off: 2);
    final handle = find.descendant(
      of: find.ancestor(of: find.text('on0'), matching: find.byType(Row)).first,
      matching: find.byIcon(Icons.drag_handle),
    );
    final gesture = await tester.startGesture(tester.getCenter(handle));
    await tester.pump(kAppLongPressTimeout + const Duration(milliseconds: 50));
    final target = tester.getCenter(find.text('off4')).dy;
    final start = tester.getCenter(handle).dy;
    for (var i = 1; i <= 10; i++) {
      await gesture.moveTo(Offset(tester.getCenter(handle).dx, start + (target - start) * i / 10));
      await tester.pump(const Duration(milliseconds: 16));
    }
    await gesture.up();
    await tester.pumpAndSettle();
    final albums = jsonDecode(prefs.getString('v2.albums')!) as List;
    final on0 = albums.firstWhere((a) => a['displayName'] == 'on0');
    expect(on0['isVisible'], isFalse);
  });
}
