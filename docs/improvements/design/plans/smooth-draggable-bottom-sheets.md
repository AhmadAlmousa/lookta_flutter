# Fix: Small bottom sheets open and close with a stiff, mechanical motion

> Follow the steps in order. Run every check. If anything in "STOP if"
> happens, stop and report instead of improvising.

- **Link**: https://flutterpro.design/details/md/smooth-draggable-bottom-sheets
- **Needs new dependency**: none

## Why

Material's `showModalBottomSheet` animates on a fixed curve and throws away the
speed of your drag: a fast flick down closes at the same pace as a slow one,
and a sheet dragged past open just stops dead. In an app built on Material 3
Expressive motion — this one defines its own spring curves in
`lib/app/theme/lookta_tokens.dart` — the stock sheet is the one surface that
does not move like the rest of it.

## Where

Two small, non-scrolling sheets.

```dart
// lib/features/catalog/presentation/pages/search_page.dart:317 — current
    final chosen = await showModalBottomSheet<CatalogSort>(
      context: context,
      useSafeArea: true,
      showDragHandle: true,
      constraints: const BoxConstraints(maxWidth: 720),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
```

```dart
// lib/features/admin/presentation/homepage_block_sheet.dart:662 — current
  return showModalBottomSheet<String>(
    context: context,
    showDragHandle: true,
    builder: (context) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
```

Both are `Column(mainAxisSize: MainAxisSize.min)` — they are only as tall as
their content, which is exactly what this route is for.

## The fix

Add the article's spring-driven route as a shared widget, then swap those two
call sites onto it.

### Two adaptations this codebase needs

- **No dot shorthands.** The article writes `type: .transparency`,
  `alignment: .bottomCenter`, `borderRadius: const .vertical(...)`. Write every
  one out in full; nothing in this codebase uses the shorthand form.
- **No hardcoded white.** The article's `SheetContainer` paints
  `Colors.white`, which would be wrong in dark mode. Use the scheme and the
  app's own shape token, the way every other surface in
  `lib/shared/widgets/` does.

### New file

