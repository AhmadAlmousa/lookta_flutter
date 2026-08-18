# Fix: Horizontal rails stop 20px short of the screen edge instead of sliding past it

> Follow the steps in order. Run every check. If anything in "STOP if"
> happens, stop and report instead of improvising.

- **Link**: https://flutterpro.design/details/md/horizontal-list-padding
- **Needs new dependency**: none

## Why

Every page's content sits inside a 20px horizontal gutter. A horizontal rail
nested in that gutter cannot reach the screen edge: cards appear to stop and
vanish at an invisible line 20px in, instead of sliding off the edge the way a
rail should. It makes the rail look boxed rather than continuous, and it wastes
40px of a phone's width on the row that most needs it.

## Where

The gutter comes from `LooktaPage`:

```dart
// lib/shared/widgets/lookta_page.dart:9 — current
  const LooktaPage({
    required this.child,
    this.maxWidth = 1180,
    this.padding = const EdgeInsets.fromLTRB(20, 12, 20, 120),
    super.key,
  });
```

and, for Home's pinned header, from a `Padding` in the header delegate:

```dart
// lib/features/catalog/presentation/pages/home_page.dart:121 — current
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
```

Four rails sit directly in a page column and are clipped by that 20px:

```dart
// lib/features/catalog/presentation/pages/home_page.dart:173 — current
    return ListView.separated(
      key: const ValueKey('home-category-chips'),
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.zero,
```

```dart
// lib/features/catalog/presentation/pages/home_page.dart:329 — current
    return SizedBox(
      height: height,
      child: ListView.separated(
        key: const ValueKey('today-edit-rail'),
        scrollDirection: Axis.horizontal,
        itemCount: companions.length + 1,
```

```dart
// lib/features/catalog/presentation/widgets/home_grid.dart:487 — current
        return SizedBox(
          height: itemHeight,
          child: ListView.separated(
            key: const ValueKey('responsive-product-rail'),
            scrollDirection: Axis.horizontal,
            itemCount: products.length,
```

```dart
// lib/features/catalog/presentation/widgets/product_content_blocks.dart:295 — current
          SizedBox(
            height: 168,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: variants.length,
```

None of the four carries horizontal padding of its own — `_CategoryChips`
explicitly sets `EdgeInsets.zero`.

## The fix

The article's literal fix is to strip the padding from the page scrollable and
give it to each child. That is the wrong shape here: `LooktaPage` supplies the
gutter for 29 screens and hundreds of children, and unwinding it would rewrite
all of them.

Take the same outcome by the other route — let the four rails escape the gutter
and carry their own padding. That is one small widget plus four wrappers, and
every other page child keeps the gutter it expects.

`Padding` and `Container(margin:)` both assert on negative insets, so the
escape uses `OverflowBox`.

### New file

Create `lib/shared/widgets/lookta_bleed.dart`:

```dart
import 'package:flutter/material.dart';

/// Lets a horizontal rail run past the page's reading gutter to the edge.
///
/// Page content sits inside [LooktaPage]'s 20px horizontal padding, which
/// stops a rail 20px short of the screen on both sides so its cards appear to
/// vanish at an invisible line. This widens the child by that gutter on each
/// side; the child then carries its own leading padding, so the first card
/// still lines up with the text above it while later cards slide off the edge.
class LooktaBleed extends StatelessWidget {
  /// Widens [child] by [gutter] on each side.
  const LooktaBleed({required this.child, this.gutter = 20, super.key});

  /// The page gutter to escape, matching [LooktaPage]'s horizontal padding.
  final double gutter;

  /// The horizontal scrollable to widen.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (!constraints.hasBoundedWidth) {
          return child;
        }
        return OverflowBox(
          maxWidth: constraints.maxWidth + gutter * 2,
          alignment: Alignment.center,
          child: child,
        );
      },
    );
  }
}
```

`Alignment.center` rather than a directional alignment on purpose: the widening
is symmetric, so the child is centred in both reading directions and no RTL
branch is needed.

### Applying it

Each rail gets wrapped and gains its own directional padding equal to the
gutter it escaped, so the first card still aligns with the heading above it.

```dart
// target — lib/features/catalog/presentation/pages/home_page.dart:173
    return LooktaBleed(
      child: ListView.separated(
        key: const ValueKey('home-category-chips'),
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsetsDirectional.symmetric(horizontal: 20),
        itemCount: categories.length + 1,
        separatorBuilder: (context, index) => const SizedBox(width: 8),
        // ...unchanged
      ),
    );
```

