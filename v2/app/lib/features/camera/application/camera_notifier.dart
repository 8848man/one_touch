import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show Offset;

import 'package:camera/camera.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/domain/album.dart';
import '../../../core/providers.dart';
import '../../albums/application/albums_controller.dart';
import '../../albums/application/media_providers.dart';

enum CaptureMode { photo, video }

/// Flash setting shown on the camera top bar. In video mode `auto` is not
/// offered and `on` keeps the torch lit while recording.
enum CameraFlash { off, auto, on }

/// Self-timer steps (seconds), cycled by the timer button.
const List<int> kTimerSteps = [0, 3, 10];

/// Zoom shortcut buttons; only those within the lens range are shown.
const List<double> kZoomPresets = [1, 2, 5];

/// Messages the camera reports to the UI, which shows them localized.
enum CameraMessage { saveFailed, noCamera, cannotOpen, micDenied, notReady, noAlbum, recordFailed }

class CameraState {
  const CameraState({
    this.controller,
    this.cameras = const [],
    this.lensIndex = 0,
    this.mode = CaptureMode.photo,
    this.isBusy = false,
    this.isRecording = false,
    this.recordingSince,
    this.error,
    this.flashTick = 0,
    this.flash = CameraFlash.off,
    this.zoom = 1,
    this.minZoom = 1,
    this.maxZoom = 1,
    this.timerSeconds = 0,
    this.countdown,
    this.showGrid = false,
    this.focusPoint,
    this.focusTick = 0,
  });

  final CameraController? controller;
  final List<CameraDescription> cameras;
  final int lensIndex;
  final CaptureMode mode;
  final bool isBusy;
  final bool isRecording;
  final DateTime? recordingSince;
  final CameraMessage? error;

  /// Incremented on every photo so the UI can play the shutter flash.
  final int flashTick;

  final CameraFlash flash;

  /// Current zoom and the lens range (1 = no zoom).
  final double zoom;
  final double minZoom;
  final double maxZoom;

  /// Self-timer length; 0 = off.
  final int timerSeconds;

  /// Seconds left while the self-timer runs; null otherwise.
  final int? countdown;

  /// Rule-of-thirds grid over the preview.
  final bool showGrid;

  /// Last tap-to-focus point (0..1 in preview coordinates) and a counter
  /// that replays the focus ring animation.
  final Offset? focusPoint;
  final int focusTick;

  bool get isReady => controller?.value.isInitialized ?? false;

  /// Capture in progress or about to start: lens, mode and album are locked.
  bool get isLocked => isRecording || isBusy || countdown != null;

  bool get canZoom => maxZoom > minZoom;

  CameraState copyWith({
    CameraController? controller,
    bool clearController = false,
    List<CameraDescription>? cameras,
    int? lensIndex,
    CaptureMode? mode,
    bool? isBusy,
    bool? isRecording,
    DateTime? recordingSince,
    bool clearRecordingSince = false,
    CameraMessage? error,
    bool clearError = false,
    int? flashTick,
    CameraFlash? flash,
    double? zoom,
    double? minZoom,
    double? maxZoom,
    int? timerSeconds,
    int? countdown,
    bool clearCountdown = false,
    bool? showGrid,
    Offset? focusPoint,
    int? focusTick,
  }) {
    return CameraState(
      controller: clearController ? null : (controller ?? this.controller),
      cameras: cameras ?? this.cameras,
      lensIndex: lensIndex ?? this.lensIndex,
      mode: mode ?? this.mode,
      isBusy: isBusy ?? this.isBusy,
      isRecording: isRecording ?? this.isRecording,
      recordingSince: clearRecordingSince ? null : (recordingSince ?? this.recordingSince),
      error: clearError ? null : (error ?? this.error),
      flashTick: flashTick ?? this.flashTick,
      flash: flash ?? this.flash,
      zoom: zoom ?? this.zoom,
      minZoom: minZoom ?? this.minZoom,
      maxZoom: maxZoom ?? this.maxZoom,
      timerSeconds: timerSeconds ?? this.timerSeconds,
      countdown: clearCountdown ? null : (countdown ?? this.countdown),
      showGrid: showGrid ?? this.showGrid,
      focusPoint: focusPoint ?? this.focusPoint,
      focusTick: focusTick ?? this.focusTick,
    );
  }
}

