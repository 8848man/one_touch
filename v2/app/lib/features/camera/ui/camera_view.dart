import 'dart:async';
import 'dart:math' as math;

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/domain/album_rules.dart';
import '../../../design_system/design_system.dart';
import '../../albums/application/albums_controller.dart';
import '../../albums/application/media_providers.dart';
import '../../albums/ui/album_dialogs.dart';
import '../../albums/ui/album_media_screen.dart';
import '../../albums/ui/asset_thumbnail.dart';
import '../../settings/application/settings_providers.dart';
import '../../../l10n/l10n.dart';
import '../application/camera_notifier.dart';

/// Camera screen (screens.md §1). [expanded] switches to the foldable layout
/// (screens.md §7, reference 15_galaxy_fold_expand.png).
class CameraView extends ConsumerWidget {
  const CameraView({
    super.key,
    required this.expanded,
    required this.onOpenAlbums,
    required this.onOpenSettings,
  });

  final bool expanded;
  final VoidCallback onOpenAlbums;
  final VoidCallback onOpenSettings;

  Future<void> _shutter(BuildContext context, WidgetRef ref) async {
    final error = await ref.read(cameraProvider.notifier).shutter();
    if (error != null && context.mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(cameraMessageText(context.l10n, error))));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Camera controls sit in fixed-size bars: big text sizes grow them less
    // (screens.md §5).
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: kMaxCameraTextScale,
      child: _buildContent(context, ref),
    );
  }

  Widget _buildContent(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final camera = ref.watch(cameraProvider);
    final albums = ref.watch(albumsProvider);
    final notifier = ref.read(cameraProvider.notifier);
    final locked = camera.isLocked;

    final modeToggle = ModeToggle(
      photoLabel: l10n.modePhoto,
      videoLabel: l10n.modeVideo,
      isVideo: camera.mode == CaptureMode.video,
      enabled: !locked,
      onChanged: (video) async {
        final notice = await notifier.setMode(video ? CaptureMode.video : CaptureMode.photo);
        if (notice != null && context.mounted) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(cameraMessageText(context.l10n, notice))));
        }
      },
    );
    final shutter = ShutterButton(
      shootLabel: camera.countdown != null ? l10n.cancelTimer : l10n.takePicture,
      stopLabel: l10n.stopRecording,
      recording: camera.isRecording,
      enabled: camera.isReady && albums.selected != null && !camera.isBusy,
      onPressed: () => _shutter(context, ref),
    );
    final flip = RoundIconButton(
      icon: Icons.cameraswitch_outlined,
      tooltip: l10n.switchCamera,
      onPressed: locked || camera.cameras.length < 2 ? null : notifier.switchLens,
    );
    const thumbnail = _LatestThumbnail();
    final chips = _AlbumChips(locked: locked);
    final listButton = BarIconButton(icon: Icons.format_list_bulleted, tooltip: l10n.albumList, onPressed: onOpenAlbums);
    final settingsButton = BarIconButton(icon: Icons.settings_outlined, tooltip: l10n.settings, onPressed: onOpenSettings);
    final options = <Widget>[
      BarIconButton(
        icon: switch (camera.flash) {
          CameraFlash.off => Icons.flash_off,
          CameraFlash.auto => Icons.flash_auto,
          CameraFlash.on => Icons.flash_on,
        },
        tooltip: switch (camera.flash) {
          CameraFlash.off => l10n.flashOff,
          CameraFlash.auto => l10n.flashAuto,
          CameraFlash.on => l10n.flashOn,
        },
        selected: camera.flash != CameraFlash.off,
        onPressed: camera.isRecording ? null : notifier.cycleFlash,
      ),
      BarIconButton(
        icon: switch (camera.timerSeconds) {
          3 => Icons.timer_3,
          10 => Icons.timer_10,
          _ => Icons.timer_outlined,
        },
        tooltip: camera.timerSeconds == 0 ? l10n.timerOff : l10n.timerSeconds(camera.timerSeconds),
        selected: camera.timerSeconds > 0,
        onPressed: locked ? null : notifier.cycleTimer,
      ),
      BarIconButton(
        icon: camera.showGrid ? Icons.grid_on : Icons.grid_off,
        tooltip: l10n.gridLines,
        selected: camera.showGrid,
        onPressed: notifier.toggleGrid,
      ),
    ];

    Widget content;
    if (expanded) {
      // Foldable unfolded, or a phone held sideways: controls on the sides so
      // the preview keeps as much height as possible.
      content = Scaffold(
        backgroundColor: AppColors.cameraSurface,
        body: Row(
          children: [
            SizedBox(
              width: AppSize.railWidth,
              child: SafeArea(
                right: false,
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      const SizedBox(height: AppSpace.s),
                      settingsButton,
                      listButton,
                      const SizedBox(height: AppSpace.m),
                      ...options,
                    ],
                  ),
                ),
              ),
            ),
            Expanded(
              child: Stack(
                children: [
                  const Positioned.fill(child: _Preview()),
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    child: SafeArea(
                      bottom: false,
                      left: false,
                      right: false,
                      child: Padding(
                        padding: const EdgeInsets.only(top: AppSpace.m),
                        child: Center(child: modeToggle),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: SafeArea(
                      top: false,
                      left: false,
                      right: false,
                      minimum: const EdgeInsets.only(bottom: AppSpace.s),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const _ZoomBar(),
                          const SizedBox(height: AppSpace.s),
                          chips,
                          const SizedBox(height: AppSpace.l),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(
              width: AppSize.expandedControlsWidth,
              child: SafeArea(
                left: false,
                child: LayoutBuilder(
                  // Short screens (phone in landscape) tighten the gaps.
                  builder: (context, constraints) {
                    final gap = constraints.maxHeight < 300 ? AppSpace.m : AppSpace.xl;
                    return Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [flip, SizedBox(height: gap), shutter, SizedBox(height: gap), thumbnail],
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      );
    } else {
      content = Scaffold(
        backgroundColor: AppColors.cameraSurface,
        body: Column(
          children: [
            CameraTopBar(leading: [listButton], center: options, trailing: [settingsButton]),
            const Expanded(
              child: Stack(
                children: [
                  Positioned.fill(child: _Preview()),
                  Positioned(left: 0, right: 0, bottom: AppSpace.s, child: _ZoomBar()),
                ],
              ),
            ),
            // Extra room under the chips so a tap near the bottom edge does not
            // land on the system navigation bar / home gesture (screens.md §1).
            SafeArea(
              top: false,
              minimum: const EdgeInsets.only(bottom: AppSpace.s),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Preview → photo/video switch 4, switch → shutter 12
                  // (v1.6, sample B of the 2026-11-18 spacing review).
                  const SizedBox(height: AppSpace.xs),
                  modeToggle,
                  const SizedBox(height: AppSpace.m),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [thumbnail, shutter, flip],
                  ),
                  // The chip bar already has ~19 dp of headroom above the
                  // chips (room for the selected chip's triangle), so this
                  // leaves about 20 dp between shutter and chips (v1.6).
                  const SizedBox(height: AppSize.shutterChipGap),
                  chips,
                  // Keeps the chips clear of the home / back buttons and the
                  // gesture bar (v1.6: 16 → 32 dp, on top of the SafeArea).
                  const SizedBox(height: AppSize.chipBottomGap),
                ],
              ),
            ),
          ],
        ),
      );
    }
    // Volume buttons work as a shutter, like the system camera.
    return HardwareShutterKeys(onShutter: () => _shutter(context, ref), child: content);
  }
}

/// Localized text for a [CameraMessage].
String cameraMessageText(AppLocalizations l10n, CameraMessage message) {
  return switch (message) {
    CameraMessage.saveFailed => l10n.saveFailed,
    CameraMessage.noCamera => l10n.noCamera,
    CameraMessage.cannotOpen => l10n.cameraOpenFailed,
    CameraMessage.micDenied => l10n.micDenied,
    CameraMessage.notReady => l10n.cameraNotReady,
    CameraMessage.noAlbum => l10n.createAlbumFirst,
    CameraMessage.recordFailed => l10n.recordFailed,
  };
}

class _Preview extends ConsumerStatefulWidget {
  const _Preview();

  @override
  ConsumerState<_Preview> createState() => _PreviewState();
}

class _PreviewState extends ConsumerState<_Preview> {
  double _baseZoom = 1;

  /// Maps a tap in the (cropped, BoxFit.cover) preview box to the camera
  /// image, so the focus lands where the finger is.
  void _focus(Offset local, Size box, CameraController controller, CameraNotifier notifier) {
    final ringAt = Offset((local.dx / box.width).clamp(0.0, 1.0), (local.dy / box.height).clamp(0.0, 1.0));
    final size = controller.value.previewSize;
    if (size == null || box.isEmpty) {
      notifier.focusAt(ringAt, ringAt: ringAt);
      return;
    }
    final landscape = MediaQuery.orientationOf(context) == Orientation.landscape;
    final cw = landscape ? size.width : size.height;
    final ch = landscape ? size.height : size.width;
    final scale = math.max(box.width / cw, box.height / ch);
    final dw = cw * scale, dh = ch * scale;
    final point = Offset(
      ((local.dx + (dw - box.width) / 2) / dw).clamp(0.0, 1.0),
      ((local.dy + (dh - box.height) / 2) / dh).clamp(0.0, 1.0),
    );
    notifier.focusAt(point, ringAt: ringAt);
  }

  @override
  Widget build(BuildContext context) {
    final camera = ref.watch(cameraProvider);
    final notifier = ref.read(cameraProvider.notifier);
    final controller = camera.controller;
    final ready = controller != null && controller.value.isInitialized;
    Widget content;
    if (controller != null && controller.value.isInitialized) {
      final size = controller.value.previewSize;
      // previewSize is reported in landscape. Portrait screens swap it;
      // a phone held sideways (landscape layout) uses it as is.
      final landscape = MediaQuery.orientationOf(context) == Orientation.landscape;
      content = size == null
          ? CameraPreview(controller)
          : ClipRect(
              child: FittedBox(
                fit: BoxFit.cover,
                child: SizedBox(
                  width: landscape ? size.width : size.height,
                  height: landscape ? size.height : size.width,
                  child: CameraPreview(controller),
                ),
              ),
            );
    } else if (camera.error != null) {
      content = Center(
        child: Text(
          cameraMessageText(context.l10n, camera.error!),
          style: const TextStyle(color: AppColors.onCameraMuted),
        ),
      );
    } else {
      content = const Center(child: CircularProgressIndicator(color: AppColors.onCamera));
    }
    return ColoredBox(
      color: Colors.black,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final box = constraints.biggest;
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            // Tap: focus + exposure there. Pinch: zoom.
            onTapUp: (d) {
              final c = ref.read(cameraProvider).controller;
              if (c != null && c.value.isInitialized) _focus(d.localPosition, box, c, notifier);
            },
            onScaleStart: ready ? (_) => _baseZoom = camera.zoom : null,
            onScaleUpdate: ready
                ? (d) {
                    if (d.pointerCount >= 2) notifier.setZoom(_baseZoom * d.scale);
                  }
                : null,
            child: Stack(
              fit: StackFit.expand,
              children: [
                content,
                if (camera.showGrid) const IgnorePointer(child: CustomPaint(painter: _GridPainter())),
                if (camera.focusPoint != null && camera.focusTick > 0)
                  _FocusRing(
                    key: ValueKey(camera.focusTick),
                    center: Offset(camera.focusPoint!.dx * box.width, camera.focusPoint!.dy * box.height),
                  ),
                _ShutterFlash(tick: camera.flashTick),
                if (camera.countdown != null) Center(child: _CountdownText(seconds: camera.countdown!)),
                if (camera.isRecording && camera.recordingSince != null)
                  Positioned(
                    top: AppSpace.m,
                    left: 0,
                    right: 0,
                    child: Center(child: _RecordingBadge(since: camera.recordingSince!)),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Zoom shortcuts (1× 2× 5×, within the lens range) over the bottom of the
/// preview. The button for the current range shows the exact zoom (e.g. 1.4×).
class _ZoomBar extends ConsumerWidget {
  const _ZoomBar();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final camera = ref.watch(cameraProvider);
    if (!camera.isReady || !camera.canZoom) return const SizedBox.shrink();
    final notifier = ref.read(cameraProvider.notifier);
    final presets = notifier.zoomPresets;
    if (presets.length < 2) return const SizedBox.shrink();
    var current = presets.first;
    for (final p in presets) {
      if (camera.zoom >= p - 0.05) current = p;
    }
    String label(double z) => '${z == z.roundToDouble() ? z.toStringAsFixed(0) : z.toStringAsFixed(1)}×';
    return Center(
      child: Container(
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(color: Colors.black38, borderRadius: BorderRadius.circular(AppRadius.pill)),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final p in presets)
              Semantics(
                button: true,
                selected: p == current,
                label: context.l10n.zoomTo(label(p)),
                child: GestureDetector(
                  onTap: () => notifier.setZoom(p),
                  child: AnimatedContainer(
                    duration: AppMotion.fast,
                    width: p == current ? 44 : 34,
                    height: 34,
                    margin: const EdgeInsets.symmetric(horizontal: 2),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: p == current ? Colors.black54 : Colors.transparent,
                      shape: BoxShape.rectangle,
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                    child: Text(
                      p == current ? label(camera.zoom) : label(p),
                      maxLines: 1,
                      style: AppText.caption.copyWith(
                        color: p == current ? AppColors.chipSelected : AppColors.onCamera,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Rule-of-thirds lines.
class _GridPainter extends CustomPainter {
  const _GridPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.45)
      ..strokeWidth = 1;
    for (var i = 1; i < 3; i++) {
      final x = size.width * i / 3;
      final y = size.height * i / 3;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(_GridPainter oldDelegate) => false;
}

/// Square that shrinks onto the tapped point, then fades.
class _FocusRing extends StatefulWidget {
  const _FocusRing({super.key, required this.center});

  final Offset center;

  @override
  State<_FocusRing> createState() => _FocusRingState();
}

class _FocusRingState extends State<_FocusRing> with SingleTickerProviderStateMixin {
  late final AnimationController _controller =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..forward();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final t = _controller.value;
          final grow = Curves.easeOutCubic.transform((t / 0.3).clamp(0.0, 1.0));
          final size = 84 - 20 * grow;
          final opacity = t < 0.7 ? 1.0 : (1 - (t - 0.7) / 0.3);
          return Stack(
            children: [
              Positioned(
                left: widget.center.dx - size / 2,
                top: widget.center.dy - size / 2,
                child: Opacity(
                  opacity: opacity.clamp(0.0, 1.0),
                  child: Container(
                    width: size,
                    height: size,
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.chipSelected, width: 1.5),
                      borderRadius: BorderRadius.circular(AppRadius.s),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _CountdownText extends StatelessWidget {
  const _CountdownText({required this.seconds});

  final int seconds;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Text(
        '$seconds',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 96,
          fontWeight: FontWeight.w300,
          shadows: [Shadow(blurRadius: 12, color: Colors.black54)],
        ),
      ),
    );
  }
}

/// Volume up / down take a photo (or start / stop a video) while the camera
/// screen is on top, like the system camera. Elsewhere (dialogs, other
/// screens) they change the volume as usual.
class HardwareShutterKeys extends StatefulWidget {
  const HardwareShutterKeys({super.key, required this.onShutter, required this.child});

  final VoidCallback onShutter;
  final Widget child;

  @override
  State<HardwareShutterKeys> createState() => _HardwareShutterKeysState();
}

class _HardwareShutterKeysState extends State<HardwareShutterKeys> {
  static final _keys = {LogicalKeyboardKey.audioVolumeUp, LogicalKeyboardKey.audioVolumeDown};

  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_onKey);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_onKey);
    super.dispose();
  }

  bool _onKey(KeyEvent event) {
    if (!_keys.contains(event.logicalKey)) return false;
    if (!mounted || ModalRoute.of(context)?.isCurrent == false) return false;
    // Key down shoots once; repeats and key up are swallowed so the system
    // volume does not change either.
    if (event is KeyDownEvent) widget.onShutter();
    return true;
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class _AlbumChips extends ConsumerWidget {
  const _AlbumChips({required this.locked});

  final bool locked;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final albums = ref.watch(albumsProvider);
    final visible = albums.visible;
    if (visible.isEmpty) {
      // V10 — no visible album: no capture, prompt to create one.
      return SizedBox(
        height: AppSize.chipBarHeight,
        child: Center(
          child: TextButton.icon(
            style: TextButton.styleFrom(foregroundColor: AppColors.onCamera),
            icon: const Icon(Icons.add, size: 18),
            label: Text(albums.albums.isEmpty ? context.l10n.createAlbumPrompt : context.l10n.turnOnAlbumPrompt),
            onPressed: () => showCreateAlbumFlow(context, ref),
          ),
        ),
      );
    }
    return AlbumChipBar(
      items: [for (final a in visible) AlbumChipItem(id: a.id, label: chipLabel(a.displayName))],
      selectedId: albums.selectedId,
      enabled: !locked,
      onSelected: ref.read(albumsProvider.notifier).select,
      trailing: AlbumAddChip(
        label: context.l10n.newAlbum,
        onTap: locked ? null : () => showCreateAlbumFlow(context, ref),
      ),
    );
  }
}

class _LatestThumbnail extends ConsumerWidget {
  const _LatestThumbnail();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final album = ref.watch(albumsProvider).selected;
    final latest = album == null ? null : ref.watch(latestMediaProvider(album.folderName)).valueOrNull;
    return Semantics(
      button: true,
      label: context.l10n.viewAlbumPhotos,
      child: GestureDetector(
        onTap: album == null
            ? null
            : () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => AlbumMediaScreen(album: album)),
                ),
        child: Container(
          width: AppSize.sideButtonSize,
          height: AppSize.sideButtonSize,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.placeholder,
            border: Border.all(color: AppColors.onCamera, width: 1.5),
          ),
          clipBehavior: Clip.antiAlias,
          child: latest == null ? null : AssetThumbnail(asset: latest, size: 120),
        ),
      ),
    );
  }
}

class _ShutterFlash extends StatefulWidget {
  const _ShutterFlash({required this.tick});

  final int tick;

  @override
  State<_ShutterFlash> createState() => _ShutterFlashState();
}

class _ShutterFlashState extends State<_ShutterFlash> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this, duration: AppMotion.fast);

  @override
  void didUpdateWidget(_ShutterFlash oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.tick != widget.tick) _controller.forward(from: 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final t = _controller.value;
          final double opacity = _controller.isAnimating ? (t < 0.5 ? t * 1.2 : (1 - t) * 1.2) : 0.0;
          return ColoredBox(color: Colors.white.withValues(alpha: opacity.clamp(0.0, 1.0).toDouble()));
        },
      ),
    );
  }
}

class _RecordingBadge extends StatefulWidget {
  const _RecordingBadge({required this.since});

  final DateTime since;

  @override
  State<_RecordingBadge> createState() => _RecordingBadgeState();
}

class _RecordingBadgeState extends State<_RecordingBadge> {
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final elapsed = DateTime.now().difference(widget.since);
    final mm = elapsed.inMinutes.toString().padLeft(2, '0');
    final ss = (elapsed.inSeconds % 60).toString().padLeft(2, '0');
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.m, vertical: AppSpace.xs),
      decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(AppRadius.pill)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.circle, size: 10, color: AppColors.recording),
          const SizedBox(width: AppSpace.s),
          Text('$mm:$ss', style: const TextStyle(color: Colors.white, fontFeatures: [FontFeature.tabularFigures()])),
        ],
      ),
    );
  }
}