Create `lib/shared/widgets/lookta_spring_sheet.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';

import '../../app/theme/lookta_tokens.dart';

/// Shows a modal sheet anchored to the bottom edge of the screen.
///
/// A spring-driven replacement for `showModalBottomSheet`. The sheet enters
/// and exits on springs, and dragging it drives the route animation directly,
/// so the velocity of a released flick carries into the open or close.
///
/// For small sheets that size to their content. Build the content as a
/// `Column` with `MainAxisSize.min` and put no scrollable inside it — a
/// scrollable steals the drag and the sheet stops closing with it.
Future<T?> showLooktaSpringSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
}) {
  return Navigator.of(context).push(LooktaSpringSheetRoute<T>(builder: builder));
}

/// A route that shows a spring-driven modal sheet at the bottom of the screen.
class LooktaSpringSheetRoute<T> extends PopupRoute<T> {
  /// Creates a spring sheet route showing [builder]'s widget.
  LooktaSpringSheetRoute({required this.builder, super.settings});

  /// Builds the content of the sheet.
  final WidgetBuilder builder;

  // SwiftUI's .smooth spring as plain numbers: critically damped, stiffness
  // 4pi^2 / duration^2, at 300ms in and 200ms out.
  static const _enterSpring = SpringDescription(
    mass: 1,
    stiffness: 438.6,
    damping: 41.9,
  );
  static const _exitSpring = SpringDescription(
    mass: 1,
    stiffness: 987,
    damping: 62.8,
  );

  // Resistance applied when dragging past fully open.
  static const double _overdragResistance = 100;

  // Thresholds past which a released drag closes the sheet: flick speed in
  // sheet heights per second, or resting position as a fraction of height.
  static const double _closeVelocity = 0.9;
  static const double _closePosition = 0.5;

  // Release velocity in sheet heights per second, positive downward, carried
  // from the drag into the close simulation.
  double? _releaseVelocity;

  bool _popped = false;

  @override
  Color? get barrierColor => const Color(0x8A000000);

  @override
  bool get barrierDismissible => true;

  @override
  String? get barrierLabel => null;

  @override
  Duration get transitionDuration => const Duration(milliseconds: 300);

  @override
  Duration get reverseTransitionDuration => const Duration(milliseconds: 200);

  // The scrim fades with the clamped animation so dragging past fully open
  // does not push the barrier curve out of range. The slide reads the raw
  // controller.
  @override
  Animation<double>? get animation {
    final raw = super.animation;
    if (raw == null) {
      return null;
    }
    return _ClampedAnimation(raw);
  }

  @override
  AnimationController createAnimationController() {
    return AnimationController.unbounded(
      duration: transitionDuration,
      reverseDuration: reverseTransitionDuration,
      vsync: navigator!,
    );
  }

  @override
  Simulation? createSimulation({required bool forward}) {
    final velocity = _releaseVelocity ?? 0;
    _releaseVelocity = null;
    return SpringSimulation(
      forward ? _enterSpring : _exitSpring,
      controller?.value ?? 0,
      forward ? 1 : 0,
      -velocity,
      snapToEnd: true,
    );
  }

  @override
  bool didPop(T? result) {
    _popped = true;
    return super.didPop(result);
  }

  void _dragBy(double relativeDelta) {
    if (_popped) {
      return;
    }
    final controller = this.controller!;
    var delta = relativeDelta;
    if (controller.value > 1) {
      final overshoot = controller.value - 1;
      delta *= 1 / (1 + overshoot * _overdragResistance);
    }
    controller.value -= delta;
  }

  void _endDrag(double relativeVelocity) {
    if (_popped) {
      return;
    }
    final controller = this.controller!;
    final value = controller.value;

    if (value > 1) {
      // Dragged past fully open: settle back, damping the velocity by the
      // same resistance that was applied during the drag.
      final overshoot = value - 1;
      final damped = relativeVelocity / (1 + overshoot * _overdragResistance);
      controller.animateWith(
        SpringSimulation(_enterSpring, value, 1, -damped, snapToEnd: true),
      );
      return;
    }

    final close = switch (relativeVelocity) {
      > _closeVelocity => true,
      < -_closeVelocity => false,
      _ => value < _closePosition,
    };

    if (close) {
      _releaseVelocity = relativeVelocity;
      navigator?.pop();
    } else {
      controller.animateWith(
        SpringSimulation(
          _enterSpring,
          value,
          1,
          -relativeVelocity,
          snapToEnd: true,
        ),
      );
    }
  }

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
    return Align(
      alignment: Alignment.bottomCenter,
      child: AnimatedBuilder(
        animation: controller!,
        builder: (context, child) => FractionalTranslation(
          translation: Offset(0, 1 - controller!.value),
          child: child,
        ),
        child: Builder(
          builder: (context) {
            // Drag deltas are normalised by the sheet's own height, so the
            // gesture and the route animation share one coordinate space.
            double height() => context.size?.height ?? 1;
            return GestureDetector(
              excludeFromSemantics: true,
              onVerticalDragUpdate: (details) =>
                  _dragBy(details.primaryDelta! / height()),
              onVerticalDragEnd: (details) =>
                  _endDrag(details.velocity.pixelsPerSecond.dy / height()),
              onVerticalDragCancel: () => _endDrag(0),
              child: SizedBox(
                width: double.infinity,
                child: _SheetSurface(child: builder(context)),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// The surface every spring sheet sits on.
class _SheetSurface extends StatelessWidget {
  const _SheetSurface({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Material(
      type: MaterialType.transparency,
      child: ClipRRect(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(context.shapes.large),
        ),
        child: ColoredBox(
          color: Theme.of(context).colorScheme.surfaceContainerLow,
          child: child,
        ),
      ),
    );
  }
}

/// Forwards [parent] with its value clamped to 0..1, for consumers such as
/// the modal barrier that should not see values past fully open.
class _ClampedAnimation extends Animation<double>
    with AnimationWithParentMixin<double> {
  _ClampedAnimation(this.parent);

  @override
  final Animation<double> parent;

  @override
  double get value => parent.value.clamp(0, 1);
}
```

