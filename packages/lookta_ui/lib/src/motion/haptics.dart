import 'package:flutter/services.dart';

/// The only haptics in Lookta. Scrolling, loading and tab changes stay silent.
abstract final class LooktaHaptics {
  /// A find was caught, or a save was undone.
  static void caught() => HapticFeedback.lightImpact();

  /// A choice landed: a filter, a completed draw, a sheet snapping.
  static void chosen() => HapticFeedback.selectionClick();
}