/// Owns the CameraController lifecycle and capture/record → save.
/// The busy lock is carried over from the MVP capture_and_save_provider:
/// a rapid double tap otherwise throws a CameraException.
class CameraNotifier extends Notifier<CameraState> {
  Future<void>? _startFuture;
  bool _openedWithAudio = false;
  Album? _recordingAlbum;
  CameraController? _active;
  Future<void>? _stopping;

  /// False once [stop] was requested, so a start still in flight backs off.
  bool _wantRunning = true;

  @override
  CameraState build() {
    ref.onDispose(() {
      _countdownTimer?.cancel();
      _active?.dispose();
    });
    Future.microtask(start);
    return const CameraState();
  }

  Future<void> start() {
    _wantRunning = true;
    if (state.controller != null) return Future<void>.value();
    return _startFuture ??= _open().whenComplete(() => _startFuture = null);
  }

  Future<void> _open() async {
    try {
      // Let a pending release finish first, or the camera may still be busy.
      await _stopping;
      final service = ref.read(cameraServiceProvider);
      final cameras = state.cameras.isEmpty ? await service.cameras() : state.cameras;
      if (cameras.isEmpty) {
        state = state.copyWith(error: CameraMessage.noCamera);
        return;
      }
      final index = state.lensIndex < cameras.length ? state.lensIndex : 0;
      final mic = ref.read(permissionProvider).valueOrNull?.microphone ?? false;
      final controller = await service.open(cameras[index], enableAudio: mic);
      if (!_wantRunning) {
        await controller.dispose();
        return;
      }
      _active = controller;
      _openedWithAudio = mic;
      var minZoom = 1.0, maxZoom = 1.0;
      try {
        minZoom = await controller.getMinZoomLevel();
        maxZoom = await controller.getMaxZoomLevel();
      } catch (_) {
        // Zoom not supported by this lens: keep 1..1 (no zoom controls).
      }
      state = state.copyWith(
        controller: controller,
        cameras: cameras,
        lensIndex: index,
        clearError: true,
        zoom: 1.0.clamp(minZoom, maxZoom).toDouble(),
        minZoom: minZoom,
        maxZoom: maxZoom,
      );
      await _applyFlash();
    } catch (_) {
      state = state.copyWith(error: CameraMessage.cannotOpen);
    }
  }

  /// Releases the camera (app paused). A running recording is discarded.
  Future<void> stop() {
    _wantRunning = false;
    _cancelCountdown();
    final controller = state.controller;
    if (controller == null) return _stopping ?? Future<void>.value();
    _active = null;
    state = state.copyWith(clearController: true, isRecording: false, clearRecordingSince: true, isBusy: false);
    _recordingAlbum = null;
    final stopping = _release(controller);
    _stopping = stopping;
    return stopping.whenComplete(() {
      if (identical(_stopping, stopping)) _stopping = null;
    });
  }

  Future<void> _release(CameraController controller) async {
    try {
      if (controller.value.isRecordingVideo) await controller.stopVideoRecording();
    } catch (_) {
      // Ignored: the controller is being torn down anyway.
    }
    await controller.dispose();
  }

  Future<void> switchLens() async {
    if (state.isLocked || state.cameras.length < 2) return;
    final next = (state.lensIndex + 1) % state.cameras.length;
    await stop();
    state = state.copyWith(lensIndex: next);
    await start();
  }

  bool _micAsked = false;

