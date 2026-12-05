import 'package:flutter/material.dart';

import '../../../core/domain/album_rules.dart';
import '../../../design_system/tokens.dart';
import '../../../l10n/l10n.dart';
import 'payment_dialog.dart';

/// 요금제 안내 (scope.md O4). Informational only — no payment in the prototype.
Future<void> showPlansSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (ctx) => SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.zero,
        child: Padding(
        padding: const EdgeInsets.fromLTRB(AppSpace.l, 0, AppSpace.l, AppSpace.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(ctx.l10n.plansTitle, style: AppText.title),
            const SizedBox(height: AppSpace.l),
            _PlanCard(title: ctx.l10n.planFree, description: ctx.l10n.planFreeBody(kFreeActiveAlbumLimit)),
            const SizedBox(height: AppSpace.m),
            _PlanCard(
              title: ctx.l10n.premium,
              description: ctx.l10n.planPremiumBody,
              highlighted: true,
              price: const PremiumPriceTag(alignment: CrossAxisAlignment.start),
            ),
            const SizedBox(height: AppSpace.l),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                minimumSize: const Size.fromHeight(48),
                shape: const StadiumBorder(),
              ),
              onPressed: () {
                Navigator.pop(ctx);
                showPaymentDialog(context);
              },
              child: Text(ctx.l10n.startPremium),
            ),
          ],
        ),
        ),
      ),
    ),
  );
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({required this.title, required this.description, this.highlighted = false, this.price});

  final String title;
  final Widget? price;
  final String description;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpace.l),
      decoration: BoxDecoration(
        color: highlighted ? AppColors.primaryTint : AppColors.surface,
        border: Border.all(color: highlighted ? AppColors.primary : AppColors.switchOffTrack),
        borderRadius: BorderRadius.circular(AppRadius.m),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppText.body.copyWith(fontWeight: FontWeight.w600)),
          const SizedBox(height: AppSpace.xs),
          Text(description, style: AppText.label.copyWith(color: AppColors.onSurfaceMuted)),
          if (price != null) ...[const SizedBox(height: AppSpace.s), price!],
        ],
      ),
    );
  }
}
