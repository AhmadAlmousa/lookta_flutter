# Fix: Selecting a half-visible version chip leaves it half-visible

> Follow the steps in order. Run every check. If anything in "STOP if"
> happens, stop and report instead of improvising.

- **Link**: https://flutterpro.design/details/md/tab-visibility
- **Needs new dependency**: none

## Why

The curator's image studio shows one chip per generated version of a photo, in
a strip that scrolls sideways once there are more than a few. Tapping a chip
that is only half on screen selects it but leaves it half on screen, so the
label the curator just chose — the instruction that distinguishes this version
from the others — stays cut off. The strip also opens without scrolling to
whichever version is already showing.

## Where

There is exactly one custom scrollable tab strip in the app. Material's
`TabBar` handles this itself and the app's own `LooktaExpressiveTabs` is a
`Row` of `Expanded` children that are always fully visible, so neither
qualifies.

```dart
// lib/features/curator/presentation/image_studio_sheet.dart:229 — current
class _VersionStrip extends StatelessWidget {
  const _VersionStrip({
    required this.versions,
    required this.shown,
    required this.onSelect,
  });

  final List<ImageVersion> versions;
  final int shown;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SizedBox(
      height: 62,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: versions.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final version = versions[index];
          return Center(
            child: ChoiceChip(
              selected: index == shown,
              onSelected: (_) => onSelect(index),
```

Nothing in the strip scrolls to the selection. The app does already use the
right API elsewhere, which is the exemplar to imitate:

```dart
// lib/features/curator/presentation/product_editor_page.dart:1228 — current
      Scrollable.ensureVisible(
```

## The fix

Turn `_VersionStrip` into a `StatefulWidget`, give each chip a `GlobalKey`, and
scroll the selected one into view — once after the first layout, and again
whenever `shown` changes.

```dart
// target — lib/features/curator/presentation/image_studio_sheet.dart
class _VersionStrip extends StatefulWidget {
  const _VersionStrip({
    required this.versions,
    required this.shown,
    required this.onSelect,
  });

  final List<ImageVersion> versions;
  final int shown;
  final ValueChanged<int> onSelect;

  @override
  State<_VersionStrip> createState() => _VersionStripState();
}

class _VersionStripState extends State<_VersionStrip> {
  final _chipKeys = <int, GlobalKey>{};

  @override
  void initState() {
    super.initState();
    // The chips are not laid out yet, so wait a frame before scrolling to
    // whichever version is already showing when the strip appears.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _revealSelected();
    });
  }

  @override
  void didUpdateWidget(_VersionStrip oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.shown != widget.shown) {
      _revealSelected();
    }
  }

  void _revealSelected() {
    final key = _chipKeys[widget.shown];
    final chipContext = key?.currentContext;
    if (chipContext == null) {
      return;
    }
    Scrollable.ensureVisible(
      chipContext,
      alignment: 0.5,
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SizedBox(
      height: 62,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: widget.versions.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final version = widget.versions[index];
          return Center(
            key: _chipKeys.putIfAbsent(index, GlobalKey.new),
            child: ChoiceChip(
              selected: index == widget.shown,
              onSelected: (_) => widget.onSelect(index),
              // ...the rest of the ChoiceChip is unchanged
            ),
          );
        },
      ),
    );
  }
}
```

Three things to get right when you convert it:

- Every reference to `versions`, `shown`, `onSelect` and `l10n` inside `build`
  becomes `widget.versions`, `widget.shown`, `widget.onSelect`. `l10n` is a
  local and stays as it is.
- The `GlobalKey` goes on the `Center`, which is the item `ListView` lays out.
  Putting it on the `ChoiceChip` would still work, but the `Center` is the
  full-height item and gives `ensureVisible` the right box.
- `putIfAbsent` keeps one stable key per index across rebuilds. A fresh
  `GlobalKey()` per build would throw a duplicate-key error.

`alignment: 0.5` centres the chip in the strip, which is what the article
specifies and what reads best in a short strip.

## Steps

1. Open `lib/features/curator/presentation/image_studio_sheet.dart`.
2. Replace the `_VersionStrip` class with the stateful pair above, carrying
   over the existing `ChoiceChip` body — the `avatar` icon and `label`
   `Text` — unchanged apart from the `widget.` prefixes.
3. Keep the class's existing `///` doc comment above `_VersionStrip`; move it
   with the class.
4. Run `dart format lib/features/curator/presentation/image_studio_sheet.dart`.
5. Manually check: open the curator image studio on a photo with enough
   versions to overflow the strip, tap a chip near the edge, and confirm it
   animates to the centre.

## Check it

- `dart analyze` exits clean.
- `grep -c "Scrollable.ensureVisible" lib/features/curator/presentation/image_studio_sheet.dart`
  → `1`
- `grep -c "class _VersionStripState" lib/features/curator/presentation/image_studio_sheet.dart`
  → `1`
- `grep -c "_chipKeys" lib/features/curator/presentation/image_studio_sheet.dart`
  → `3` (declaration, `putIfAbsent`, and the lookup in `_revealSelected`).
- `grep -c "class _VersionStrip extends StatelessWidget" lib/features/curator/presentation/image_studio_sheet.dart`
  → `0`
- `flutter test` passes.

## Don't touch

- `LooktaExpressiveTabs` in `lib/shared/widgets/lookta_expressive.dart`. It is
  a `Row` of `Expanded` tabs — every tab is always fully visible, so there is
  nothing to scroll into view. Its three users
  (`product_detail_page.dart:608`, `product_editor_page.dart:938`,
  `lookta_expressive_preview.dart:99`) are all fine as they are.
- The `Wrap`-based filter chips at
  `lib/features/curator/presentation/my_products_page.dart:123`,
  `lib/features/admin/presentation/admin_products_page.dart:85`,
  `lib/features/operations/presentation/promotion_calendar_page.dart:83`,
  `lib/features/operations/presentation/role_workspace_page.dart:523` and
  `lib/features/admin/presentation/admin_translations_page.dart:202`. A `Wrap`
  does not scroll; it reflows.
- `lib/features/curator/presentation/product_editor_page.dart:1228`. Its
  `Scrollable.ensureVisible` scrolls to a failed field on submit — a different
  job, and the reason it is quoted here is only as a style exemplar.
- The `ChoiceChip` appearance, the strip height, and the parent widget that
  owns `shown`.
- No new dependencies.

## STOP if

- `_VersionStrip` does not match the excerpt in "Where".
- Converting it reveals that `shown` is not the selected index but something
  else — the plan's `didUpdateWidget` comparison depends on it.
- Running the app throws a duplicate `GlobalKey` error; that means the keys are
  being recreated per build rather than reused.
- A check fails twice.

## When you're done

Tapping a version chip in the curator image studio now slides it to the middle
of the strip so its label is fully readable, and the strip opens already
centred on the version being shown. Open the image studio on a photo with
several generated versions.
