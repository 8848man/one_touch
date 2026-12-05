import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:folderssok/design_system/design_system.dart';

// Replaces the default counter test from `flutter create`, which referenced a
// MyApp widget that does not exist in this project.
void main() {
  testWidgets('album chip bar marks the selected album and reports taps', (tester) async {
    String? tapped;
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(
          backgroundColor: AppColors.cameraSurface,
          body: Center(
            child: AlbumChipBar(
              items: const [
                AlbumChipItem(id: 'a', label: 'trip'),
                AlbumChipItem(id: 'b', label: 'work'),
              ],
              selectedId: 'a',
              onSelected: (id) => tapped = id,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('trip'), findsOneWidget);
    await tester.tap(find.text('work'));
    expect(tapped, 'b');
  });

  testWidgets('selected chip is centered again after the text size changes', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    Widget app(double scale) => MaterialApp(
          theme: buildAppTheme(),
          home: Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)),
              child: Scaffold(
                backgroundColor: AppColors.cameraSurface,
                body: Center(
                  child: AlbumChipBar(
                    items: const [
                      AlbumChipItem(id: 'a', label: 'travel'),
                      AlbumChipItem(id: 'b', label: 'workworkwork'),
                      AlbumChipItem(id: 'c', label: 'family'),
                      AlbumChipItem(id: 'd', label: 'receipts'),
                    ],
                    selectedId: 'c',
                    onSelected: (_) {},
                  ),
                ),
              ),
            ),
          ),
        );
    double offCenter() => (tester.getCenter(find.text('family')).dx - 180).abs();

    await tester.pumpWidget(app(1));
    await tester.pumpAndSettle();
    expect(offCenter(), lessThan(1));

    await tester.pumpWidget(app(1.6));
    await tester.pumpAndSettle();
    expect(offCenter(), lessThan(1));
  });
}
