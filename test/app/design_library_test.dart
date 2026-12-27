import 'dart:async';
import 'dart:convert';

import 'package:croppy/croppy.dart';
// `croppy` is built on the deprecated library, so its theme is read from it.
// ignore: deprecated_member_use
import 'package:flutter/material.dart' as legacy;
import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/features/catalog/presentation/pages/home_page.dart';
import 'package:material_ui/material_ui.dart';

import '../../integration_test/harness/app_harness.dart';

/// Holds the two places where the app meets a dependency's idea of which
/// Material library it is built on. The analyzer sees neither: both compile
/// either way and go wrong only when the app runs.
void main() {
  testWidgets('the router builds Material pages, with their transitions', (
    tester,
  ) async {
    await AppHarness.start(tester);

    final route = ModalRoute.of(tester.element(find.byType(HomePage)))!;

    expect(route.settings, isA<MaterialPage<void>>());
  });

  testWidgets("the image cropper takes the app's colours", (tester) async {
    await AppHarness.start(tester);
    final image = MemoryImage(
      base64Decode(
        'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9Q'
        'DwADhgGAWjR9awAAAABJRU5ErkJggg==',
      ),
    );
    final context = tester.element(find.byType(HomePage));
    final data = await tester.runAsync(
      () => CroppableImageData.fromImageProvider(
        image,
        cropPathFn: aabbCropShapeFn,
      ),
    );

    unawaited(
      showMaterialImageCropper(
        context,
        imageProvider: image,
        initialData: data,
      ),
    );
    for (var frame = 0; frame < 10; frame++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }

    final cropper = tester.element(find.byType(MaterialImageCropperPage));
    expect(
      legacy.Theme.of(cropper).colorScheme.primary,
      Theme.of(context).colorScheme.primary,
    );
    expect(tester.takeException(), isNull);
  });
}
