import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';

/// App-wide long-press delay: half of Flutter's default 500 ms (screens.md §3).
/// Used by album drag handles, the section divider and photo multi-select.
const Duration kAppLongPressTimeout = Duration(milliseconds: 250);

/// [ReorderableDelayedDragStartListener] that starts dragging after
/// [kAppLongPressTimeout] instead of the platform default.
class AppDelayedDragStartListener extends ReorderableDelayedDragStartListener {
  const AppDelayedDragStartListener({super.key, required super.child, required super.index, super.enabled});

  @override
  MultiDragGestureRecognizer createRecognizer() =>
      DelayedMultiDragGestureRecognizer(delay: kAppLongPressTimeout, debugOwner: this);
}

/// Tap + long press with the app's shorter long-press delay
/// ([GestureDetector] always uses the 500 ms default).
class AppLongPressDetector extends StatelessWidget {
  const AppLongPressDetector({
    super.key,
    required this.child,
    this.behavior,
    this.onTap,
    this.onLongPress,
    this.onLongPressStart,
    this.onLongPressMoveUpdate,
    this.onLongPressEnd,
    this.onLongPressCancel,
  });

  final Widget child;
  final HitTestBehavior? behavior;
  final GestureTapCallback? onTap;
  final GestureLongPressCallback? onLongPress;
  final GestureLongPressStartCallback? onLongPressStart;
  final GestureLongPressMoveUpdateCallback? onLongPressMoveUpdate;
  final GestureLongPressEndCallback? onLongPressEnd;
  final GestureLongPressCancelCallback? onLongPressCancel;

  bool get _hasLongPress =>
      onLongPress != null || onLongPressStart != null || onLongPressMoveUpdate != null || onLongPressEnd != null;

  @override
  Widget build(BuildContext context) {
    return RawGestureDetector(
      behavior: behavior,
      gestures: {
        if (onTap != null)
          TapGestureRecognizer: GestureRecognizerFactoryWithHandlers<TapGestureRecognizer>(
            () => TapGestureRecognizer(debugOwner: this),
            (r) => r.onTap = onTap,
          ),
        if (_hasLongPress)
          LongPressGestureRecognizer: GestureRecognizerFactoryWithHandlers<LongPressGestureRecognizer>(
            () => LongPressGestureRecognizer(duration: kAppLongPressTimeout, debugOwner: this),
            (r) => r
              ..onLongPress = onLongPress
              ..onLongPressStart = onLongPressStart
              ..onLongPressMoveUpdate = onLongPressMoveUpdate
              ..onLongPressEnd = onLongPressEnd
              ..onLongPressCancel = onLongPressCancel,
          ),
      },
      child: child,
    );
  }
}
