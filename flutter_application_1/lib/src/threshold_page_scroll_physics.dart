import 'package:flutter/material.dart';

/// A [ScrollPhysics] for [PageView] that ignores horizontal drags shorter
/// than [threshold] pixels (per gesture), preventing accidental page swipes.
///
/// Once the accumulated drag in a single gesture exceeds [threshold], the
/// drag is passed through to [PageScrollPhysics] normally, so momentum,
/// snapping, and velocity-based flings still work.
class ThresholdPageScrollPhysics extends ScrollPhysics {
  const ThresholdPageScrollPhysics({super.parent, this.threshold = 60.0});

  /// Minimum accumulated horizontal drag (in logical pixels) before a
  /// gesture is allowed to move the page.
  final double threshold;

  @override
  ThresholdPageScrollPhysics applyTo(ScrollPhysics? ancestor) {
    return ThresholdPageScrollPhysics(
      parent: buildParent(ancestor),
      threshold: threshold,
    );
  }

  @override
  double applyPhysicsToUserOffset(ScrollMetrics position, double offset) {
    // `offset` is the delta for this frame (signed). We track the accumulated
    // drag since the gesture started via a per-position side table.
    final state = _GestureState.of(position);
    state.accumulated += offset;

    if (state.accumulated.abs() < threshold) {
      // Swallow the drag entirely: no page movement yet.
      return 0.0;
    }

    // Threshold crossed: apply the full accumulated amount this frame,
    // then behave normally for the rest of the gesture.
    if (!state.passed) {
      state.passed = true;
      final applied = state.accumulated;
      state.accumulated = 0.0;
      return applied;
    }
    return offset;
  }

  @override
  ScrollPhysics? get parent => super.parent;
}

/// Per-[ScrollMetrics] gesture accumulator. Keyed by the position object so
/// each PageView (and each gesture on it) is tracked independently.
class _GestureState {
  _GestureState._();
  static final Expando<_GestureState> _states = Expando<_GestureState>();

  static _GestureState of(ScrollMetrics position) {
    return _states[position] ??= _GestureState._();
  }

  double accumulated = 0.0;
  bool passed = false;

  /// Call from the PageView's onPageChanged / gesture end to reset.
  void reset() {
    accumulated = 0.0;
    passed = false;
  }
}
