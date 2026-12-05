import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/data/media_gallery.dart';
import '../../core/providers.dart';
import '../../design_system/tokens.dart';
import '../albums/application/albums_controller.dart';
import '../albums/application/media_providers.dart';
import '../albums/ui/album_list_screen.dart';
import '../camera/application/camera_notifier.dart';
import '../camera/ui/camera_view.dart';
import '../settings/application/billing_controller.dart';
import '../settings/ui/settings_screen.dart';

/// Picks the phone or foldable layout and releases the camera while the app
/// is in the background.
class HomeShell extends ConsumerStatefulWidget {
  const HomeShell({super.key});

  @override
  ConsumerState<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends ConsumerState<HomeShell> with WidgetsBindingObserver {
  /// Foldable only: album list shown as the left pane (reference 16).
  bool _splitList = false;

  /// Gallery change events come in bursts (one per file); handle them once.
  Timer? _changeDebounce;

  // Kept from initState: ref must not be used in dispose().
  late final MediaGallery _gallery;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _gallery = ref.read(mediaGalleryProvider);
    // V15/V16 — import device gallery folders (first run turns on recent ones).
    Future.microtask(() {
      // Re-checks the Play purchase (premium on/off) once per launch.
      ref.read(billingProvider);
      ref.read(albumsProvider.notifier).syncWithGallery();
      _watchGallery();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _changeDebounce?.cancel();
    _gallery.unwatch();
    super.dispose();
  }

  /// V21 — live sync while the app is open: photos taken or deleted in other
  /// apps update counts, thumbnails and album lists right away.
  void _watchGallery() {
    _gallery.watch(() {
      _changeDebounce?.cancel();
      _changeDebounce = Timer(const Duration(milliseconds: 600), _onGalleryChanged);
    });
  }

  Future<void> _onGalleryChanged() async {
    if (!mounted) return;
    await ref.read(albumsProvider.notifier).syncWithGallery();
    if (mounted) refreshMediaFrom(ref);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final camera = ref.read(cameraProvider.notifier);
    switch (state) {
      case AppLifecycleState.resumed:
        camera.start();
        _watchGallery();
        // Catch up on what changed while the app was away.
        _onGalleryChanged();
      case AppLifecycleState.inactive:
        // A system dialog (e.g. trash confirmation) is on top: keep watching.
        camera.stop();
      case AppLifecycleState.hidden:
      case AppLifecycleState.paused:
        camera.stop();
        _gallery.unwatch();
      case AppLifecycleState.detached:
        break;
    }
  }

  void _openSettings() {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const SettingsScreen()));
  }

  void _pushAlbumList() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => AlbumListScreen(onOpenSettings: _openSettings)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final expanded = constraints.maxWidth >= AppSize.expandedBreakpoint;
        if (!expanded) {
          return CameraView(expanded: false, onOpenAlbums: _pushAlbumList, onOpenSettings: _openSettings);
        }
        // Phone held sideways: side-controls layout, but the album list
        // opens full screen (half of a 360 dp tall screen is too small).
        final shortScreen = constraints.maxHeight < AppSize.splitMinHeight;
        if (shortScreen) {
          return CameraView(expanded: true, onOpenAlbums: _pushAlbumList, onOpenSettings: _openSettings);
        }
        if (_splitList) {
          return Row(
            children: [
              Expanded(
                child: AlbumListScreen(
                  onOpenSettings: _openSettings,
                  onClose: () => setState(() => _splitList = false),
                ),
              ),
              Expanded(
                child: CameraView(
                  expanded: false,
                  onOpenAlbums: () => setState(() => _splitList = false),
                  onOpenSettings: _openSettings,
                ),
              ),
            ],
          );
        }
        return CameraView(
          expanded: true,
          onOpenAlbums: () => setState(() => _splitList = true),
          onOpenSettings: _openSettings,
        );
      },
    );
  }
}
