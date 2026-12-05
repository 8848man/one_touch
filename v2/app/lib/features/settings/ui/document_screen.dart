import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../design_system/design_system.dart';
import '../../../l10n/l10n.dart';

/// Long text documents shown from Settings (terms, data notice). The text
/// lives in `assets/docs/<name>_<lang>.md` (screens.md §5).
class DocumentScreen extends StatelessWidget {
  const DocumentScreen({super.key, required this.title, required this.asset, this.notice});

  final String title;

  /// Asset path, e.g. `assets/docs/terms_ko.md`.
  final String asset;

  /// Optional line above the document (e.g. "provided in Korean only").
  final String? notice;

  /// The data notice in the app language; Korean when a translation is missing.
  static String dataNoticeAsset(String languageCode) {
    const translated = {'ko', 'en', 'ja', 'zh'};
    final lang = translated.contains(languageCode) ? languageCode : 'en';
    return 'assets/docs/data_notice_$lang.md';
  }

  static const termsAsset = 'assets/docs/terms_ko.md';
  static const privacyPolicyAsset = 'assets/docs/privacy_policy_ko.md';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: FutureBuilder<String>(
        future: rootBundle.loadString(asset),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text(context.l10n.docLoadFailed, style: AppText.body));
          }
          final text = snapshot.data;
          if (text == null) return const Center(child: CircularProgressIndicator());
          return SelectionArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(AppSpace.l, AppSpace.m, AppSpace.l, AppSpace.xl * 2),
              children: [
                if (notice != null && notice!.isNotEmpty)
                  Container(
                    margin: const EdgeInsets.only(bottom: AppSpace.l),
                    padding: const EdgeInsets.all(AppSpace.m),
                    decoration: BoxDecoration(
                      color: AppColors.primaryTint,
                      borderRadius: BorderRadius.circular(AppRadius.m),
                    ),
                    child: Text(notice!, style: AppText.label),
                  ),
                ...parseSimpleDoc(text).map((block) => _BlockView(block: block)),
              ],
            ),
          );
        },
      ),
    );
  }
}

enum DocBlockKind { title, heading, paragraph, bullet, numbered }

class DocBlock {
  const DocBlock(this.kind, this.text, {this.marker = ''});

  final DocBlockKind kind;
  final String text;

  /// "1." for numbered items.
  final String marker;
}

final _numbered = RegExp(r'^(\d+)\.\s+(.*)$');

/// Reads the small Markdown subset the documents use: `# ` title, `## `
/// heading, `- ` bullet, `1. ` numbered item, other lines as paragraphs.
List<DocBlock> parseSimpleDoc(String source) {
  final blocks = <DocBlock>[];
  for (final raw in source.split('\n')) {
    final line = raw.trimRight();
    if (line.trim().isEmpty) continue;
    if (line.startsWith('## ')) {
      blocks.add(DocBlock(DocBlockKind.heading, line.substring(3).trim()));
    } else if (line.startsWith('# ')) {
      blocks.add(DocBlock(DocBlockKind.title, line.substring(2).trim()));
    } else if (line.startsWith('- ')) {
      blocks.add(DocBlock(DocBlockKind.bullet, line.substring(2).trim()));
    } else if (_numbered.hasMatch(line)) {
      final m = _numbered.firstMatch(line)!;
      blocks.add(DocBlock(DocBlockKind.numbered, m.group(2)!, marker: '${m.group(1)}.'));
    } else {
      blocks.add(DocBlock(DocBlockKind.paragraph, line.trim()));
    }
  }
  return blocks;
}

class _BlockView extends StatelessWidget {
  const _BlockView({required this.block});

  final DocBlock block;

  @override
  Widget build(BuildContext context) {
    const body = TextStyle(fontSize: 15, height: 1.6, color: AppColors.onSurface);
    switch (block.kind) {
      case DocBlockKind.title:
        return Padding(
          padding: const EdgeInsets.only(bottom: AppSpace.m),
          child: Text(block.text, style: AppText.title),
        );
      case DocBlockKind.heading:
        return Padding(
          padding: const EdgeInsets.only(top: AppSpace.l, bottom: AppSpace.xs),
          child: Text(block.text, style: body.copyWith(fontWeight: FontWeight.w700)),
        );
      case DocBlockKind.paragraph:
        return Padding(
          padding: const EdgeInsets.only(bottom: AppSpace.xs),
          child: Text(block.text, style: body),
        );
      case DocBlockKind.bullet:
      case DocBlockKind.numbered:
        return Padding(
          padding: const EdgeInsets.only(left: AppSpace.xs, bottom: AppSpace.xs),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: MediaQuery.textScalerOf(context).scale(24),
                child: Text(block.kind == DocBlockKind.bullet ? '•' : block.marker, style: body),
              ),
              Expanded(child: Text(block.text, style: body)),
            ],
          ),
        );
    }
  }
}