```dart
// target — lib/features/catalog/presentation/pages/home_page.dart:329
    return SizedBox(
      height: height,
      child: LooktaBleed(
        child: ListView.separated(
          key: const ValueKey('today-edit-rail'),
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsetsDirectional.symmetric(horizontal: 20),
          itemCount: companions.length + 1,
          // ...unchanged
        ),
      ),
    );
```

`home_grid.dart:487` and `product_content_blocks.dart:295` take the same shape:
`LooktaBleed` inside the sizing `SizedBox`, `padding:` added to the
`ListView.separated`.

Note `EdgeInsetsDirectional`, not `EdgeInsets` — this app is Arabic-first and
the leading edge flips.

### If a rail is already wrapped in `LooktaEdgeFade`

Some of these rails may already carry a `LooktaEdgeFade` wrapper that fades
their trailing edge. Where one is present, put `LooktaBleed` **outside** it and
`LooktaEdgeFade` **inside**, so the fade covers the full widened rail rather
than only the part inside the gutter:

```dart
LooktaBleed(
  child: LooktaEdgeFade(
    child: ListView.separated(...),
  ),
)
```

If `grep -c LooktaEdgeFade <file>` returns 0 for a file, ignore this section
for that file.

## Steps

1. Create `lib/shared/widgets/lookta_bleed.dart` with the file above.
2. `lib/features/catalog/presentation/pages/home_page.dart:173` — wrap in
   `LooktaBleed`, replace `padding: EdgeInsets.zero` with
   `padding: const EdgeInsetsDirectional.symmetric(horizontal: 20)`.
3. `lib/features/catalog/presentation/pages/home_page.dart:329` — wrap in
   `LooktaBleed`, add the same `padding:`.
4. `lib/features/catalog/presentation/widgets/home_grid.dart:487` — same.
5. `lib/features/catalog/presentation/widgets/product_content_blocks.dart:295`
   — same.
6. Add the `lookta_bleed.dart` import to the three feature files, matching the
   `../` depth of the other `shared/widgets` imports already there.
7. Run `dart format` on the four changed files.

## Check it

- `dart analyze` exits clean.
- `grep -c "class LooktaBleed" lib/shared/widgets/lookta_bleed.dart` → `1`
- `grep -c "LooktaBleed" lib/features/catalog/presentation/pages/home_page.dart`
  → `3` (import plus two uses).
- `grep -c "LooktaBleed" lib/features/catalog/presentation/widgets/home_grid.dart`
  → `2`
- `grep -c "LooktaBleed" lib/features/catalog/presentation/widgets/product_content_blocks.dart`
  → `2`
- `grep -c "EdgeInsets.zero" lib/features/catalog/presentation/pages/home_page.dart`
  → `0`
- `flutter test` passes.
- Manual, both languages: on Home, scroll the category rail and confirm chips
  now run off the screen edge rather than stopping short, while the first chip
  still lines up with the search field above it.

## Don't touch

- `LooktaPage`'s `padding` default and the nine call sites that override it.
  The gutter is correct for text and cards; only rails escape it.
- `lib/features/curator/presentation/image_studio_sheet.dart:244`. That rail
  already sets `padding: const EdgeInsets.symmetric(horizontal: 16)` and sits
  in a sheet, so it is already doing the right thing.
- `lib/features/admin/presentation/product_review_page.dart:165`. That rail is
  inside an `AdminCard` — a bounded surface with its own edges. Items *should*
  stop at the card, not run past it.
- `lib/features/admin/presentation/admin_jobs_page.dart:279`. A horizontal
  scroll of JSON text, not a rail of items.
- No new dependencies.

## STOP if

- Any of the four excerpts in "Where" does not match the file.
- `LooktaPage`'s constructor no longer has the `(20, 12, 20, 120)` default —
  the 20px gutter this plan escapes would no longer be the right number.
- After the change, a rail is clipped at the viewport edge instead of running
  under it, or Home reports a layout overflow. Report it rather than adding a
  `ClipRect`.
- A check fails twice.

## When you're done

Home's category chips, the Today's Edit rail, the editorial product rails and
the product-detail variant options now run to the screen edge and slide off it,
while their first card still lines up with the heading above. Open Home on a
phone and swipe the category rail.
