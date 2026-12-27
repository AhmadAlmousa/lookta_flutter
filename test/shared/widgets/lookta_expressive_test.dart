import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/app/theme/lookta_theme.dart';
import 'package:lookta/shared/widgets/lookta_expressive.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('navigation changes destination and morphs its indicator', (
    tester,
  ) async {
    var selectedIndex = 0;

    await tester.pumpWidget(
      MaterialApp(
        theme: LooktaTheme.light,
        home: StatefulBuilder(
          builder: (context, setState) => Scaffold(
            bottomNavigationBar: LooktaExpressiveNavigationBar(
              selectedIndex: selectedIndex,
              onDestinationSelected: (index) {
                setState(() => selectedIndex = index);
              },
              destinations: const [
                LooktaNavigationDestination(
                  label: 'Home',
                  icon: Icons.home_outlined,
                  selectedIcon: Icons.home_rounded,
                ),
                LooktaNavigationDestination(
                  label: 'Explore',
                  icon: Icons.search_outlined,
                  selectedIcon: Icons.search_rounded,
                ),
              ],
            ),
          ),
        ),
      ),
    );

    expect(find.byIcon(Icons.home_rounded), findsOneWidget);
    await tester.tap(find.text('Explore'));
    await tester.pumpAndSettle();

    expect(selectedIndex, 1);
    expect(find.byIcon(Icons.search_rounded), findsOneWidget);
  });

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
