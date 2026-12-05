import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/domain/album_rules.dart';
import '../../../design_system/design_system.dart';
import '../../../l10n/l10n.dart';
import '../application/settings_providers.dart';
import 'document_screen.dart';
import 'legal_links.dart';
import 'plans_sheet.dart';

/// Settings (screens.md §5). Global preferences only — no camera controls,
/// no album lifecycle (sdd/feature/settings/overview.md boundary).
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final premium = ref.watch(premiumProvider);
    final version = ref.watch(appVersionProvider).valueOrNull ?? '';
    final locale = ref.watch(localeProvider);
    final textScale = ref.watch(textScaleProvider);

    void openDocument(String title, String asset, {String? notice}) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => DocumentScreen(title: title, asset: asset, notice: notice)),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settings)),
      body: ListView(
        children: [
          _Section(l10n.settingsPlanSection),
          ListTile(
            title: Text(l10n.plansTitle),
            subtitle: Text(
              ref.read(premiumProvider.notifier).owned
                  ? l10n.premiumOwned
                  : premium
                      ? l10n.premiumTrialActive
                      : l10n.freePlanSummary(kFreeActiveAlbumLimit),
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => showPlansSheet(context),
          ),
          // Debug builds only: lets testers lift the limit without paying.
          if (kPremiumTrialEnabled)
            SwitchListTile(
            title: Text(l10n.premiumTrial),
            subtitle: Text(l10n.premiumTrialBody),
            value: premium,
            onChanged: (v) => ref.read(premiumProvider.notifier).setPremium(v),
          ),
          _Section(l10n.settingsDisplaySection),
          ListTile(
            leading: const Icon(Icons.format_size),
            title: Text(l10n.fontSize),
            subtitle: Text(textScaleLabel(l10n, textScale)),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _showTextSizeSheet(context),
          ),
          ListTile(
            leading: const Icon(Icons.language),
            title: Text(l10n.language),
            subtitle: Text(locale == null ? l10n.languageSystem : (kLanguageNames[locale.languageCode] ?? '')),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _showLanguageSheet(context),
          ),
          _Section(l10n.settingsAppSection),
          ListTile(title: Text(l10n.appInfo), trailing: Text(version, style: AppText.caption)),
          // Terms and privacy policy open the published Notion pages (always
          // the latest version). Without a URL, or when no browser can open
          // it, the copy bundled in the app is shown instead.
          ListTile(
            title: Text(l10n.terms),
            trailing: const Icon(Icons.open_in_new, size: 20),
            onTap: () => openLegalPage(
              context,
              url: kTermsUrl,
              fallback: () => openDocument(l10n.terms, DocumentScreen.termsAsset, notice: l10n.termsKoreanOnly),
            ),
          ),
          ListTile(
            title: Text(l10n.privacyPolicy),
            trailing: const Icon(Icons.open_in_new, size: 20),
            onTap: () => openLegalPage(
              context,
              url: kPrivacyPolicyUrl,
              fallback: () => openDocument(
                l10n.privacyPolicy,
                DocumentScreen.privacyPolicyAsset,
                notice: l10n.termsKoreanOnly,
              ),
            ),
          ),
          ListTile(
            title: Text(l10n.contact),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _showContactDialog(context),
          ),
          ListTile(
            title: Text(l10n.dataNotice),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => openDocument(
              l10n.dataNotice,
              DocumentScreen.dataNoticeAsset(Localizations.localeOf(context).languageCode),
            ),
          ),
        ],
      ),
    );
  }
}

/// Support address shown in "문의하기" and the terms.
const kSupportEmail = 'onetouch.cam.help@gmail.com';

