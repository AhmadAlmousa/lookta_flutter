import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/app/theme/lookta_theme.dart';
import 'package:lookta/shared/widgets/lookta_expressive.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('selected icon control changes artwork without scaling', (
    tester,
  ) async {
    var selected = false;

    await tester.pumpWidget(
      MaterialApp(
        theme: LooktaTheme.light,
        home: StatefulBuilder(
          builder: (context, setState) => Scaffold(
            body: Center(
              child: LooktaMorphingIconButton(
                icon: Icons.favorite_border_rounded,
                selectedIcon: Icons.favorite_rounded,
                selected: selected,
                tooltip: 'Save',
                onPressed: () => setState(() => selected = !selected),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.byTooltip('Save'));
    await tester.pumpAndSettle();

    expect(selected, isTrue);
    expect(find.byIcon(Icons.favorite_rounded), findsOneWidget);
    expect(find.byType(AnimatedScale), findsNothing);
  });
}
