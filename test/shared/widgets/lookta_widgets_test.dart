import 'package:flutter/scheduler.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/app/theme/lookta_theme.dart';
import 'package:lookta/core/domain/money.dart';
import 'package:lookta/l10n/generated/app_localizations.dart';
import 'package:lookta/shared/widgets/lookta_content_widgets.dart';
import 'package:lookta/shared/widgets/lookta_image.dart';
import 'package:lookta/shared/widgets/lookta_state_widgets.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('trust, price, and save controls expose descriptive semantics', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      _LocalizedHarness(
        child: Column(
          children: [
            const LooktaTrustSignal(
              kind: LooktaTrustSignalKind.positiveFeedback,
              label: '96% positive feedback',
            ),
            const LooktaCurrencyText(
              money: Money(minorUnits: 18900, currency: 'SAR'),
            ),
            LooktaSaveButton(isSaved: false, title: 'Lamp', onPressed: () {}),
          ],
        ),
      ),
    );

    expect(
      tester
          .getSemantics(find.byType(LooktaTrustSignal))
          .attributedLabel
          .string,
      '96% positive feedback',
    );
    expect(
      tester.getSemantics(find.byType(LooktaCurrencyText)).label,
      contains('Price:'),
    );
    expect(
      tester.getSize(find.byType(LooktaSaveButton)).shortestSide,
      greaterThanOrEqualTo(48),
    );
    expect(find.bySemanticsLabel('Save: Lamp'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('empty and inline-error states explain recovery without color', (
    tester,
  ) async {
    await tester.pumpWidget(
      _LocalizedHarness(
        child: Column(
          children: [
            const LooktaEmptyState(
              icon: Icons.bookmark_border,
              title: 'Nothing saved',
              body: 'Save a product to find it here.',
            ),
            LooktaInlineError(
              message: 'Refresh failed.',
              contentRemainsAvailable: true,
              onRetry: () {},
            ),
          ],
        ),
      ),
    );

    expect(find.text('Nothing saved'), findsOneWidget);
    expect(find.byIcon(Icons.error_outline_rounded), findsOneWidget);
    expect(
      find.text('The rest of this page is still available.'),
      findsOneWidget,
    );
    expect(find.byType(LooktaRetryButton), findsOneWidget);
  });

  testWidgets('missing images have a visible and spoken fallback', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      const _LocalizedHarness(
        child: SizedBox(
          width: 200,
          height: 200,
          child: LooktaImage.asset(
            'assets/images/not-present.png',
            semanticLabel: 'Product photograph',
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.byIcon(Icons.image_not_supported_outlined), findsOneWidget);
    expect(
      tester.getSemantics(find.byType(LooktaImage)).label,
      'Product photograph',
    );
    semantics.dispose();
  });

  testWidgets('skeleton stops animating when reduced motion is requested', (
    tester,
  ) async {
    await tester.pumpWidget(
      const _LocalizedHarness(
        disableAnimations: true,
        child: SizedBox(
          width: 200,
          height: 80,
          child: LooktaSkeleton(expand: true),
        ),
      ),
    );

    await tester.pumpAndSettle();
    expect(find.byType(LooktaSkeleton), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a wall of skeletons costs one ticker and no opacity layer', (
    tester,
  ) async {
    final idleCallbacks = SchedulerBinding.instance.transientCallbackCount;
    await tester.pumpWidget(
      const _LocalizedHarness(
        child: SizedBox(
          width: 320,
          height: 900,
          child: Column(
            children: [
              Expanded(child: LooktaProductCardSkeleton()),
              Expanded(child: LooktaProductCardSkeleton()),
              Expanded(child: LooktaProductCardSkeleton()),
            ],
          ),
        ),
      ),
    );

    expect(find.byType(LooktaSkeleton), findsNWidgets(12));
    expect(
      find.descendant(
        of: find.byType(LooktaProductCardSkeleton).first,
        matching: find.byType(Opacity),
      ),
      findsNothing,
    );
    expect(
      SchedulerBinding.instance.transientCallbackCount - idleCallbacks,
      1,
      reason: 'every block shares one ticker',
    );

    Color fill() =>
        (tester
                    .widget<DecoratedBox>(
                      find
                          .descendant(
                            of: find.byType(LooktaSkeleton).first,
                            matching: find.byType(DecoratedBox),
                          )
                          .first,
                    )
                    .decoration
                as BoxDecoration)
            .color!;

    final before = fill();
    await tester.pump(const Duration(milliseconds: 400));
    expect(fill().a, isNot(closeTo(before.a, 0.01)));

    await tester.pumpWidget(const SizedBox());
    expect(
      SchedulerBinding.instance.transientCallbackCount,
      idleCallbacks,
      reason: 'the shared ticker stops once nothing is loading',
    );
  });
}

class _LocalizedHarness extends StatelessWidget {
  const _LocalizedHarness({
    required this.child,
    this.disableAnimations = false,
  });

  final Widget child;
  final bool disableAnimations;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: LooktaTheme.light,
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, appChild) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(disableAnimations: disableAnimations),
        child: appChild!,
      ),
      home: Scaffold(body: Center(child: child)),
    );
  }
}
