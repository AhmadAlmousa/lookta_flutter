# Fix: A horizontal rail gives no sign that there is more beside it

> Follow the steps in order. Run every check. If anything in "STOP if"
> happens, stop and report instead of improvising.

- **Link**: https://flutterpro.design/details/md/shader-mask
- **Needs new dependency**: none

## Why

When a horizontal rail's visible items happen to fit the width, and no card is
cut in half at the edge, nothing tells the user the rail scrolls. They see what
looks like a complete row and never swipe. Home alone has three such rails —
the category chips, Today's Edit, and the product rails inside editorial
blocks — plus the variant options on product detail.

## Where

No fade exists anywhere. Verify before starting:

```
grep -rn "ShaderMask" lib --include=*.dart    # expect: no output
```

Six horizontal rails, in two groups.

### Rails that sit directly in a page column

```dart
// lib/features/catalog/presentation/pages/home_page.dart:173 — current
    return ListView.separated(
      key: const ValueKey('home-category-chips'),
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.zero,
      itemCount: categories.length + 1,
      separatorBuilder: (context, index) => const SizedBox(width: 8),
```

```dart
// lib/features/catalog/presentation/pages/home_page.dart:329 — current
    return SizedBox(
      height: height,
      child: ListView.separated(
        key: const ValueKey('today-edit-rail'),
        scrollDirection: Axis.horizontal,
        itemCount: companions.length + 1,
        separatorBuilder: (context, index) => const SizedBox(width: 12),
```

```dart
// lib/features/catalog/presentation/widgets/home_grid.dart:487 — current
        return SizedBox(
          height: itemHeight,
          child: ListView.separated(
            key: const ValueKey('responsive-product-rail'),
            scrollDirection: Axis.horizontal,
            itemCount: products.length,
            separatorBuilder: (context, index) => const SizedBox(width: 14),
```

```dart
// lib/features/catalog/presentation/widgets/product_content_blocks.dart:295 — current
          SizedBox(
            height: 168,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: variants.length,
              separatorBuilder: (context, index) => const SizedBox(width: 12),
```

### Rails on a bounded surface

```dart
// lib/features/curator/presentation/image_studio_sheet.dart:244 — current
    return SizedBox(
      height: 62,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: versions.length,
```

```dart
// lib/features/admin/presentation/product_review_page.dart:165 — current
      child: SizedBox(
        height: 168,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: media.length,
          separatorBuilder: (_, _) => const SizedBox(width: 12),
```

## The fix

### Cost, and why the fade is trailing-edge only

`ShaderMask` with `BlendMode.dstIn` forces a `saveLayer` over the masked bounds
on every frame the rail repaints. Home shows up to three rails at once, so keep
each mask tight to the rail's own box — wrap the `ListView`, never the page or
the section around it — and fade one edge rather than two. That also reads
better: once the user has scrolled, they know there is a start behind them;
what they need is a hint that there is more ahead.

### RTL

This app is Arabic-first. A physical left-to-right gradient would fade the
wrong edge in Arabic. Use `AlignmentDirectional` for the gradient ends and pass
the ambient direction into `createShader`, which is what makes the directional
alignments resolve.

### New file

Create `lib/shared/widgets/lookta_edge_fade.dart`:

```dart
import 'package:flutter/material.dart';

/// Fades a horizontal rail's trailing edge so it reads as scrollable.
///
/// A rail whose items happen to fit the width shows no cut-off card, and then
/// nothing signals that it scrolls at all. The fade is the signal.
///
/// The mask costs a `saveLayer` over the child's bounds, so wrap the rail
/// itself and nothing larger.
class LooktaEdgeFade extends StatelessWidget {
  /// Fades the trailing edge of [child].
  const LooktaEdgeFade({required this.child, super.key});

  /// The horizontal scrollable to fade.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final direction = Directionality.of(context);
    return ShaderMask(
      blendMode: BlendMode.dstIn,
      shaderCallback: (bounds) {
        return const LinearGradient(
          begin: AlignmentDirectional.centerStart,
          end: AlignmentDirectional.centerEnd,
          colors: [
            Color(0xFFFFFFFF),
            Color(0xFFFFFFFF),
            Color(0xFFFFFFFF),
            Color(0x00FFFFFF),
          ],
          stops: [0, 0, 0.88, 1],
        ).createShader(bounds, textDirection: direction);
      },
      child: child,
    );
  }
}
```

