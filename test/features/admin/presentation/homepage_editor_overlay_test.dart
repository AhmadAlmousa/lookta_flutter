import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/app/theme/lookta_theme.dart';
import 'package:lookta/features/admin/application/admin_providers.dart';
import 'package:lookta/features/admin/application/homepage_editor_controller.dart';
import 'package:lookta/features/admin/domain/homepage_layout_models.dart';
import 'package:lookta/features/admin/presentation/homepage_editor_overlay.dart';
import 'package:lookta/features/catalog/application/catalog_providers.dart';
import 'package:lookta/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

HomepageEditorController _controller() {
  var counter = 0;
  return HomepageEditorController(
    repository: null,
    newId: () => 'block-${counter++}',
  );
}

void main() {
  testWidgets('an empty layout offers a way to begin rather than a blank', (
    tester,
  ) async {
    final controller = _controller();
    addTearDown(controller.dispose);
    await tester.pumpWidget(_Harness(controller: controller));
    await tester.pumpAndSettle();

    expect(find.text('Nothing on this Home yet'), findsOneWidget);
    expect(find.text('Add here'), findsOneWidget);
  });

  testWidgets('each block carries a handle, settings and delete', (
    tester,
  ) async {
    final controller = _controller();
    addTearDown(controller.dispose);
    controller
      ..insert(source: BlockSource.query, look: BlockLook.rail)
      ..insert(source: BlockSource.category, look: BlockLook.tile);

    await tester.pumpWidget(_Harness(controller: controller));
    await tester.pumpAndSettle();

    expect(find.byTooltip('Drag to move'), findsNWidgets(2));
    expect(find.byTooltip('Block settings'), findsNWidgets(2));
    expect(find.byTooltip('Remove block'), findsNWidgets(2));
    // One insert bar above each block and one after the last.
    expect(find.text('Add here'), findsNWidgets(3));
  });

  testWidgets('an incomplete block is marked and blocks publishing', (
    tester,
  ) async {
    final controller = _controller();
    addTearDown(controller.dispose);
    controller.insert(source: BlockSource.category, look: BlockLook.tile);

    await tester.pumpWidget(_Harness(controller: controller));
    await tester.pumpAndSettle();

    expect(find.byTooltip('Needs a source'), findsOneWidget);
    expect(
      find.textContaining('still needs the thing it points at'),
      findsOneWidget,
    );
    final publish = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Publish'),
    );
    expect(publish.onPressed, isNull);
  });

  testWidgets('undo is offered only once there is something to undo', (
    tester,
  ) async {
    final controller = _controller();
    addTearDown(controller.dispose);
    await tester.pumpWidget(_Harness(controller: controller));
    await tester.pumpAndSettle();

    IconButton undo() => tester.widget<IconButton>(
      find.ancestor(
        of: find.byIcon(Icons.undo_rounded),
        matching: find.byType(IconButton),
      ),
    );
    expect(undo().onPressed, isNull);

    controller.insert(source: BlockSource.query, look: BlockLook.rail);
    await tester.pumpAndSettle();
    expect(undo().onPressed, isNotNull);
  });

  testWidgets('the size sheet changes the authored width', (tester) async {
    final controller = _controller();
    addTearDown(controller.dispose);
    controller.insert(source: BlockSource.category, look: BlockLook.tile);

    await tester.pumpWidget(_Harness(controller: controller));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Block settings'));
    await tester.pumpAndSettle();

    // The touch answer to the resize grip: named fractions, no precision.
    expect(find.text('Half'), findsOneWidget);
    await tester.tap(find.text('Half'));
    await tester.pumpAndSettle();

    expect(controller.value.blocks.single.columnSpan, 6);
  });

  testWidgets('a rail is not offered a width it cannot honour', (tester) async {
    // A rail is full width at every size, so a width chip would be a control
    // with no effect — worse than an absent one.
    final controller = _controller();
    addTearDown(controller.dispose);
    controller.insert(source: BlockSource.query, look: BlockLook.rail);

    await tester.pumpWidget(_Harness(controller: controller));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Block settings'));
    await tester.pumpAndSettle();

    final half = tester.widget<ChoiceChip>(
      find.widgetWithText(ChoiceChip, 'Half'),
    );
    expect(half.onSelected, isNull);
  });

  testWidgets('the palette offers only looks the source allows', (
    tester,
  ) async {
    final controller = _controller();
    addTearDown(controller.dispose);
    await tester.pumpWidget(_Harness(controller: controller));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add here'));
    await tester.pumpAndSettle();

    // Nothing is offered before a source is chosen: the looks depend on it.
    expect(find.text('Spotlight'), findsNothing);

    await tester.tap(find.text('Automatic'));
    await tester.pumpAndSettle();
    // A query has no artwork, so no tile and no banner.
    expect(find.widgetWithText(ActionChip, 'Rail'), findsOneWidget);
    expect(find.widgetWithText(ActionChip, 'Tile'), findsNothing);
    expect(find.widgetWithText(ActionChip, 'Banner'), findsNothing);

    await tester.tap(find.text('One product'));
    await tester.pumpAndSettle();
    // One product cannot be a rail of itself.
    expect(find.widgetWithText(ActionChip, 'Spotlight'), findsOneWidget);
    expect(find.widgetWithText(ActionChip, 'Rail'), findsNothing);
  });

  testWidgets('the viewport chips preview without changing the layout', (
    tester,
  ) async {
    final controller = _controller();
    addTearDown(controller.dispose);
    controller.update(
      controller.insert(source: BlockSource.category, look: BlockLook.tile).id,
      (block) => block.copyWith(categoryId: 'c1', columnSpan: 6),
    );

    await tester.pumpWidget(_Harness(controller: controller));
    await tester.pumpAndSettle();

    final undoDepthBefore = controller.value.past.length;
    await tester.tap(find.widgetWithText(ChoiceChip, 'Phone'));
    await tester.pumpAndSettle();

    // The stored span is untouched and nothing became undoable: a phone is a
    // viewport, not a second layout, so previewing one is not an edit.
    expect(controller.value.blocks.single.columnSpan, 6);
    expect(controller.value.past, hasLength(undoDepthBefore));
    expect(tester.takeException(), isNull);
  });

  testWidgets('deleting asks first, and the block survives a refusal', (
    tester,
  ) async {
    final controller = _controller();
    addTearDown(controller.dispose);
    controller.insert(source: BlockSource.query, look: BlockLook.rail);

    await tester.pumpWidget(_Harness(controller: controller));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Remove block'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(controller.value.blocks, hasLength(1));

    await tester.tap(find.byTooltip('Remove block'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();
    expect(controller.value.blocks, isEmpty);
  });
}

class _Harness extends StatelessWidget {
  const _Harness({required this.controller});

  final HomepageEditorController controller;

  @override
  Widget build(BuildContext context) {
    return ProviderScope(
      overrides: [
        guestLikesProvider.overrideWith(_FakeGuestLikes.new),
        // No backend, matching the controller's own null repository: the
        // target pickers say there is nothing to choose rather than throwing,
        // which is exactly what an unconfigured build should do.
        adminRepositoryProvider.overrideWithValue(null),
      ],
      child: MaterialApp(
        theme: LooktaTheme.light,
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: child!,
        ),
        home: Scaffold(
          body: HomepageEditorOverlay(controller: controller, onExit: () {}),
        ),
      ),
    );
  }
}

class _FakeGuestLikes extends GuestLikesController {
  @override
  Future<Set<String>> build() async => <String>{};
}
