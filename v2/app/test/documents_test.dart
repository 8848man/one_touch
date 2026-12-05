import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:folderssok/features/settings/ui/document_screen.dart';

void main() {
  test('every app language has a data notice; terms exist in Korean', () {
    for (final lang in ['ko', 'en', 'ja', 'zh']) {
      expect(File(DocumentScreen.dataNoticeAsset(lang)).existsSync(), isTrue, reason: lang);
    }
    expect(DocumentScreen.dataNoticeAsset('fr'), 'assets/docs/data_notice_en.md');
    expect(File(DocumentScreen.termsAsset).existsSync(), isTrue);
  });

  test('translations of the data notice keep the same sections', () {
    int headings(String lang) => parseSimpleDoc(File(DocumentScreen.dataNoticeAsset(lang)).readAsStringSync())
        .where((b) => b.kind == DocBlockKind.heading)
        .length;
    for (final lang in ['en', 'ja', 'zh']) {
      expect(headings(lang), headings('ko'), reason: lang);
    }
  });

  test('the simple document format is parsed', () {
    final blocks = parseSimpleDoc('# T\n\n## H\nText\n1. one\n- dot\n');
    expect(blocks.map((b) => b.kind), [
      DocBlockKind.title,
      DocBlockKind.heading,
      DocBlockKind.paragraph,
      DocBlockKind.numbered,
      DocBlockKind.bullet,
    ]);
    expect(blocks[3].marker, '1.');
  });

  test('terms match the app: the free limit is about albums switched on', () {
    final terms = File(DocumentScreen.termsAsset).readAsStringSync();
    expect(terms, contains('앨범을 3개까지 켜 둘 수 있습니다'));
    expect(terms, contains('4번째 이후 앨범 켜기'));
  });

  test('terms have an effective date', () {
    expect(File(DocumentScreen.termsAsset).readAsStringSync(), isNot(contains('[시행일]')));
  });

  test('the price in the terms matches the payment dialog', () {
    final terms = File(DocumentScreen.termsAsset).readAsStringSync();
    final ko = File('lib/l10n/app_ko.arb').readAsStringSync();
    expect(terms, contains('4,900원'));
    expect(ko, contains('"premiumPrice": "4,900원"'));
  });
}
