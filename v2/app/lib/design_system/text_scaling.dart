import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// The phone's text scaler multiplied by the app's own text size setting,
/// capped at [maxScale] × the original font size (screens.md §5).
/// Keeps Android 14's non-linear phone scaling (it is applied first).
class AppTextScaler extends TextScaler {
  const AppTextScaler({required this.base, required this.factor, required this.maxScale});

  final TextScaler base;
  final double factor;
  final double maxScale;

  @override
  double scale(double fontSize) => math.min(base.scale(fontSize) * factor, fontSize * maxScale);

  @override
  // ignore: deprecated_member_use
  double get textScaleFactor => scale(14) / 14;

  @override
  bool operator ==(Object other) =>
      other is AppTextScaler && other.base == base && other.factor == factor && other.maxScale == maxScale;

  @override
  int get hashCode => Object.hash(base, factor, maxScale);
}
