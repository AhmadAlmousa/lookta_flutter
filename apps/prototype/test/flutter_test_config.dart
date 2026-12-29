import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Measures with the real typeface. The stand-in test font is far wider than
/// Alexandria, so it would report overflow that no reader sees.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  final font = File('../../packages/lookta_ui/fonts/Alexandria.ttf');
  final loader = FontLoader('packages/lookta_ui/Alexandria')
    ..addFont(font.readAsBytes().then(ByteData.sublistView));
  await loader.load();
  await testMain();
}
