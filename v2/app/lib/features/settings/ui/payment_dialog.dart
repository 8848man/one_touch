import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/domain/album_rules.dart';
import '../../../design_system/design_system.dart';
import '../../../l10n/l10n.dart';
import '../application/billing_controller.dart';
import '../application/settings_providers.dart';

/// Premium purchase dialog (screens.md §6-1). Buys / restores through
/// Google Play ([billingProvider]); closes itself once premium is on.
Future<void> showPaymentDialog(BuildContext context) {
  return showDialog<void>(
    context: context,
    barrierColor: AppColors.scrim,
    builder: (ctx) => const _PaymentDialog(),
  );
}

/// Localized text for a [BillingMessage].
String billingMessageText(AppLocalizations l10n, BillingMessage message, {bool isIOS = false}) {
  return switch (message) {
    BillingMessage.purchased => l10n.purchaseDone,
    BillingMessage.pending => l10n.purchasePending,
    BillingMessage.failed => l10n.purchaseFailed,
    BillingMessage.restored => l10n.restoreDone,
    BillingMessage.nothingToRestore => l10n.restoreNone,
    BillingMessage.storeUnavailable => isIOS ? l10n.iosStoreUnavailable : l10n.storeUnavailable,
  };
}

class _PaymentDialog extends ConsumerWidget {
  const _PaymentDialog();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final billing = ref.watch(billingProvider);
    final notifier = ref.read(billingProvider.notifier);
    final owned = ref.watch(premiumProvider) && ref.read(premiumProvider.notifier).owned;
    ref.listen<BillingState>(billingProvider, (previous, next) {
      final message = next.message;
      if (message == null || next.messageTick == previous?.messageTick) return;
      showAppToast(context, billingMessageText(l10n, message, isIOS: Platform.isIOS));
      if (message == BillingMessage.purchased || message == BillingMessage.restored) {
        Navigator.of(context).maybePop();
      }
    });
    return Dialog(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.l)),
      insetPadding: const EdgeInsets.symmetric(horizontal: AppSpace.xl, vertical: AppSpace.xl),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(AppSpace.xl, AppSpace.xl, AppSpace.xl, AppSpace.m),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              width: 56,
              height: 56,
              alignment: Alignment.center,
              decoration: const BoxDecoration(color: AppColors.primaryTint, shape: BoxShape.circle),
              child: const Icon(Icons.workspace_premium_outlined, color: AppColors.primary, size: 30),
            ),
            const SizedBox(height: AppSpace.l),
            Text(l10n.paymentTitle, textAlign: TextAlign.center, style: AppText.dialogTitle),
            const SizedBox(height: AppSpace.s),
            Text(
              l10n.freeLimitShort(kFreeActiveAlbumLimit),
              textAlign: TextAlign.center,
              style: AppText.label.copyWith(color: AppColors.onSurfaceMuted),
            ),
            const SizedBox(height: AppSpace.l),
            _Benefit(text: l10n.benefitUnlimited),
            _Benefit(text: l10n.benefitAllChips),
            const SizedBox(height: AppSpace.l),
            Container(
              padding: const EdgeInsets.all(AppSpace.l),
              decoration: BoxDecoration(
                color: AppColors.primaryTint,
                border: Border.all(color: AppColors.primary),
                borderRadius: BorderRadius.circular(AppRadius.m),
              ),
              child: Row(
                children: [
                  Expanded(child: Text(l10n.premium, style: AppText.body.copyWith(fontWeight: FontWeight.w600))),
                  const SizedBox(width: AppSpace.s),
                  const Flexible(child: PremiumPriceTag()),
                ],
              ),
            ),
            const SizedBox(height: AppSpace.l),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                minimumSize: const Size.fromHeight(48),
                shape: const StadiumBorder(),
              ),
              onPressed: owned || billing.busy ? null : notifier.buy,
              child: billing.busy
                  ? const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : Text(owned ? l10n.premiumOwned : l10n.payNow),
            ),
            const SizedBox(height: AppSpace.s),
            // Shown before paying, as the terms promise (청약철회 제한 안내).
            Text(
              Platform.isIOS ? l10n.iosPurchaseNotice : l10n.purchaseNotice,
              textAlign: TextAlign.center,
              style: AppText.caption,
            ),
            const SizedBox(height: AppSpace.xs),
            // Side by side when they fit, stacked with large text sizes.
            OverflowBar(
              alignment: MainAxisAlignment.spaceBetween,
              overflowAlignment: OverflowBarAlignment.center,
              children: [
                TextButton(
                  style: TextButton.styleFrom(foregroundColor: AppColors.onSurfaceMuted),
                  onPressed: billing.busy ? null : notifier.restore,
                  child: Text(l10n.restorePurchase),
                ),
                TextButton(
                  style: TextButton.styleFrom(foregroundColor: AppColors.onSurface),
                  onPressed: () => Navigator.pop(context),
                  child: Text(l10n.close),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Benefit extends StatelessWidget {
  const _Benefit({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpace.xs),
      child: Row(
        children: [
          const Icon(Icons.check_circle, size: 18, color: AppColors.primary),
          const SizedBox(width: AppSpace.s),
          Expanded(child: Text(text, style: AppText.body)),
        ],
      ),
    );
  }
}

/// Sale price: "50% 할인" badge, the regular price struck through, then the
/// price actually charged (9,800원 → 4,900원).
class PremiumPriceTag extends ConsumerWidget {
  const PremiumPriceTag({super.key, this.alignment = CrossAxisAlignment.end});

  final CrossAxisAlignment alignment;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final storePrice = ref.watch(billingProvider.select((b) => b.product?.price));
    final end = alignment == CrossAxisAlignment.end;
    if (Platform.isIOS) {
      return Text(
        storePrice ?? l10n.iosStoreUnavailable,
        textAlign: end ? TextAlign.end : TextAlign.start,
        style: AppText.title.copyWith(color: AppColors.primary, fontWeight: FontWeight.w700),
      );
    }
    // The Android fallback price is shown until Google Play answers.
    final price = storePrice ?? l10n.premiumPrice;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: alignment,
      children: [
        Wrap(
          alignment: end ? WrapAlignment.end : WrapAlignment.start,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpace.xs,
          runSpacing: 2,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(AppRadius.pill),
              ),
              child: Text(
                l10n.saleBadge,
                style: AppText.caption.copyWith(color: Colors.white, fontWeight: FontWeight.w700),
              ),
            ),
            Text(
              l10n.premiumOriginalPrice,
              style: AppText.label.copyWith(
                color: AppColors.onSurfaceMuted,
                decoration: TextDecoration.lineThrough,
                decorationColor: AppColors.onSurfaceMuted,
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          price,
          textAlign: end ? TextAlign.end : TextAlign.start,
          style: AppText.title.copyWith(color: AppColors.primary, fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}
