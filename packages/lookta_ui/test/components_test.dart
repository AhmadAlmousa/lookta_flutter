import 'package:flutter_test/flutter_test.dart';
import 'package:lookta_ui/lookta_ui.dart';
import 'package:material_ui/material_ui.dart';

Widget host(Widget child, {TextDirection direction = TextDirection.ltr}) =>
    MaterialApp(
      theme: LooktaUiTheme.of(
        Brightness.light,
        direction == TextDirection.rtl ? 'ar' : 'en',
      ),
      home: Directionality(
        textDirection: direction,
        child: Scaffold(body: Center(child: child)),
      ),
    );

void main() {
  test('prices use Latin digits and decimals only when needed', () {
    expect(const LooktaPrice(1240, 'SAR').digits, '1,240');
    expect(const LooktaPrice(68.5, 'SAR').digits, '68.50');
    expect(const LooktaPrice(68.5, 'AED').spoken, '68.50 AED');
  });

  testWidgets('saving is a labelled toggle at least 48 points across', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    var saved = false;
    await tester.pumpWidget(
      host(
        StatefulBuilder(
          builder: (context, setState) => FrameSave(
            saved: saved,
            label: 'Save the lamp',
            onChanged: (value) => setState(() => saved = value),
          ),
        ),
      ),
    );
    expect(tester.getSize(find.byType(FrameSave)).width, greaterThan(47));
    expect(tester.getSize(find.byType(FrameSave)).height, greaterThan(47));
    await tester.tap(find.bySemanticsLabel('Save the lamp'));
    await tester.pumpAndSettle();
    expect(saved, isTrue);
    handle.dispose();
  });

  testWidgets('a text action starts where its paragraph starts', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(
        SizedBox(
          width: 300,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [TextAction(label: 'امسح', onTap: () {})],
          ),
        ),
        direction: TextDirection.rtl,
      ),
    );
    final column = tester.getTopRight(find.byType(Column).last).dx;
    expect(tester.getTopRight(find.text('امسح')).dx, moreOrLessEquals(column));
  });

  testWidgets('controls over a photo close into a bar once it has gone', (
    tester,
  ) async {
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    await tester.pumpWidget(
      host(
        PhotoBar(
          title: 'The lamp',
          photoHeight: 400,
          backLabel: 'Back',
          child: SingleChildScrollView(
            controller: scroll,
            child: const SizedBox(height: 3000),
          ),
        ),
      ),
    );
    double shown() => tester
        .widget<Opacity>(
          find.ancestor(
            of: find.text('The lamp'),
            matching: find.byType(Opacity),
          ),
        )
        .opacity;
    expect(shown(), 0);
    scroll.jumpTo(500);
    await tester.pump();
    expect(shown(), 1);
  });

  testWidgets('vellum turns to solid paper when more contrast is asked for', (
    tester,
  ) async {
    Future<BackdropFilter> lay({required bool contrast}) async {
      await tester.pumpWidget(
        host(
          MediaQuery(
            data: MediaQueryData(highContrast: contrast),
            child: const Vellum(child: SizedBox.square(dimension: 40)),
          ),
        ),
      );
      return tester.widget(find.byType(BackdropFilter));
    }

    expect((await lay(contrast: false)).enabled, isTrue);
    expect((await lay(contrast: true)).enabled, isFalse);
    final sheet = tester.widget<DecoratedBox>(
      find.descendant(
        of: find.byType(Vellum),
        matching: find.byType(DecoratedBox),
      ),
    );
    expect(
      (sheet.decoration as BoxDecoration).color,
      LooktaPalette.light.paper,
    );
  });
}
