import 'package:flutter/widget_previews.dart';
import 'package:material_ui/material_ui.dart';

import '../../shared/widgets/lookta_expressive.dart';
import 'lookta_theme.dart';

/// Interactive compact navigation specimen for the Widget Previewer.
@Preview(
  name: 'Expressive navigation',
  group: 'Material 3 Expressive',
  size: Size(412, 180),
)
Widget expressiveNavigationPreview() =>
    const _PreviewFrame(child: _NavigationPreview());

/// Interactive shape and selection specimen for the Widget Previewer.
@Preview(
  name: 'Morphing controls',
  group: 'Material 3 Expressive',
  size: Size(412, 220),
)
Widget expressiveControlsPreview() =>
    const _PreviewFrame(child: _ControlPreview());

class _PreviewFrame extends StatelessWidget {
  const _PreviewFrame({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: LooktaTheme.light,
      darkTheme: LooktaTheme.dark,
      home: Scaffold(body: Center(child: child)),
    );
  }
}

class _NavigationPreview extends StatefulWidget {
  const _NavigationPreview();

  @override
  State<_NavigationPreview> createState() => _NavigationPreviewState();
}

class _NavigationPreviewState extends State<_NavigationPreview> {
  var _selected = 0;

  @override
  Widget build(BuildContext context) {
    return LooktaExpressiveNavigationBar(
      selectedIndex: _selected,
      onDestinationSelected: (index) => setState(() => _selected = index),
      destinations: const [
        LooktaNavigationDestination(
          label: 'الرئيسية',
          icon: Icons.auto_awesome_outlined,
          selectedIcon: Icons.auto_awesome_rounded,
        ),
        LooktaNavigationDestination(
          label: 'استكشاف',
          icon: Icons.search_rounded,
        ),
        LooktaNavigationDestination(
          label: 'المفضلة',
          icon: Icons.favorite_border_rounded,
          selectedIcon: Icons.favorite_rounded,
        ),
        LooktaNavigationDestination(
          label: 'حسابي',
          icon: Icons.account_circle_outlined,
          selectedIcon: Icons.account_circle_rounded,
        ),
      ],
    );
  }
}

class _ControlPreview extends StatefulWidget {
  const _ControlPreview();

  @override
  State<_ControlPreview> createState() => _ControlPreviewState();
}

class _ControlPreviewState extends State<_ControlPreview> {
  var _saved = false;
  var _tab = 0;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          LooktaExpressiveTabs<int>(
            selected: _tab,
            onSelected: (value) => setState(() => _tab = value),
            tabs: const [
              LooktaTab(value: 0, label: 'نظرة عامة'),
              LooktaTab(value: 1, label: 'الشحن'),
              LooktaTab(value: 2, label: 'الموثوقية'),
            ],
          ),
          const SizedBox(height: 24),
          LooktaMorphingIconButton(
            selected: _saved,
            tooltip: 'حفظ',
            icon: Icons.favorite_border_rounded,
            selectedIcon: Icons.favorite_rounded,
            onPressed: () => setState(() => _saved = !_saved),
          ),
        ],
      ),
    );
  }
}
