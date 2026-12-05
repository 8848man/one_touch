import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:photo_manager/photo_manager.dart';

import '../../../core/data/media_gallery.dart';
import '../../../core/domain/album.dart';
import '../../../core/providers.dart';
import '../../../design_system/design_system.dart';
import '../../../l10n/l10n.dart';
import '../application/albums_controller.dart';
import '../application/media_providers.dart';
import 'asset_thumbnail.dart';

/// Album media grid (screens.md §4). Long-press starts multi-select; the
/// selection can be moved to another album or sent to the trash.
class AlbumMediaScreen extends ConsumerStatefulWidget {
  const AlbumMediaScreen({super.key, required this.album});

  final Album album;

  @override
  ConsumerState<AlbumMediaScreen> createState() => _AlbumMediaScreenState();
}

class _AlbumMediaScreenState extends ConsumerState<AlbumMediaScreen> {
  final _selected = <String>{};
  bool _working = false;

  bool get _selecting => _selected.isNotEmpty;

  /// The album as it is now (it may have been renamed meanwhile).
  Album get _album {
    for (final a in ref.read(albumsProvider).albums) {
      if (a.id == widget.album.id) return a;
    }
    return widget.album;
  }

  void _toggle(AssetEntity asset) {
    setState(() {
      if (!_selected.remove(asset.id)) _selected.add(asset.id);
    });
  }

  void _clear() => setState(_selected.clear);

  List<AssetEntity> _chosen(List<AssetEntity> items) => [for (final a in items) if (_selected.contains(a.id)) a];