/// "문의하기": how to reach us, with a button that copies the address (no
/// mail app dependency).
void _showContactDialog(BuildContext context) {
  final l10n = context.l10n;
  showDialog<void>(
    context: context,
    barrierColor: AppColors.scrim,
    builder: (ctx) => AlertDialog(
      scrollable: true,
      title: Text(l10n.contact),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.contactBody, style: AppText.body),
          const SizedBox(height: AppSpace.l),
          Text(l10n.contactEmail, style: AppText.caption),
          const SizedBox(height: 2),
          SelectableText(kSupportEmail, style: AppText.body.copyWith(fontWeight: FontWeight.w600)),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () async {
            await Clipboard.setData(const ClipboardData(text: kSupportEmail));
            if (ctx.mounted) showAppToast(ctx, l10n.emailCopied);
          },
          child: Text(l10n.copyEmail),
        ),
        TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l10n.close)),
      ],
    ),
  );
}

/// Name of a text size step ("보통", "크게", …).
String textScaleLabel(AppLocalizations l10n, double scale) {
  return switch (kTextScaleSteps.indexOf(scale)) {
    0 => l10n.fontSizeSmall,
    2 => l10n.fontSizeLarge,
    3 => l10n.fontSizeXLarge,
    _ => l10n.fontSizeNormal,
  };
}

/// Text size picker with a live preview (screens.md §5).
void _showTextSizeSheet(BuildContext context) {
  showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (_) => const _TextSizeSheet(),
  );
}

class _TextSizeSheet extends ConsumerWidget {
  const _TextSizeSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final current = ref.watch(textScaleProvider);
    return SafeArea(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpace.l),
              child: Text(l10n.fontSize, style: AppText.title),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpace.l, AppSpace.xs, AppSpace.l, AppSpace.m),
              child: Text(l10n.fontSizeNote, style: AppText.label.copyWith(color: AppColors.onSurfaceMuted)),
            ),
            // The whole app (this sheet included) rescales right away, so the
            // preview shows the real result.
            Container(
              margin: const EdgeInsets.symmetric(horizontal: AppSpace.l),
              padding: const EdgeInsets.all(AppSpace.l),
              decoration: BoxDecoration(
                color: AppColors.primaryTint,
                borderRadius: BorderRadius.circular(AppRadius.m),
              ),
              child: Text(l10n.fontSizePreview, style: AppText.body),
            ),
            const SizedBox(height: AppSpace.s),
            for (final step in kTextScaleSteps)
              _OptionTile(
                label: textScaleLabel(l10n, step),
                selected: step == current,
                onTap: () => ref.read(textScaleProvider.notifier).setScale(step),
              ),
            const SizedBox(height: AppSpace.s),
          ],
        ),
      ),
    );
  }
}

/// App language picker; the first option follows the phone.
void _showLanguageSheet(BuildContext context) {
  showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (_) => const _LanguageSheet(),
  );
}

class _LanguageSheet extends ConsumerWidget {
  const _LanguageSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final current = ref.watch(localeProvider)?.languageCode;
    void pick(String? code) {
      ref.read(localeProvider.notifier).setLanguage(code);
      Navigator.pop(context);
    }

    return SafeArea(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpace.l, 0, AppSpace.l, AppSpace.s),
              child: Text(l10n.language, style: AppText.title),
            ),
            _OptionTile(label: l10n.languageSystem, selected: current == null, onTap: () => pick(null)),
            // Each language in its own script, so anyone can find theirs.
            for (final entry in kLanguageNames.entries)
              _OptionTile(label: entry.value, selected: current == entry.key, onTap: () => pick(entry.key)),
            const SizedBox(height: AppSpace.s),
          ],
        ),
      ),
    );
  }
}

/// One choice in a picker sheet; the selected one shows a check.
class _OptionTile extends StatelessWidget {
  const _OptionTile({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(label, style: AppText.body.copyWith(fontWeight: selected ? FontWeight.w600 : FontWeight.w400)),
      trailing: selected ? const Icon(Icons.check, color: AppColors.primary) : null,
      selected: selected,
      onTap: onTap,
    );
  }
}

class _Section extends StatelessWidget {
  const _Section(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpace.l, AppSpace.xl, AppSpace.l, AppSpace.s),
      child: Text(label, style: AppText.label.copyWith(color: AppColors.primary)),
    );
  }
}
