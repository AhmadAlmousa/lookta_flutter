import 'package:material_ui/material_ui.dart';

/// Lookta's 4-point spacing scale.
abstract final class Gap {
  /// 4
  static const double xxs = 4;

  /// 8
  static const double xs = 8;

  /// 12
  static const double sm = 12;

  /// 16
  static const double md = 16;

  /// 24
  static const double lg = 24;

  /// 32
  static const double xl = 32;

  /// 48
  static const double xxl = 48;

  /// 64
  static const double section = 64;

  /// 96
  static const double chapter = 96;

  /// The gutter between two photographs.
  static const double photo = 12;

  /// The smallest side of anything a finger has to hit.
  static const double touch = 48;

  /// Page margin for the current window: 20, 32 or 48.
  static double margin(BuildContext context) =>
      switch (MediaQuery.widthOf(context)) {
        >= 1100 => 48,
        >= 600 => 32,
        _ => 20,
      };
}

/// Lookta's corner radii. There are no pills.
abstract final class Corner {
  /// Photographs that run to the edge of the page.
  static const Radius bleed = Radius.zero;

  /// Photographs set inside the page margin.
  static const Radius photo = Radius.circular(4);

  /// Buttons, fields and choices.
  static const Radius control = Radius.circular(8);

  /// Sheets.
  static const Radius sheet = Radius.circular(16);
}