`context.shapes` is the app's `LooktaShapes` theme extension, reached through
`lib/app/theme/lookta_tokens.dart` — the same import other shared widgets use
for `context.shapes.medium`. `large` is 16, declared at
`lib/app/theme/lookta_tokens.dart:77`.

### The call sites

`showModalBottomSheet`'s `showDragHandle`, `useSafeArea` and `constraints` have
no equivalent on this route: the drag now works on the whole sheet, and the
content already wraps itself in `SafeArea`. Drop those arguments and keep the
`builder` exactly as it is.

```dart
// target — lib/features/catalog/presentation/pages/search_page.dart:317
    final chosen = await showLooktaSpringSheet<CatalogSort>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          // ...unchanged
```

```dart
// target — lib/features/admin/presentation/homepage_block_sheet.dart:662
  return showLooktaSpringSheet<String>(
    context: context,
    builder: (context) => SafeArea(
      // ...unchanged
```

Add the import to both files, matching the `../` depth of the other
`shared/widgets` imports already there.

## Steps

1. Create `lib/shared/widgets/lookta_spring_sheet.dart` with the file above.
2. Swap `lib/features/catalog/presentation/pages/search_page.dart:317` to
   `showLooktaSpringSheet<CatalogSort>`, dropping `useSafeArea`,
   `showDragHandle` and `constraints`. Add the import.
3. Swap `lib/features/admin/presentation/homepage_block_sheet.dart:662` to
   `showLooktaSpringSheet<String>`, dropping `showDragHandle`. Add the import.
4. Run `dart format` on the three changed files.
5. Manually: open Search, tap Sort, and flick the sheet down fast then slowly —
   the close should follow the speed of the flick. Confirm it looks right in
   both light and dark.

## Check it

- `dart analyze` exits clean.
- `grep -c "class LooktaSpringSheetRoute" lib/shared/widgets/lookta_spring_sheet.dart`
  → `1`
- `grep -c "Colors.white" lib/shared/widgets/lookta_spring_sheet.dart` → `0`
- `grep -c "showLooktaSpringSheet" lib/features/catalog/presentation/pages/search_page.dart`
  → `2` (import plus use).
- `grep -c "showModalBottomSheet" lib/features/catalog/presentation/pages/search_page.dart`
  → `1` (only the filters sheet remains).
- `grep -c "showLooktaSpringSheet" lib/features/admin/presentation/homepage_block_sheet.dart`
  → `2`
- `grep -c "showModalBottomSheet" lib/features/admin/presentation/homepage_block_sheet.dart`
  → `2` (the two `isScrollControlled` sheets remain).
- `flutter test` passes.

## Don't touch

- `lib/features/catalog/presentation/pages/search_page.dart:286` and
  `lib/features/admin/presentation/homepage_block_sheet.dart:55` and `:149`.
  All three are `isScrollControlled: true` full-height sheets with scrollable
  content — a different rule covers those, and this route explicitly does not
  suit a scrollable child.
- `lib/features/engagement/presentation/watchlists_page.dart:343`. Its content
  is a `SingleChildScrollView`, which would steal the drag.
- `lib/shared/widgets/lookta_emoji_picker.dart:129`. Also
  `isScrollControlled`, with a grid inside.
- `bottomSheetTheme` in `lib/app/theme/lookta_theme.dart`. The remaining
  `showModalBottomSheet` sheets still use it.
- No new dependencies.

## STOP if

- Either call site does not match its excerpt in "Where".
- The revision-history sheet's `FutureBuilder` turns out to build a
  `ListView` or any other scrollable — then it is not a small non-scrolling
  sheet and must be left on `showModalBottomSheet`. Report it.
- The sheet does not close on a downward flick, or the scrim does not fade.
- A check fails twice.

## When you're done

The Search sort chooser and the admin revision-history sheet now open on a
spring and close at the speed you flick them, instead of on a fixed curve. Open
Search, tap Sort, and flick the sheet down.
