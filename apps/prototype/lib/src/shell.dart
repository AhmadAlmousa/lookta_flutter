import 'package:lookta_ui/lookta_ui.dart';
import 'package:material_ui/material_ui.dart';

import 'app_state.dart';
import 'screens/discover.dart';
import 'screens/explore.dart';
import 'screens/saved.dart';
import 'screens/you.dart';

/// The four places, and the bar that moves between them.
class Shell extends StatefulWidget {
  /// Creates the shell.
  const Shell({super.key});

  @override
  State<Shell> createState() => ShellState();
}

/// Lets a page inside the shell move to another place.
class ShellState extends State<Shell> {
  final _scrolls = List.generate(4, (_) => ScrollController());
  int _index = 0;

  /// Goes to a place. Tapping the current one returns to its top.
  void go(int index) {
    if (index != _index) {
      setState(() => _index = index);
      return;
    }
    final scroll = _scrolls[index];
    if (!scroll.hasClients) return;
    if (context.reduceMotion) {
      scroll.jumpTo(0);
    } else {
      scroll.animateTo(
        0,
        duration: const Duration(milliseconds: 420),
        curve: LooktaFades.curve,
      );
    }
  }

  @override
  void dispose() {
    for (final scroll in _scrolls) {
      scroll.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: _index == 0,
    onPopInvokedWithResult: (popped, _) {
      if (!popped) setState(() => _index = 0);
    },
    child: Scaffold(
      extendBody: true,
      body: IndexedStack(
        index: _index,
        children: [
          for (final (index, screen) in [
            DiscoverScreen(scroll: _scrolls[0], onGo: go),
            ExploreScreen(scroll: _scrolls[1]),
            SavedScreen(scroll: _scrolls[2], onGo: go),
            YouScreen(scroll: _scrolls[3]),
          ].indexed)
            HeroMode(
              enabled: index == _index,
              child: TickerMode(enabled: index == _index, child: screen),
            ),
        ],
      ),
      bottomNavigationBar: FrameNavBar(
        index: _index,
        onSelect: go,
        items: [
          FrameNavItem(
            glyph: LooktaGlyph.discover,
            label: context.say('اكتشف', 'Discover'),
          ),
          FrameNavItem(
            glyph: LooktaGlyph.explore,
            label: context.say('تصفّح', 'Explore'),
          ),
          FrameNavItem(
            glyph: LooktaGlyph.saved,
            label: context.say('لقطاتي', 'Saved'),
            pulse: context.app.catches,
          ),
          FrameNavItem(
            glyph: LooktaGlyph.you,
            label: context.say('أنت', 'You'),
          ),
        ],
      ),
    ),
  );
}