  /// Switches photo/video. The first switch to video asks for the microphone
  /// (screens.md §0); when granted, the camera reopens with audio.
  /// Returns a notice for the UI, or null.
  Future<CameraMessage?> setMode(CaptureMode mode) async {
    if (state.isLocked) return null;
    // `auto` has no meaning for video; it becomes off.
    final flash = mode == CaptureMode.video && state.flash == CameraFlash.auto ? CameraFlash.off : state.flash;
    state = state.copyWith(mode: mode, flash: flash);
    await _applyFlash();
    if (mode != CaptureMode.video) return null;
    final permission = ref.read(permissionProvider.notifier);
    final hasMic = ref.read(permissionProvider).valueOrNull?.microphone ?? false;
    if (hasMic) return null;
    if (_micAsked) return null;
    _micAsked = true;
    final granted = await permission.requestMicrophone();
    if (!granted) return CameraMessage.micDenied;
    // The system dialog pauses the app, so a restart may be in flight;
    // wait for it, then reopen if the controller was opened without audio.
    await _startFuture;
    if (state.controller != null && !_openedWithAudio && !state.isRecording && !state.isBusy) {
      await stop();
      await start();
    }
    return null;
  }

  // ── Camera controls: flash, zoom, focus, timer, grid ───────────────────

  /// Photo: off → auto → on. Video: off ↔ on (torch).
  Future<void> cycleFlash() async {
    if (state.isRecording) return;
    final next = switch (state.flash) {
      CameraFlash.off => state.mode == CaptureMode.video ? CameraFlash.on : CameraFlash.auto,
      CameraFlash.auto => CameraFlash.on,
      CameraFlash.on => CameraFlash.off,
    };
    state = state.copyWith(flash: next);
    await _applyFlash();
  }

  Future<void> _applyFlash() async {
    final controller = state.controller;
    if (controller == null || !controller.value.isInitialized) return;
    final mode = switch (state.flash) {
      CameraFlash.off => FlashMode.off,
      CameraFlash.auto => FlashMode.auto,
      CameraFlash.on => state.mode == CaptureMode.video ? FlashMode.torch : FlashMode.always,
    };
    try {
      await controller.setFlashMode(mode);
    } catch (_) {
      // Lenses without a flash (most front cameras) reject this; ignore.
    }
  }

  /// Pinch or preset button. Clamped to the lens range.
  Future<void> setZoom(double zoom) async {
    final controller = state.controller;
    if (controller == null || !state.canZoom) return;
    final value = zoom.clamp(state.minZoom, state.maxZoom).toDouble();
    if ((value - state.zoom).abs() < 0.01) return;
    state = state.copyWith(zoom: value);
    try {
      await controller.setZoomLevel(value);
    } catch (_) {
      // Ignored: the next zoom request will try again.
    }
  }

  /// Zoom shortcuts this lens supports (always includes 1×).
  List<double> get zoomPresets => [
        for (final z in kZoomPresets)
          if (z >= state.minZoom && z <= math.max(state.maxZoom, 1)) z,
      ];

  /// Tap on the preview: focus and exposure at [point] (0..1 of the camera
  /// image). [ringAt] (0..1 of the preview box) places the focus ring; the
  /// two differ because the preview is cropped to fill the screen.
  Future<void> focusAt(Offset point, {required Offset ringAt}) async {
    final controller = state.controller;
    if (controller == null || !controller.value.isInitialized) return;
    state = state.copyWith(focusPoint: ringAt, focusTick: state.focusTick + 1);
    try {
      if (controller.value.focusPointSupported) await controller.setFocusPoint(point);
      if (controller.value.exposurePointSupported) await controller.setExposurePoint(point);
    } catch (_) {
      // Some lenses report support but still fail; the ring is cosmetic.
    }
  }

  void cycleTimer() {
    if (state.isLocked) return;
    final i = kTimerSteps.indexOf(state.timerSeconds);
    state = state.copyWith(timerSeconds: kTimerSteps[(i + 1) % kTimerSteps.length]);
  }

  void toggleGrid() => state = state.copyWith(showGrid: !state.showGrid);

  Timer? _countdownTimer;
  Completer<bool>? _countdownDone;

  void _cancelCountdown() {
    _countdownTimer?.cancel();
    _countdownTimer = null;
    final done = _countdownDone;
    _countdownDone = null;
    if (done != null && !done.isCompleted) done.complete(false);
    if (state.countdown != null) state = state.copyWith(clearCountdown: true);
  }

