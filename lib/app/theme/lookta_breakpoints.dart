import 'package:flutter/widgets.dart';

/// Shared width thresholds for Lookta's adaptive layouts.
abstract final class LooktaBreakpoints {
  /// Width at which compact navigation can become a rail.
  static const double navigationRail = 600;

  /// Width at which compact layouts can add a third editorial column.
  static const double medium = 680;

  /// Width at which product detail can use a side-by-side composition.
  static const double expanded = 840;

  /// Width at which the shopper shell uses its menu header.
  static const double wideNavigation = 960;

  /// Width at which editorial grids can add a fourth column.
  static const double wide = 1080;

  /// Width at which a navigation rail can expose labels inline.
  static const double expandedNavigation = 1200;

  /// Returns an editorial grid count for [availableWidth].
  ///
  /// Large text deliberately removes columns so that cards can preserve their
  /// reading order and meaning without clipping.
  static int editorialColumns({
    required double availableWidth,
    required TextScaler textScaler,
  }) {
    final scale = textScaler.scale(1);
    final baseColumns = switch (availableWidth) {
      < medium => 2,
      < wide => 3,
      _ => 4,
    };
    if (scale >= 2) {
      return baseColumns > 2 ? baseColumns - 2 : 1;
    }
    if (scale >= 1.35) {
      return baseColumns - 1;
    }
    return baseColumns;
  }
}
