import 'package:flutter/widgets.dart';
import 'package:lookta_ui/lookta_ui.dart';

// Unsplash photographs standing in for Lookta's own. Credits are in
// assets/photos/ATTRIBUTION.md.

FindPhoto _photo(
  String name,
  double width,
  double height,
  int plate, [
  double x = 0,
  double y = 0,
]) => FindPhoto(
  image: AssetImage('assets/photos/$name.webp'),
  size: Size(width, height),
  plate: Color(0xFF000000 | plate),
  focal: Alignment(x, y),
);

/// Every photograph in the prototype.
abstract final class Photos {
  static final cover = _photo('cover', 1125, 1500, 0x959290, 0.15, 0.3);
  static final rail = _photo('rail', 844, 1500, 0xBAB6B2, 0.7, 0);
  static final hooks = _photo('hooks', 1125, 1500, 0xD7D7D6);
  static final hooksB = _photo('hooks_b', 1125, 1500, 0xE3E2DF);
  static final coatstand = _photo('coatstand', 1000, 1500, 0xA18F7E, 0, -0.1);
  static final pegboard = _photo('pegboard', 844, 1500, 0x8E7F73, 0, -0.1);
  static final pegboardB = _photo('pegboard_b', 1200, 1500, 0xA49F9B);
  static final pegboardC = _photo('pegboard_c', 844, 1500, 0x9B9289);
  static final cable = _photo('cable', 1200, 677, 0x635443, 0.1, -0.3);
  static final power = _photo('power', 1000, 1500, 0xB6B896, 0.2, 0.35);
  static final laptop = _photo('laptop', 1200, 900, 0xC2BBB4, 0, 0.1);
  static final laptopB = _photo('laptop_b', 1200, 900, 0xBFB9B2, 0, 0.1);
  static final mushroom = _photo('mushroom', 1200, 675, 0xBAAB9C, 0.22, 0);
  static final armLamp = _photo('arm_lamp', 1200, 1200, 0xA4A4A4, -0.1, -0.1);
  static final flipClock = _photo('flip_clock', 1200, 800, 0x76765F, 0.5, 0.1);
  static final grinder = _photo('grinder', 1125, 1500, 0x797C74, -0.1, 0);
  static final dripper = _photo('dripper', 1000, 1500, 0x959898, 0, 0.05);
  static final kettle = _photo('kettle', 1200, 800, 0xDDDDDD, 0.05, 0.1);
  static final knife = _photo('knife', 1200, 1200, 0x726A61);
  static final knifeB = _photo('knife_b', 1200, 1200, 0x6D6459);
  static final jars = _photo('jars', 1200, 884, 0x6B594B, 0.1, 0.2);
  static final keyboard = _photo('keyboard', 1125, 1500, 0x6F6D6B, 0, 0.35);
  static final radio = _photo('radio', 1125, 1500, 0xD9D6C4, 0, 0.05);
  static final projector = _photo('projector', 1200, 800, 0xB2A99E, 0.2, 0.1);
  static final instant = _photo('instant', 1000, 1500, 0xCECDCB, 0, 0.35);
  static final headphones = _photo('headphones', 1001, 1500, 0x9C8478, 0, 0.25);
  static final incense = _photo('incense', 844, 1500, 0x988979, 0, 0.6);
  static final bottles = _photo('bottles', 1200, 1200, 0xC6BCB4);
  static final hourglass = _photo('hourglass', 998, 1500, 0xF6F3F1, 0, 0.35);
  static final basket = _photo('basket', 1000, 1500, 0xCBC8C5, 0.2, 0.0);
  static final planters = _photo('planters', 1200, 800, 0x5C5841, -0.3, 0.1);
  static final stool = _photo('stool', 1002, 1500, 0x7D6632, 0, 0.15);
  static final storyEntry = _photo('story_entry', 1000, 1500, 0x6B5C3E, 0, 0.1);
  static final storyDesk = _photo('story_desk', 1200, 900, 0x9E9488, 0, 0);
  static final storyKitchen = _photo(
    'story_kitchen',
    1200,
    800,
    0xAC8E5E,
    -0.4,
    0,
  );
  static final issueCoffee = _photo('issue_coffee', 1000, 1500, 0x452713);
  static final issueLight = _photo('issue_light', 1200, 822, 0x735128, -0.4, 0);
  static final issueRoad = _photo('issue_road', 994, 1500, 0x6A604E, 0, -0.3);
}
