# Fix: The end of a scrolling page sits under the system navigation bar

> Follow the steps in order. Run every check. If anything in "STOP if"
> happens, stop and report instead of improvising.

- **Link**: https://flutterpro.design/details/md/safe-area-replacement
- **Needs new dependency**: none

## Why

Every page in this app ends with a fixed amount of bottom padding — 60, 120,
140 or 210 logical pixels depending on the screen — chosen by hand rather than
from the device. The system navigation bar is not a fixed height: a gesture bar
is short, a three-button bar is tall, and some devices are taller still. On the
screens with the smallest padding (the sign-in and set-password pages, at 60)
the last control ends up crowded against, or under, that bar.

Wrapping the content in `SafeArea` is the wrong repair — it shrinks the
viewport, so items get cut off as they scroll past the bottom instead of
sliding under the bar. The app already knows this: `LooktaPage` passes
`bottom: false` for exactly that reason. What is missing is the padding that
should have replaced it.

## Where

`LooktaPage` is the single surface every page's content goes through — 30 call
sites across 29 screens. It disables the bottom `SafeArea` and applies a
caller-supplied fixed padding:

```dart
// lib/shared/widgets/lookta_page.dart:6 — current
/// Applies Lookta's tactile paper background and readable width constraints.
class LooktaPage extends StatelessWidget {
  /// Creates an editorial page surface.
  const LooktaPage({
    required this.child,
    this.maxWidth = 1180,
    this.padding = const EdgeInsets.fromLTRB(20, 12, 20, 120),
    super.key,
  });

  /// Page content.
  final Widget child;

  /// Largest content width on wide windows.
  final double maxWidth;

  /// Padding within the readable content area.
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: CustomPaint(
        painter: _PaperPainter(
          color: Theme.of(
            context,
          ).colorScheme.onSurfaceVariant.withValues(alpha: 0.045),
          devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
        ),
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: FocusTraversalGroup(
              policy: ReadingOrderTraversalPolicy(),
              child: Padding(padding: padding, child: child),
            ),
          ),
        ),
      ),
    );
  }
}
```

Nothing anywhere reads the device inset. Verify before starting:

```
grep -rn "viewPaddingOf\|viewPadding" lib --include=*.dart   # expect: no output
```

The nine call sites that override the padding, and the value each uses:

```
lib/features/catalog/presentation/pages/search_page.dart:171        (20, 8, 20, 120)
lib/features/catalog/presentation/pages/home_page.dart:61           (20, 4, 20, 120)
lib/features/catalog/presentation/pages/product_detail_page.dart:404  (20, 8, 20, 210)
lib/features/catalog/presentation/pages/product_detail_page.dart:457  (20, 20, 20, 0)
lib/features/catalog/presentation/pages/product_detail_page.dart:471  (20, 8, 20, 210)
lib/features/catalog/presentation/pages/product_detail_page.dart:1080 (20, 8, 20, 80)
lib/features/auth/presentation/auth_page.dart:60                    (20, 0, 20, 60)
lib/features/auth/presentation/set_password_page.dart:111           (20, 0, 20, 60)
lib/features/curator/presentation/product_editor_page.dart:905      (20, 12, 20, 140)
```

The other 21 call sites take the default `(20, 12, 20, 120)`.

One of those nine is **not** the end of its page. `product_detail_page.dart:455`
is a `SliverToBoxAdapter` in the middle of a `CustomScrollView`, with two more
slivers after it — which is why its bottom padding is 0:

```dart
// lib/features/catalog/presentation/pages/product_detail_page.dart:454 — current
        SliverToBoxAdapter(
          child: LooktaPage(
            maxWidth: 1120,
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            child: identity,
          ),
        ),
        SliverPersistentHeader(
```

## The fix

Two parts: the article's `BottomPadding` helper, and one opt-out flag on
`LooktaPage` so the mid-scroll section above does not get an inset it should
not have.

### Why additive, and why it cannot double-count

The inset is **added** to the declared padding rather than maxed against it.
The declared values are content breathing room and clearance for the floating
UI (the product detail action bar needs its 210); the system bar is a separate
physical obstruction on top of that.

This cannot double-count on the shopper screens. `Scaffold` passes
`removeBottomPadding: widget.bottomNavigationBar != null` for its body, and
`MediaQueryData.removePadding` reduces `viewPadding.bottom` by `padding.bottom`
as well. So inside the shopper shell — which does have a
`bottomNavigationBar` — `MediaQuery.viewPaddingOf(context).bottom` already
reads 0, and the console, auth and curator pages (no bottom bar) read the real
bar height. That is exactly the split we want.

### New file

Create `lib/shared/widgets/lookta_bottom_padding.dart`:

```dart
import 'package:flutter/widgets.dart';

/// Space as tall as the device's bottom system bar.
///
/// `SafeArea` is the wrong tool at the end of a scrollable: it shrinks the
/// viewport, so items are cut off as they pass the bottom rather than sliding
/// under the bar. This adds breathing room instead, sized from the device
/// rather than guessed, so a tall three-button bar and a short gesture bar
/// both get what they need.
class LooktaBottomPadding extends StatelessWidget {
  /// Creates a spacer as tall as the bottom system bar.
  const LooktaBottomPadding({this.minimum = 16, super.key});

  /// Smallest height to use when the device has no bottom bar.
  final double minimum;

  /// Height of the bottom system bar, or [minimum] when it is smaller.
  ///
  /// Reads `viewPadding` rather than `padding` so the value does not collapse
  /// while the keyboard is open.
  static double of(BuildContext context, {double minimum = 16}) {
    final inset = MediaQuery.viewPaddingOf(context).bottom;
    return inset > minimum ? inset : minimum;
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(height: of(context, minimum: minimum));
  }
}
```

