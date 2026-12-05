import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/domain/album.dart';
import '../../../core/domain/album_rules.dart';
import '../../../core/providers.dart';
import '../../../design_system/design_system.dart';
import '../../../l10n/l10n.dart';
import '../../settings/ui/payment_dialog.dart';
import '../application/albums_controller.dart';
import '../application/media_providers.dart';
import 'album_name_formatter.dart';

/// "+" on the camera and the list's pill button both land here (screens.md §2, §6).
Future<Album?> showCreateAlbumFlow(BuildContext context, WidgetRef ref) async {
  final notifier = ref.read(albumsProvider.notifier);
  if (!notifier.canActivateMore) {
    await showFreeLimitDialog(context);
    return null;
  }
  final l10n = context.l10n;
  final name = await showNameInputDialog(
    context,
    title: l10n.newAlbumTitle,
    hint: l10n.albumNameHint,
    inputFormatters: const [AlbumNameFormatter()],
    validate: (value) {
      final error = notifier.validateName(value);
      return error == null ? null : albumNameErrorText(l10n, error);
    },
  );
  if (name == null) return null;
  return notifier.create(name);
}

Future<void> showFreeLimitDialog(BuildContext context) async {
  final openPlans = await showDialog<bool>(
    context: context,
    barrierColor: AppColors.scrim,
    builder: (ctx) => AlertDialog(
      scrollable: true,
      title: Text(ctx.l10n.freeLimitTitle),
      content: Text(ctx.l10n.freeLimitBody(kFreeActiveAlbumLimit), style: AppText.body),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(ctx.l10n.close)),
        TextButton(onPressed: () => Navigator.pop(ctx, true), child: Text(ctx.l10n.viewPremium)),
      ],
    ),
  );
  if (openPlans == true && context.mounted) await showPaymentDialog(context);
}

enum _DeleteChoice { removeOnly, withMedia }

/// V8/V20 — album delete. With photos in the folder the user chooses between
/// removing the album from the app only and deleting its photos too (to the
/// system trash on Android 11+). System folders such as Camera ask once more.
Future<void> confirmDeleteAlbum(BuildContext context, WidgetRef ref, Album album) async {
  final counts = await ref.read(mediaGalleryProvider).countByFolder();
  final count = counts[album.mediaKey] ?? 0;
  if (!context.mounted) return;
  final l10n = context.l10n;
  final notifier = ref.read(albumsProvider.notifier);

  if (count == 0) {
    final confirmed = await showConfirmDialog(
      context,
      title: l10n.deleteAlbumTitle,
      message: l10n.deleteAlbumConfirm(album.displayName),
      note: l10n.albumHasNoPhotos,
    );
    if (confirmed) await notifier.delete(album.id);
    return;
  }

  final choice = await showDialog<_DeleteChoice>(
    context: context,
    barrierColor: AppColors.scrim,
    builder: (ctx) => _DeleteChoiceDialog(album: album, count: count),
  );
  if (choice == null || !context.mounted) return;
  if (choice == _DeleteChoice.removeOnly) {
    await notifier.delete(album.id);
    return;
  }

  if (isSystemAlbum(album)) {
    final sure = await showConfirmDialog(
      context,
      title: l10n.deleteSureTitle,
      message: l10n.deleteSystemCount(count),
      note: l10n.deleteSystemNote(album.displayName),
      confirmLabel: l10n.delete,
    );
    if (!sure || !context.mounted) return;
  }

  final gallery = ref.read(mediaGalleryProvider);
  var removed = 0;
  var permanent = false;
  try {
    final assets = await gallery.all(album.mediaKey);
    final trashed = await gallery.trash(assets);
    removed = trashed.count;
    if (trashed.unsupported) {
      // Android 10 and below: no trash.
      if (!context.mounted) return;
      final ok = await showConfirmDialog(
        context,
        title: l10n.deletePhotosTitle,
        message: l10n.noTrashDelete(assets.length),
        confirmLabel: l10n.delete,
      );
      if (!ok) return;
      removed = await gallery.deletePermanently(assets);
      permanent = true;
    }
  } catch (_) {
    if (context.mounted) showAppToast(context, l10n.deleteFailed);
    return;
  }
  if (!context.mounted) return;
  if (removed == 0) {
    // The system confirmation was declined: keep everything.
    showAppToast(context, l10n.deleteCanceled);
    return;
  }
  await gallery.deleteEmptyAlbum(album.mediaKey, galleryId: album.galleryId);
  await notifier.delete(album.id);
  refreshMediaFrom(ref);
  if (context.mounted) {
    showAppToast(context, permanent ? l10n.deletedAlbumAndPhotos(removed)
        : Platform.isIOS ? l10n.iosDeletedAlbumTrashed(removed) : l10n.deletedAlbumTrashed(removed));
  }
}

class _DeleteChoiceDialog extends StatelessWidget {
  const _DeleteChoiceDialog({required this.album, required this.count});

  final Album album;
  final int count;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      scrollable: true,
      title: Text(l10n.deleteAlbumTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.deleteHow(album.displayName), style: AppText.body),
          const SizedBox(height: AppSpace.l),
          _ChoiceTile(
            icon: Icons.playlist_remove,
            title: l10n.removeFromAppOnly,
            subtitle: l10n.removeFromAppOnlyBody,
            onTap: () => Navigator.pop(context, _DeleteChoice.removeOnly),
          ),
          const SizedBox(height: AppSpace.s),
          _ChoiceTile(
            icon: Icons.delete_outline,
            title: l10n.deleteWithPhotos(count),
            subtitle: Platform.isIOS ? l10n.iosDeleteWithPhotosBody : l10n.deleteWithPhotosBody,
            danger: true,
            onTap: () => Navigator.pop(context, _DeleteChoice.withMedia),
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
      ],
    );
  }
}

class _ChoiceTile extends StatelessWidget {
  const _ChoiceTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.danger = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final color = danger ? AppColors.primary : AppColors.onSurface;
    return Material(
      color: danger ? AppColors.primaryTint : AppColors.inputFill,
      borderRadius: BorderRadius.circular(AppRadius.m),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.m),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpace.m),
          child: Row(
            children: [
              Icon(icon, color: color),
              const SizedBox(width: AppSpace.m),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: AppText.body.copyWith(color: color, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 2),
                    Text(subtitle, style: AppText.label.copyWith(color: AppColors.onSurfaceMuted)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Switches an album on/off; shows the free-limit dialog when blocked (V13).
Future<void> toggleAlbumVisibility(BuildContext context, WidgetRef ref, Album album, bool visible) async {
  final ok = await ref.read(albumsProvider.notifier).setVisible(album.id, visible);
  if (!ok && context.mounted) await showFreeLimitDialog(context);
}
