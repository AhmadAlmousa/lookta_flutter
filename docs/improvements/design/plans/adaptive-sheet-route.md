# Fix: Full-height sheets just slide up, with no modern sheet feel

> Follow the steps in order. Run every check. If anything in "STOP if"
> happens, stop and report instead of improvising.

- **Link**: https://flutterpro.design/details/md/adaptive-sheet-route
- **Needs new dependency**: `stupid_simple_sheet` — the article's fix is built on it.

## Why

Four surfaces in this app open as full-height modals from the bottom: the
search filters, the homepage block palette and block editor, and the emoji
picker. All four use `showModalBottomSheet(isScrollControlled: true)`, which
slides a panel up on a fixed curve and closes it the same way. There is no
pull-down-from-the-top to dismiss and no sense of a sheet stacked over the
page — the motion the article's route provides.

## Read this before you start

This is the one plan in the set that adds a dependency, and its article is
written around iOS, where the payoff is largest. **This app targets Android
only** — there is no `ios/` directory. On Android the article's own fix falls
back to `StupidSimpleSheetRoute`, the package's plain sheet.

So the honest question to settle first is whether the plain Android sheet is
better than what the four call sites do today. Evaluate it before converting
anything:

1. Add the package, convert **only** the emoji picker
   (`lib/shared/widgets/lookta_emoji_picker.dart:129`) — the smallest and
   least load-bearing of the four.
2. Compare it side by side with one of the unconverted sheets.
3. If it is clearly better, convert the rest. If it is not, revert the package
   and report that finding; leaving the sheets alone is a legitimate outcome
   for an Android-only app, and better than adding a dependency for nothing.

Do not convert all four before doing this.

## Where

```dart
// lib/features/catalog/presentation/pages/search_page.dart:286 — current
    final filters = await showModalBottomSheet<CatalogFilters>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      constraints: const BoxConstraints(maxWidth: 720),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          left: 20,
          top: 16,
          right: 20,
          bottom: MediaQuery.viewInsetsOf(context).bottom + 24,
        ),
        child: SingleChildScrollView(
          child: _FilterControls(
```

```dart
// lib/features/admin/presentation/homepage_block_sheet.dart:53 — current
  return showModalBottomSheet<BlockChoice>(
    context: context,
    isScrollControlled: true,
```

```dart
// lib/features/admin/presentation/homepage_block_sheet.dart:147 — current
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
```

```dart
// lib/shared/widgets/lookta_emoji_picker.dart:127 — current
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
```

## The fix

Add the dependency:

```
flutter pub add stupid_simple_sheet
```

Create `lib/shared/widgets/lookta_adaptive_sheet.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:stupid_simple_sheet/stupid_simple_sheet.dart';

/// Opens a full-height modal as a sheet stacked over the page.
extension LooktaAdaptiveSheet on Widget {
  /// Wraps this widget in a sheet route suited to the running platform.
  ///
  /// Named adaptive because the package's glass sheet is an iOS look; this
  /// app ships to Android, which takes the plain sheet.
  Route<T> asAdaptiveSheetRoute<T>() {
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      return StupidSimpleGlassSheetRoute<T>(
        child: this,
        blurBehindBarrier: false,
      );
    }
    return StupidSimpleSheetRoute<T>(child: this);
  }
}
```

`defaultTargetPlatform` comes from `package:flutter/foundation.dart`, which
`material.dart` re-exports; add an explicit
`import 'package:flutter/foundation.dart';` if the analyzer disagrees.

Each call site becomes a `Navigator.push` of the wrapped widget. The emoji
picker first, per the evaluation above:

```dart
// target — lib/shared/widgets/lookta_emoji_picker.dart:127
  return Navigator.of(context).push<String>(
    _EmojiPickerSheet(selected: selected).asAdaptiveSheetRoute<String>(),
  );
```

Use whatever widget the existing `builder:` returns; do not restructure the
content. The article also notes that a bottom-opening modal should carry a
close (X) at its top start, not a back arrow — check each converted sheet keeps
or gains one, since `showDragHandle: true` no longer applies.

Because the route is pushed rather than shown by `showModalBottomSheet`, the
`showDragHandle`, `useSafeArea`, `constraints` and `isScrollControlled`
arguments all go away. Keep every `MediaQuery.viewInsetsOf(context).bottom`
padding — the keyboard still has to be cleared.

## Steps

1. `flutter pub add stupid_simple_sheet`, then `flutter pub get`.
2. Create `lib/shared/widgets/lookta_adaptive_sheet.dart`.
3. Convert `lib/shared/widgets/lookta_emoji_picker.dart:127` only.
4. Run the app, open the emoji picker (admin homepage block editor), and
   compare it with the search filters sheet, which is still on the old route.
5. **Decision point.** If the new sheet is not clearly better on Android:
   revert steps 1–3, and report that with what you saw. Stop here.
6. If it is better, convert the remaining three:
   `search_page.dart:286`, `homepage_block_sheet.dart:53`, and
   `homepage_block_sheet.dart:147`.
7. Confirm each converted sheet has a close control at its top start.
8. Run `dart format` on every changed file.

## Check it

If you stopped at the decision point:

- `grep -c "stupid_simple_sheet" pubspec.yaml` → `0`
- `git status` shows no changes.

If you converted all four:

- `dart analyze` exits clean.
- `grep -c "stupid_simple_sheet" pubspec.yaml` → `1`
- `grep -c "asAdaptiveSheetRoute" lib/shared/widgets/lookta_adaptive_sheet.dart`
  → `1`
- `grep -c "isScrollControlled" lib/features/catalog/presentation/pages/search_page.dart`
  → `0`
- `grep -c "isScrollControlled" lib/features/admin/presentation/homepage_block_sheet.dart`
  → `0`
- `grep -c "isScrollControlled" lib/shared/widgets/lookta_emoji_picker.dart` → `0`
- `flutter test` passes — `test/journeys_test.dart` opens the search filters
  sheet and the admin homepage editor.

## Don't touch

- `lib/features/catalog/presentation/pages/search_page.dart:317` (sort),
  `lib/features/admin/presentation/homepage_block_sheet.dart:662`
  (revision history) and
  `lib/features/engagement/presentation/watchlists_page.dart:343`
  (category chooser). All three are small sheets that size to their content;
  the smooth-bottom-sheets rule covers those, not this one.
- `AlertDialog`s. A centred dialog is not a bottom-opening modal.
- The content of any sheet: its padding, its `viewInsets` handling, its
  scrollable. Only the route changes.
- Any other dependency.

## STOP if

- `flutter pub add stupid_simple_sheet` fails, or the package does not resolve
  against this project's Dart SDK constraint (`^3.12.2` in `pubspec.yaml`).
- The package's API does not match the article — `StupidSimpleSheetRoute` or
  `StupidSimpleGlassSheetRoute` missing, or a different constructor. Report
  what it does expose; do not improvise a different route.
- A converted sheet loses its keyboard-avoidance and a field ends up under the
  keyboard.
- A check fails twice.

## When you're done

Report the decision first: whether the package's Android sheet was better than
`showModalBottomSheet` for these four surfaces, and what you saw. If you
converted them, the search filters, the two homepage block sheets and the emoji
picker now open as a sheet stacked over the page and close with a pull down;
open Search and tap Filters to see it.