  void _snack(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _run(Future<void> Function() job) async {
    if (_working) return;
    setState(() => _working = true);
    try {
      await job();
    } catch (_) {
      if (mounted) _snack(context.l10n.actionFailed);
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  Future<void> _move(List<AssetEntity> items) async {
    final current = _album;
    final targets = [for (final a in ref.read(albumsProvider).albums) if (a.id != current.id) a];
    if (targets.isEmpty) {
      _snack(context.l10n.noOtherAlbum);
      return;
    }
    final target = await _pickAlbum(context, targets);
    if (target == null || !mounted) return;
    final chosen = _chosen(items);
    await _run(() async {
      final outcome = await ref.read(mediaGalleryProvider).moveAssets(chosen, target.savePath,
          sourceName: current.folderName, sourceGalleryId: current.galleryId,
          targetGalleryId: target.galleryId);
      if (!mounted) return;
      switch (outcome.status) {
        case MoveStatus.moved:
          _clear();
          refreshMediaFrom(ref);
          _snack(context.l10n.movedTo(outcome.count, target.displayName));
        case MoveStatus.empty:
          break;
        case MoveStatus.denied:
          _snack(context.l10n.moveDenied);
        case MoveStatus.unsupported:
          _snack(Platform.isIOS ? context.l10n.iosMoveUnsupported : context.l10n.moveUnsupported);
      }
    });
  }

  Future<void> _delete(List<AssetEntity> items) async {
    final chosen = _chosen(items);
    await _run(() async {
      final gallery = ref.read(mediaGalleryProvider);
      final outcome = await gallery.trash(chosen);
      var count = outcome.count;
      var permanent = false;
      if (outcome.unsupported) {
        // Android 10 and below: no trash, so confirm a permanent delete first.
        if (!mounted) return;
        final ok = await showConfirmDialog(
          context,
          title: context.l10n.deletePhotosTitle,
          message: context.l10n.deleteItemsConfirm(chosen.length),
          note: context.l10n.noTrashNote,
          confirmLabel: context.l10n.delete,
        );
        if (!ok) return;
        count = await gallery.deletePermanently(chosen);
        permanent = true;
      }
      if (!mounted || count == 0) return;
      _clear();
      refreshMediaFrom(ref);
      _snack(permanent ? context.l10n.deletedItems(count)
          : Platform.isIOS ? context.l10n.iosTrashedItems(count) : context.l10n.trashedItems(count));
    });
  }

  @override
  Widget build(BuildContext context) {
    final album = ref.watch(albumsProvider.select((s) {
      for (final a in s.albums) {
        if (a.id == widget.album.id) return a;
      }
      return widget.album;
    }));
    final media = ref.watch(albumMediaProvider(album.mediaKey));
    final items = media.valueOrNull ?? const <AssetEntity>[];
    // Drop selections whose items disappeared (moved or deleted elsewhere).
    if (media.hasValue && !media.isLoading) {
      final ids = {for (final a in items) a.id};
      _selected.removeWhere((id) => !ids.contains(id));
    }
    final allSelected = items.isNotEmpty && _selected.length == items.length;

    return PopScope(
      canPop: !_selecting,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _clear();
      },
      child: Scaffold(
        appBar: _selecting
            ? AppBar(
                backgroundColor: AppColors.primaryTint,
                leading: IconButton(icon: const Icon(Icons.close), tooltip: context.l10n.cancelSelection, onPressed: _clear),
                title: Text(context.l10n.selectedCount(_selected.length)),
                actions: [
                  TextButton(
                    onPressed: () => setState(() {
                      if (allSelected) {
                        _selected.clear();
                      } else {
                        _selected.addAll(items.map((a) => a.id));
                      }
                    }),
                    child: Text(allSelected ? context.l10n.deselectAll : context.l10n.selectAll),
                  ),
                ],
              )
            : AppBar(title: Text(album.displayName)),
        bottomNavigationBar: _selecting
            ? _SelectionBar(
                working: _working,
                onMove: () => _move(items),
                onDelete: () => _delete(items),
              )
            : null,
        body: media.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, __) => Center(child: Text(context.l10n.loadFailed, style: AppText.body)),
          data: (items) {
            if (items.isEmpty) {
              return Center(child: Text(context.l10n.noPhotos, style: AppText.body));
            }
            return GridView.builder(
              padding: const EdgeInsets.all(2),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisSpacing: 2,
                crossAxisSpacing: 2,
              ),
              itemCount: items.length,
              itemBuilder: (context, i) {
                final asset = items[i];
                final selected = _selected.contains(asset.id);
                return AppLongPressDetector(
                  onTap: _selecting
                      ? () => _toggle(asset)
                      : () => Navigator.of(context).push(
                            MaterialPageRoute<void>(builder: (_) => _MediaViewer(asset: asset)),
                          ),
                  onLongPress: () {
                    if (!selected) _toggle(asset);
                  },
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      AnimatedPadding(
                        duration: AppMotion.fast,
                        padding: EdgeInsets.all(selected ? 8 : 0),
                        child: AssetThumbnail(asset: asset, showVideoBadge: true),
                      ),
                      if (_selecting)
                        Align(
                          alignment: Alignment.topLeft,
                          child: Padding(
                            padding: const EdgeInsets.all(AppSpace.xs),
                            child: _SelectMark(selected: selected),
                          ),
                        ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _SelectMark extends StatelessWidget {
  const _SelectMark({required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: selected ? AppColors.primary : Colors.black26,
        border: Border.all(color: Colors.white, width: 1.5),
      ),
      child: selected ? const Icon(Icons.check, size: 14, color: Colors.white) : null,
    );
  }
}

class _SelectionBar extends StatelessWidget {
  const _SelectionBar({required this.working, required this.onMove, required this.onDelete});

  final bool working;
  final VoidCallback onMove;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      elevation: 8,
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.only(bottom: AppSpace.s),
        child: SizedBox(
          height: 64,
          child: working
              ? const Center(child: CircularProgressIndicator())
              : Row(
                  children: [
                    Expanded(
                      child: _BarAction(
                        icon: Icons.drive_file_move_outline,
                        label: context.l10n.moveToAlbum,
                        onTap: onMove,
                      ),
                    ),
                    Expanded(
                      child: _BarAction(
                        icon: Icons.delete_outline,
                        label: context.l10n.delete,
                        color: AppColors.primary,
                        onTap: onDelete,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

class _BarAction extends StatelessWidget {
  const _BarAction({required this.icon, required this.label, required this.onTap, this.color = AppColors.onSurface});

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color),
          const SizedBox(height: 2),
          Text(label, style: AppText.label.copyWith(color: color)),
        ],
      ),
    );
  }
}

/// Album picker for "앨범 이동".
Future<Album?> _pickAlbum(BuildContext context, List<Album> albums) {
  return showModalBottomSheet<Album>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (ctx) => SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(ctx).height * 0.6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpace.l, 0, AppSpace.l, AppSpace.s),
              child: Text(ctx.l10n.moveTargetTitle, style: AppText.title),
            ),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final a in albums)
                    ListTile(
                      leading: Icon(
                        Icons.photo_album_outlined,
                        color: a.isVisible ? AppColors.primary : AppColors.onSurfaceMuted,
                      ),
                      title: Text(a.displayName, maxLines: 1, overflow: TextOverflow.ellipsis),
                      subtitle: Platform.isIOS ? null : Text(_trimSlash(a.savePath), style: AppText.caption),
                      onTap: () => Navigator.pop(ctx, a),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

String _trimSlash(String path) => path.endsWith('/') ? path.substring(0, path.length - 1) : path;

class _MediaViewer extends StatelessWidget {
  const _MediaViewer({required this.asset});

  final AssetEntity asset;

  @override
  Widget build(BuildContext context) {
    final isVideo = asset.type == AssetType.video;
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(backgroundColor: Colors.black),
      body: Center(
        child: isVideo
            ? Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox.square(dimension: 240, child: AssetThumbnail(asset: asset, size: 480)),
                  const SizedBox(height: AppSpace.l),
                  Text(context.l10n.playInGallery, style: const TextStyle(color: Colors.white70)),
                ],
              )
            : FutureBuilder<File?>(
                future: asset.file,
                builder: (context, snapshot) {
                  final file = snapshot.data;
                  if (file == null) return const CircularProgressIndicator();
                  return InteractiveViewer(child: Image.file(file));
                },
              ),
      ),
    );
  }
}
