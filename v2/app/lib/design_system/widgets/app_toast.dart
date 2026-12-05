import 'dart:async';

import 'package:flutter/material.dart';

import '../tokens.dart';

OverlayEntry? _current;
Timer? _timer;

/// Short message near the bottom of the screen that fades out by itself.
/// Drawn in the root overlay, so it also shows above dialogs and sheets
/// (unlike a SnackBar, which stays behind a dialog's barrier).
void showAppToast(BuildContext context, String message, {Duration duration = const Duration(seconds: 2)}) {
  final overlay = Overlay.maybeOf(context, rootOverlay: true);
  if (overlay == null) return;
  _dismiss();
  final entry = OverlayEntry(builder: (_) => _Toast(message: message, duration: duration));
  _current = entry;
  overlay.insert(entry);
  _timer = Timer(duration + AppMotion.snap, _dismiss);
}

void _dismiss() {
  _timer?.cancel();
  _timer = null;
  _current?.remove();
  _current = null;
}

class _Toast extends StatefulWidget {
  const _Toast({required this.message, required this.duration});

  final String message;
  final Duration duration;

  @override
  State<_Toast> createState() => _ToastState();
}

class _ToastState extends State<_Toast> {
  bool _visible = false;
  Timer? _hide;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _visible = true);
    });
    _hide = Timer(widget.duration, () {
      if (mounted) setState(() => _visible = false);
    });
  }

  @override
  void dispose() {
    _hide?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.viewPaddingOf(context).bottom + 72;
    return Positioned(
      left: AppSpace.xl,
      right: AppSpace.xl,
      bottom: bottom,
      child: IgnorePointer(
        child: AnimatedOpacity(
          opacity: _visible ? 1 : 0,
          duration: AppMotion.snap,
          child: Center(
            child: Material(
              color: AppColors.cameraSurface.withValues(alpha: 0.92),
              borderRadius: BorderRadius.circular(AppRadius.pill),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpace.l, vertical: AppSpace.m),
                child: Text(
                  widget.message,
                  textAlign: TextAlign.center,
                  style: AppText.label.copyWith(color: AppColors.onCamera),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
