import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/app/app_config.dart';
import 'package:lookta/app/theme/lookta_theme.dart';
import 'package:lookta/app/theme/lookta_tokens.dart';
import 'package:lookta/core/transport/image_edit_contract.dart';
import 'package:lookta/features/curator/application/curator_providers.dart';
import 'package:lookta/features/curator/domain/curator_models.dart';
import 'package:lookta/features/curator/presentation/product_editor_page.dart';
import 'package:lookta/features/operations/application/ai_provider.dart';
import 'package:lookta/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

const _generatedPath =
    '11111111-1111-4111-8111-111111111111/generated/'
    '22222222-2222-4222-8222-222222222222.png';

const _sourceImage = CuratorMedia(
  id: 'm1',
  isHero: true,
  sortOrder: 0,
  sourceUrl: 'https://ae01.alicdn.com/kf/a.jpg',
);

const _generatedImage = CuratorMedia(
  id: 'm2',
  isHero: false,
  sortOrder: 1,
  storagePath: _generatedPath,
  isGenerated: true,
);

void main() {
  group('Generated images in the gallery', () {
    testWidgets('a generated image is marked in words, not by colour', (
      tester,
    ) async {
      await tester.pumpWidget(
        _Harness(media: const [_sourceImage, _generatedImage]),
      );
      await tester.pumpAndSettle();

      // The row states origin, position and framing in words. "AI-generated"
      // also appears in the submission warning below, so this pins the row.
      expect(
        find.text('Image 2 of 2 · Full frame · AI-generated'),
        findsOneWidget,
      );
      expect(
        find.text('Check this still shows the product a shopper will receive.'),
        findsOneWidget,
      );
    });

    testWidgets('the caution stands as a submission warning', (tester) async {
      // Not a dismissible notice: a person has to confirm the photograph still
      // represents the product, and that stays true for as long as it is in
      // the gallery.
      await tester.pumpWidget(
        _Harness(media: const [_sourceImage, _generatedImage]),
      );
      await tester.pumpAndSettle();

      expect(
        find.textContaining('Confirm it still represents the real product'),
        findsOneWidget,
      );
    });

    testWidgets('an ordinary gallery raises no generated warning', (
      tester,
    ) async {
      await tester.pumpWidget(
        _Harness(
          media: const [
            _sourceImage,
            CuratorMedia(
              id: 'm3',
              isHero: false,
              sortOrder: 1,
              sourceUrl: 'https://ae01.alicdn.com/kf/b.jpg',
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('AI-generated'), findsNothing);
      expect(
        find.textContaining('Confirm it still represents the real product'),
        findsNothing,
      );
    });

    testWidgets('editing is offered on a source image and not on a generated '
        'one', (tester) async {
      await tester.pumpWidget(
        _Harness(media: const [_sourceImage, _generatedImage]),
      );
      await tester.pumpAndSettle();

      // Two images, one editable: editing a generated image would compound one
      // model's invention with another's.
      expect(find.byTooltip('Edit image with AI'), findsOneWidget);
    });

    testWidgets('no backend means the action is not offered at all', (
      tester,
    ) async {
      await tester.pumpWidget(
        _Harness(media: const [_sourceImage], hasImageService: false),
      );
      await tester.pumpAndSettle();

      expect(find.byTooltip('Edit image with AI'), findsNothing);
    });

    testWidgets('a generated image joins the gallery without becoming hero', (
      tester,
    ) async {
      // Promoting a generated photograph to the one a shopper sees first is a
      // judgement, and doing it silently would be the worst thing this action
      // could get wrong.
      final repository = _FakeImageEdit();
      await tester.pumpWidget(
        _Harness(media: const [_sourceImage], repository: repository),
      );
      await tester.pumpAndSettle();

      // The gallery sits below the editorial fields, so the control is
      // off-screen in the test viewport until it is scrolled into view.
      await tester.ensureVisible(find.byTooltip('Edit image with AI'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Edit image with AI'));
      await _studio(tester);
      await tester.enterText(find.byType(TextField).last, 'Remove background');
      await _studio(tester);
      await tester.tap(find.text('Generate'));
      await _studio(tester);

      // Generating no longer commits: the version exists in the studio, and
      // the gallery is untouched until the curator says which one they want.
      expect(repository.instruction, 'Remove background');
      expect(find.textContaining('AI-generated'), findsNothing);

      await tester.tap(find.text('Use this version'));
      await tester.pumpAndSettle();

      expect(
        find.text('Image 2 of 2 · Full frame · AI-generated'),
        findsOneWidget,
      );
      // The original is still the hero, and is still there.
      expect(find.textContaining('Hero image'), findsOneWidget);
      expect(
        find.textContaining('Generated image added to the gallery'),
        findsOneWidget,
      );
    });

    testWidgets('a refusal is quoted rather than swallowed', (tester) async {
      // These surfaces are staff-only, so the server's own explanation —
      // "no key is configured" — is exactly what should be read.
      final repository = _FakeImageEdit(
        failure: const AiException('No key is configured for ai_image.'),
      );
      await tester.pumpWidget(
        _Harness(media: const [_sourceImage], repository: repository),
      );
      await tester.pumpAndSettle();

      // The gallery sits below the editorial fields, so the control is
      // off-screen in the test viewport until it is scrolled into view.
      await tester.ensureVisible(find.byTooltip('Edit image with AI'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Edit image with AI'));
      await _studio(tester);
      await tester.enterText(find.byType(TextField).last, 'Brighten');
      await _studio(tester);
      await tester.tap(find.text('Generate'));
      await _studio(tester);

      // Reported in the studio, which stays open: a curator who has to close
      // the surface to read why an attempt failed cannot act on the answer.
      expect(find.text('No key is configured for ai_image.'), findsOneWidget);
      expect(find.text('Image studio'), findsOneWidget);
      expect(find.textContaining('AI-generated'), findsNothing);
    });

    testWidgets('an empty instruction cannot be sent', (tester) async {
      final repository = _FakeImageEdit();
      await tester.pumpWidget(
        _Harness(media: const [_sourceImage], repository: repository),
      );
      await tester.pumpAndSettle();

      // The gallery sits below the editorial fields, so the control is
      // off-screen in the test viewport until it is scrolled into view.
      await tester.ensureVisible(find.byTooltip('Edit image with AI'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Edit image with AI'));
      await _studio(tester);

      final generate = tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, 'Generate'),
      );
      expect(generate.onPressed, isNull);
      // Nor is there anything to accept before anything has been generated.
      final accept = tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, 'Use this version'),
      );
      expect(accept.onPressed, isNull);
      expect(repository.instruction, isNull);
    });
  });

  group('Gallery controls', () {
    testWidgets('ordering is a drag handle, not a pair of arrow buttons', (
      tester,
    ) async {
      // Two buttons that each moved an image one place meant four taps to
      // bring the fifth photograph to the front, and they took the width the
      // remaining controls now share on one line.
      await tester.pumpWidget(
        _Harness(media: const [_sourceImage, _generatedImage]),
      );
      await tester.pumpAndSettle();

      expect(find.byTooltip('Move earlier'), findsNothing);
      expect(find.byTooltip('Move later'), findsNothing);
      expect(find.byType(ReorderableDragStartListener), findsNWidgets(2));
      expect(find.byTooltip('Drag to reorder'), findsNWidgets(2));
    });

    testWidgets('the hero star is filled and amber; the others are not', (
      tester,
    ) async {
      await tester.pumpWidget(
        _Harness(media: const [_sourceImage, _generatedImage]),
      );
      await tester.pumpAndSettle();

      // The hero is the first image in this fixture.
      final hero = tester.widget<IconButton>(
        find.ancestor(
          of: find.byIcon(Icons.star_rounded),
          matching: find.byType(IconButton),
        ),
      );
      final context = tester.element(find.byType(ProductEditorPage).first);
      expect(hero.color, context.semantics.warning);
      // Already the hero, so there is nothing to press — but it must still
      // read as chosen rather than as unavailable.
      expect(hero.onPressed, isNull);
      expect(
        hero.style?.foregroundColor?.resolve({WidgetState.disabled}),
        context.semantics.warning,
      );

      // The image that is not the hero offers the outlined star instead.
      expect(find.byIcon(Icons.star_outline_rounded), findsOneWidget);
      expect(find.byTooltip('Make hero image'), findsOneWidget);
    });

    testWidgets('every control sits on one row per image', (tester) async {
      await tester.pumpWidget(_Harness(media: const [_sourceImage]));
      await tester.pumpAndSettle();

      // Star, crop, AI edit — hiding is withheld because this is the only
      // visible image and the product would have no hero to publish.
      for (final tooltip in ['Crop image', 'Edit image with AI']) {
        expect(find.byTooltip(tooltip), findsOneWidget);
      }
      final hide = tester.widget<IconButton>(
        find.ancestor(
          of: find.byIcon(Icons.visibility_outlined),
          matching: find.byType(IconButton),
        ),
      );
      expect(hide.onPressed, isNull);
    });
  });
}

/// Advances the studio without waiting for it to go quiet.
///
/// The studio renders every version through `LooktaImage.network`, whose
/// placeholder animates for as long as the image has not loaded — and in a test
/// it never loads. `pumpAndSettle` therefore times out on a tree that is
/// working exactly as intended, so the frames are counted out instead.
Future<void> _studio(WidgetTester tester) async {
  for (var frame = 0; frame < 6; frame += 1) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

class _FakeImageEdit implements ImageEditRepository {
  _FakeImageEdit({this.failure});

  final AiException? failure;
  String? instruction;

  @override
  Future<GeneratedImage> edit({
    required String productId,
    required String sourceUrl,
    required String instruction,
  }) async {
    this.instruction = instruction;
    if (failure case final error?) throw error;
    return const GeneratedImage(
      storagePath: _generatedPath,
      mimeType: 'image/png',
      provider: 'google',
    );
  }

  @override
  Future<String> displayUrl(String storagePath) async =>
      'https://storage.test/$storagePath';
}

class _Harness extends StatelessWidget {
  const _Harness({
    required this.media,
    this.repository,
    this.hasImageService = true,
  });

  final List<CuratorMedia> media;
  final ImageEditRepository? repository;
  final bool hasImageService;

  ProductEditorData get _data => (
    product: CuratorProduct(
      id: '11111111-1111-4111-8111-111111111111',
      slug: 'copper-lamp-1005',
      status: ProductWorkflowStatus.draft,
      titleAr: 'مصباح نحاسي',
      descriptionAr: 'وصف',
      editorialReasonAr: 'اختير لجودة الإضاءة',
      pros: const <String>[],
      cons: const <String>[],
      useCases: const <String>[],
      editorRevision: 2,
      aliProductId: '1005',
      sourceUrl: 'https://www.aliexpress.com/item/1005.html',
      categoryId: 'c1',
      updatedAt: DateTime(2026, 8, 8),
    ),
    templateFields: const <TemplateField>[],
    specs: const <String, Object?>{},
    media: media,
    tags: const <ProductTag>[],
    selectedTagIds: const <String>{},
    translations: const <String, ProductTranslation>{},
    variants: const <CuratorVariant>[],
    sourceProperties: const <SourceProperty>[],
  );

  @override
  Widget build(BuildContext context) {
    return ProviderScope(
      overrides: [
        appConfigProvider.overrideWithValue(
          const AppConfig(
            environmentName: 'test',
            siteUrl: 'https://lookta.test',
            supabaseUrl: '',
            supabasePublishableKey: '',
            enableFirebase: false,
          ),
        ),
        imageEditRepositoryProvider.overrideWithValue(
          hasImageService ? (repository ?? _FakeImageEdit()) : null,
        ),
        ownedProductProvider.overrideWith((ref, productId) => _data),
      ],
      child: MaterialApp(
        theme: LooktaTheme.light,
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        // A gallery row renders a network image, whose placeholder skeleton
        // shimmers forever until reduced motion is on — so without this
        // `pumpAndSettle` never returns. It also exercises the reduced-motion
        // path these widgets are built for.
        home: const MediaQuery(
          data: MediaQueryData(disableAnimations: true),
          child: ProductEditorPage(
            productId: '11111111-1111-4111-8111-111111111111',
          ),
        ),
      ),
    );
  }
}