  /// Shutter tap. Returns what went wrong, or null on success.
  /// With the self-timer on, the first tap starts the countdown and a second
  /// tap cancels it.
  Future<CameraMessage?> shutter() async {
    final controller = state.controller;
    if (controller == null || !controller.value.isInitialized) return CameraMessage.notReady;
    if (state.isRecording) return _stopRecording(controller);
    if (state.countdown != null) {
      _cancelCountdown();
      return null;
    }
    if (state.isBusy) return null;
    final album = ref.read(albumsProvider).selected;
    if (album == null) return CameraMessage.noAlbum;
    if (state.timerSeconds > 0) return _runCountdown();
    return _capture(controller, album);
  }

  Future<CameraMessage?> _capture(CameraController controller, Album album) =>
      state.mode == CaptureMode.photo ? _takePhoto(controller, album) : _startRecording(controller, album);

  Future<CameraMessage?> _runCountdown() async {
    final done = _countdownDone = Completer<bool>();
    state = state.copyWith(countdown: state.timerSeconds);
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      final left = (state.countdown ?? 0) - 1;
      if (left > 0) {
        state = state.copyWith(countdown: left);
        return;
      }
      timer.cancel();
      _countdownTimer = null;
      _countdownDone = null;
      state = state.copyWith(clearCountdown: true);
      if (!done.isCompleted) done.complete(true);
    });
    // False when cancelled (second shutter tap, app paused).
    if (!await done.future) return null;
    // The album may have changed while counting (it is locked, but the list
    // screen can still switch it off); use the selection at capture time.
    final controller = state.controller;
    final album = ref.read(albumsProvider).selected;
    if (controller == null || !controller.value.isInitialized) return CameraMessage.notReady;
    if (album == null) return CameraMessage.noAlbum;
    return _capture(controller, album);
  }

  Future<CameraMessage?> _takePhoto(CameraController controller, Album album) async {
    state = state.copyWith(isBusy: true);
    try {
      final file = await controller.takePicture();
      state = state.copyWith(flashTick: state.flashTick + 1);
      await ref
          .read(mediaGalleryProvider)
          .saveImage(file.path, relativePath: album.savePath, fallbackPath: album.fallbackSavePath,
              galleryId: album.galleryId);
      await _afterSave(album);
      return null;
    } catch (_) {
      return CameraMessage.saveFailed;
    } finally {
      state = state.copyWith(isBusy: false);
    }
  }

  Future<CameraMessage?> _startRecording(CameraController controller, Album album) async {
    state = state.copyWith(isBusy: true);
    try {
      await controller.startVideoRecording();
      _recordingAlbum = album;
      state = state.copyWith(isRecording: true, recordingSince: DateTime.now());
      return null;
    } catch (_) {
      return CameraMessage.recordFailed;
    } finally {
      state = state.copyWith(isBusy: false);
    }
  }

  Future<CameraMessage?> _stopRecording(CameraController controller) async {
    final album = _recordingAlbum;
    state = state.copyWith(isBusy: true);
    try {
      final file = await controller.stopVideoRecording();
      state = state.copyWith(isRecording: false, clearRecordingSince: true);
      if (album == null) return CameraMessage.saveFailed;
      await ref
          .read(mediaGalleryProvider)
          .saveVideo(file.path, relativePath: album.savePath, fallbackPath: album.fallbackSavePath,
              galleryId: album.galleryId);
      await _afterSave(album);
      return null;
    } catch (_) {
      state = state.copyWith(isRecording: false, clearRecordingSince: true);
      return CameraMessage.saveFailed;
    } finally {
      _recordingAlbum = null;
      state = state.copyWith(isBusy: false);
    }
  }

  Future<void> _afterSave(Album album) async {
    await ref.read(albumsProvider.notifier).markUsed(album.id);
    refreshMedia(ref);
  }
}

final cameraProvider = NotifierProvider<CameraNotifier, CameraState>(CameraNotifier.new);