The article names this `BottomPadding`; it is prefixed `Lookta` here to match
every other shared widget in `lib/shared/widgets/`.

### LooktaPage

```dart
// target — lib/shared/widgets/lookta_page.dart
/// Applies Lookta's tactile paper background and readable width constraints.
class LooktaPage extends StatelessWidget {
  /// Creates an editorial page surface.
  const LooktaPage({
    required this.child,
    this.maxWidth = 1180,
    this.padding = const EdgeInsets.fromLTRB(20, 12, 20, 120),
    this.insetBottom = true,
    super.key,
  });

  /// Page content.
  final Widget child;

  /// Largest content width on wide windows.
  final double maxWidth;

  /// Padding within the readable content area.
  final EdgeInsetsGeometry padding;

  /// Whether to add the device's bottom system bar height below [padding].
  ///
  /// True for a page that ends its own scroll, which is nearly all of them.
  /// False for a section that has more content after it, where the inset
  /// would open a gap in the middle of the page.
  final bool insetBottom;

  @override
  Widget build(BuildContext context) {
    final resolved = padding.resolve(Directionality.of(context));
    final effective = insetBottom
        ? resolved.copyWith(
            bottom:
                resolved.bottom +
                LooktaBottomPadding.of(context, minimum: 0),
          )
        : resolved;
    return SafeArea(
      bottom: false,
      child: CustomPaint(
        painter: _PaperPainter(
          color: Theme.of(
            context,
          ).colorScheme.onSurfaceVariant.withValues(alpha: 0.045),
          devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
        ),
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: FocusTraversalGroup(
              policy: ReadingOrderTraversalPolicy(),
              child: Padding(padding: effective, child: child),
            ),
          ),
        ),
      ),
    );
  }
}
```

`minimum: 0` here because the declared padding already supplies the breathing
room; this call adds only the bar itself, and nothing when there is no bar.

Add the import to `lib/shared/widgets/lookta_page.dart`, in the relative group
after the `package:` imports:

```dart
import 'lookta_bottom_padding.dart';
```

### The one opt-out

```dart
// target — lib/features/catalog/presentation/pages/product_detail_page.dart:454
        SliverToBoxAdapter(
          child: LooktaPage(
            maxWidth: 1120,
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            insetBottom: false,
            child: identity,
          ),
        ),
```

That is the only call site that needs it. Every other `LooktaPage` in the app
is the whole content of its scroll view, so the default `true` is right.

## Steps

1. Create `lib/shared/widgets/lookta_bottom_padding.dart` with the file above.
2. Edit `lib/shared/widgets/lookta_page.dart`: add the import, the
   `insetBottom` field and its doc comment, and replace the `build` body with
   the target above. Leave `_PaperPainter` and `WorkspaceBackButton` in that
   file untouched.
3. Add `insetBottom: false,` to the `LooktaPage` at
   `lib/features/catalog/presentation/pages/product_detail_page.dart:455`, the
   one whose padding is `(20, 20, 20, 0)`. Do not add it to the other three
   `LooktaPage` uses in that file.
4. Run `dart format` on the three changed files.
5. Manually check on a device or emulator with three-button navigation
   enabled: open Sign in (`/login`), scroll to the bottom, and confirm the
   last button clears the bar. Then switch the device to gesture navigation
   and confirm the gap shrinks rather than staying at the three-button size.

## Check it

- `dart analyze` exits clean.
- `grep -c "class LooktaBottomPadding" lib/shared/widgets/lookta_bottom_padding.dart`
  → `1`
- `grep -c "viewPaddingOf" lib/shared/widgets/lookta_bottom_padding.dart` → `1`
- `grep -c "insetBottom" lib/shared/widgets/lookta_page.dart` → `3`
  (field, doc-referenced parameter, and the `build` use).
- `grep -c "insetBottom: false" lib/features/catalog/presentation/pages/product_detail_page.dart`
  → `1`
- `grep -c "SafeArea" lib/shared/widgets/lookta_page.dart` → `1` — the
  `bottom: false` `SafeArea` stays; it is still doing the top inset.
- `flutter test` passes.

## Don't touch

- The `SafeArea(bottom: false)` in `LooktaPage`. It handles the *top* inset and
  removing it would push content under the status bar. The article warns
  against `SafeArea` at the *bottom* of a scrollable, which this code already
  avoids.
- The nine declared padding values. They are content spacing and clearance for
  floating UI, decided per screen; this fix adds to them, it does not replace
  them.
- `lib/shared/widgets/lookta_expressive.dart`'s
  `LooktaExpressiveNavigationBar`. It already wraps itself in
  `SafeArea(top: false)`, which is correct for a bar pinned to the bottom
  edge — that is not a scrollable and not in scope.
- Bottom sheets and dialogs. They manage their own insets
  (`useSafeArea: true`, `MediaQuery.viewInsetsOf`) and are not page scrollables.
- No new dependencies.

## STOP if

- `grep -rn "viewPadding" lib --include=*.dart` returns anything before you
  start.
- `lib/shared/widgets/lookta_page.dart` does not match the excerpt in "Where".
- More than one `LooktaPage` call site has a bottom padding of `0` — the plan
  assumed exactly one mid-scroll section and its opt-out list would be
  incomplete.
- After the change, a shopper screen (Home, Search, Likes) shows a visible gap
  above the navigation bar. That would mean the inset is double-counting and
  the reasoning in "Why additive" does not hold on your Flutter version; stop
  and report it.
- A check fails twice.

## When you're done

The bottom of every page now clears the device's navigation bar by the bar's
real height instead of a hand-picked number, so nothing crowds the edge on a
three-button device and nothing wastes space on a gesture device. Open the
sign-in page with three-button navigation on and scroll to the bottom.