The mask is alpha-only, so it behaves identically in light and dark and needs
no theme colors.

### Applying it

Wrap each of the six `ListView.separated` widgets. Two examples; the other four
follow the same shape.

```dart
// target — lib/features/catalog/presentation/pages/home_page.dart:173
    return LooktaEdgeFade(
      child: ListView.separated(
        key: const ValueKey('home-category-chips'),
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.zero,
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
      child: LooktaEdgeFade(
        child: ListView.separated(
          key: const ValueKey('today-edit-rail'),
          scrollDirection: Axis.horizontal,
          // ...unchanged
        ),
      ),
    );
```

The `LooktaEdgeFade` goes **inside** the sizing `SizedBox` and **outside** the
`ListView`, so the mask covers exactly the rail.

Add the import to each of the five feature files, in the relative group:

```dart
import '../../../../shared/widgets/lookta_edge_fade.dart';
```

The depth of `../` differs per file; match the other `shared/widgets` imports
already in that same file.

## Steps

1. Create `lib/shared/widgets/lookta_edge_fade.dart` with the file above.
2. Wrap the rail at `lib/features/catalog/presentation/pages/home_page.dart:173`.
3. Wrap the rail at `lib/features/catalog/presentation/pages/home_page.dart:329`.
4. Wrap the rail at
   `lib/features/catalog/presentation/widgets/home_grid.dart:487`.
5. Wrap the rail at
   `lib/features/catalog/presentation/widgets/product_content_blocks.dart:295`.
6. Wrap the rail at
   `lib/features/curator/presentation/image_studio_sheet.dart:244`.
7. Wrap the rail at
   `lib/features/admin/presentation/product_review_page.dart:165`.
8. Add the `lookta_edge_fade.dart` import to each of the five feature files.
9. Run `dart format` on all six changed files.

## Check it

- `dart analyze` exits clean.
- `grep -c "class LooktaEdgeFade" lib/shared/widgets/lookta_edge_fade.dart`
  → `1`
- `grep -c "LooktaEdgeFade" lib/features/catalog/presentation/pages/home_page.dart`
  → `3` (one import, two uses).
- Each of these returns `2` (one import, one use):
  - `grep -c "LooktaEdgeFade" lib/features/catalog/presentation/widgets/home_grid.dart`
  - `grep -c "LooktaEdgeFade" lib/features/catalog/presentation/widgets/product_content_blocks.dart`
  - `grep -c "LooktaEdgeFade" lib/features/curator/presentation/image_studio_sheet.dart`
  - `grep -c "LooktaEdgeFade" lib/features/admin/presentation/product_review_page.dart`
- `grep -c "AlignmentDirectional" lib/shared/widgets/lookta_edge_fade.dart` → `2`
- `flutter test` passes.
- Manual, both languages: open Home in English and confirm the right edge of
  the category rail fades; switch the app to Arabic and confirm the **left**
  edge fades instead.

## Don't touch

- `lib/features/admin/presentation/admin_jobs_page.dart:279`. That is a
  horizontal `SingleChildScrollView` around a `SelectableText` of formatted
  JSON in an operations readout. Fading the edge of text an operator is trying
  to read and copy makes it worse, not better; it is also not a list of items.
- Vertical scrollables. This plan is about horizontal rails only.
- The rails' `itemBuilder`s, heights, spacing and keys. Only the wrapper is
  added.
- No new dependencies.

## STOP if

- `grep -rn "ShaderMask" lib --include=*.dart` returns anything before you
  start.
- Any of the six excerpts in "Where" does not match the file.
- After wrapping, Home visibly drops frames while scrolling. The masks are
  `saveLayer`s; if three at once is too many on the target device, stop and
  report rather than removing them silently.
- A check fails twice.

## When you're done

Every horizontal rail now fades out at its trailing edge, so a row that happens
to fit the screen still reads as something you can swipe. Open Home and look at
the category chips and the Today's Edit rail; switch to Arabic to see the fade
move to the other side.
