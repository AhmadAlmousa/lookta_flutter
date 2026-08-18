# Fix: Switching tabs and flipping toggles happens in silence

> Follow the steps in order. Run every check. If anything in "STOP if"
> happens, stop and report instead of improvising.

- **Link**: https://flutterpro.design/details/md/haptic-feedback
- **Needs new dependency**: none — see "On the package" below.

## Why

A tap that produces nothing in the hand makes an app feel flat. This app
already gets one moment right — saving a product buzzes — but the most-tapped
control in it, the bottom navigation bar, is silent, and so is every switch and
checkbox in the curator and admin consoles. Apple's guidance puts it well: the
best haptics are ones people are not conscious of but miss when they are gone.

## On the package

The article uses the `haptic_feedback` package for its richer types
(`success`, `warning`, `error`). This plan uses Flutter's built-in
`HapticFeedback` instead, because:

- the moments in scope here — a tab switch and a toggle — are exactly what the
  built-in `selectionClick()` and `lightImpact()` are for;
- the app already uses the built-in API at
  `lib/shared/widgets/lookta_content_widgets.dart:263`, so this stays
  consistent rather than introducing a second way to do the same thing.

Do **not** add `haptic_feedback` to `pubspec.yaml` as part of this plan.

## Where

Exactly one haptic call exists in the whole app:

```dart
// lib/shared/widgets/lookta_content_widgets.dart:260 — current
    void activate() {
      HapticFeedback.selectionClick();
      onPressed?.call();
    }
```

The bottom navigation item has none:

```dart
// lib/shared/widgets/lookta_expressive.dart:99 — current
    return Semantics(
      selected: selected,
      button: true,
      label: destination.label,
      child: InkWell(
        onTap: onPressed,
        overlayColor: WidgetStateProperty.resolveWith((states) {
```

Nor do the toggles. Thirteen of them:

```dart
// lib/features/account/presentation/profile_page.dart:415 — current
      trailing: Switch.adaptive(
        value: state.asData?.value ?? false,
        onChanged: state.isLoading
            ? null
            : (value) => unawaited(toggle(value: value)),
      ),
```

```
lib/features/curator/presentation/discover_page.dart:299       SwitchListTile
lib/features/curator/presentation/discover_page.dart:635       Checkbox
lib/features/admin/presentation/admin_translations_page.dart:284  Checkbox
lib/features/admin/presentation/admin_products_page.dart:329   Checkbox
lib/features/admin/presentation/media_health_page.dart:309     Checkbox
lib/features/admin/presentation/admin_jobs_page.dart:105       Switch
lib/features/admin/presentation/homepage_block_sheet.dart:345  SwitchListTile
lib/features/admin/presentation/template_fields_page.dart:772  SwitchListTile
lib/features/admin/presentation/template_fields_page.dart:779  SwitchListTile
lib/features/admin/presentation/template_fields_page.dart:786  SwitchListTile
lib/features/admin/presentation/homepage_style_controls.dart:353  SwitchListTile
```

## The fix

A tiny shared helper so the intent is named at each call site rather than
repeating a raw platform call, then two kinds of wiring.

### New file

Create `lib/shared/widgets/lookta_haptics.dart`:

```dart
import 'dart:async';

import 'package:flutter/services.dart';

/// Named haptics for the moments Lookta gives one.
///
/// Wraps Flutter's built-in [HapticFeedback] so call sites say what the
/// moment is rather than which vibration it maps to, and so the mapping can
/// change in one place.
abstract final class LooktaHaptics {
  /// Moving between choices: a navigation tab, a picker, a segment.
  static void selection() {
    unawaited(HapticFeedback.selectionClick());
  }

  /// Flipping a switch or a checkbox.
  static void toggle() {
    unawaited(HapticFeedback.lightImpact());
  }
}
```

### The navigation bar

One edit covers all four tabs, both the compact bar and any other user of
`_NavigationItem`:

```dart
// target — lib/shared/widgets/lookta_expressive.dart:103
      child: InkWell(
        onTap: () {
          LooktaHaptics.selection();
          onPressed();
        },
        overlayColor: WidgetStateProperty.resolveWith((states) {
```

with the import added to `lib/shared/widgets/lookta_expressive.dart`:

```dart
import 'lookta_haptics.dart';
```

### The toggles

Each of the thirteen gets the same one-line addition at the top of its
`onChanged`. The shape, using the profile switch:

```dart
// target — lib/features/account/presentation/profile_page.dart:415
      trailing: Switch.adaptive(
        value: state.asData?.value ?? false,
        onChanged: state.isLoading
            ? null
            : (value) {
                LooktaHaptics.toggle();
                unawaited(toggle(value: value));
              },
      ),
```

For a `SwitchListTile` or `Checkbox` whose `onChanged` is already a block, add
`LooktaHaptics.toggle();` as its first statement. For one written as an arrow
expression, convert it to a block as above. Do not change what the callback
does; only prepend the haptic.

Each of the eight files holding a toggle needs the import, with `../` depth
matching the other `shared/widgets` imports in that same file.

## Steps

1. Create `lib/shared/widgets/lookta_haptics.dart` with the file above.
2. Wire the navigation item in `lib/shared/widgets/lookta_expressive.dart:103`
   and add its import.
3. Wire each of the thirteen toggles listed in "Where", adding the import to
   each of the eight files.
4. Run `dart format` on every changed file.
5. On a physical Android device — an emulator does not vibrate — switch tabs
   and flip a switch in the admin console, and confirm both are felt.

## Check it

- `dart analyze` exits clean.
- `grep -c "class LooktaHaptics" lib/shared/widgets/lookta_haptics.dart` → `1`
- `grep -c "LooktaHaptics.selection" lib/shared/widgets/lookta_expressive.dart`
  → `1`
- `grep -c "LooktaHaptics.toggle" lib/features/admin/presentation/template_fields_page.dart`
  → `3`
- `grep -c "LooktaHaptics.toggle" lib/features/curator/presentation/discover_page.dart`
  → `2`
- Each of these returns `1`:
  - `grep -c "LooktaHaptics.toggle" lib/features/account/presentation/profile_page.dart`
  - `grep -c "LooktaHaptics.toggle" lib/features/admin/presentation/admin_translations_page.dart`
  - `grep -c "LooktaHaptics.toggle" lib/features/admin/presentation/admin_products_page.dart`
  - `grep -c "LooktaHaptics.toggle" lib/features/admin/presentation/media_health_page.dart`
  - `grep -c "LooktaHaptics.toggle" lib/features/admin/presentation/admin_jobs_page.dart`
  - `grep -c "LooktaHaptics.toggle" lib/features/admin/presentation/homepage_block_sheet.dart`
  - `grep -c "LooktaHaptics.toggle" lib/features/admin/presentation/homepage_style_controls.dart`
- `grep -c "haptic_feedback" pubspec.yaml` → `0`
- `flutter test` passes.

## Don't touch

- `lib/shared/widgets/lookta_content_widgets.dart:261`. The save button's
  `HapticFeedback.selectionClick()` already does the right thing. Leave it as
  a direct call rather than migrating it; rewriting working code is out of
  scope here.
- **The 40 `showSnackBar` call sites.** Success and error results deserve
  haptics too, but there is no shared snackbar helper in this app — every one
  of the 40 builds its own `SnackBar` inline, and half do not distinguish
  success from failure. Adding a haptic to each would mean 40 hand-classified
  edits and would still leave the duplication behind. That belongs in its own
  change: introduce a shared success/failure snackbar helper first, then give
  the helper its haptic. Note it for the developer; do not attempt it here.
- The `NavigationRail` in `lib/features/shell/presentation/shopper_shell.dart`.
  That is Material's own widget on the wide-window layout, not
  `_NavigationItem`, and reaching into it is out of scope.
- No new dependencies — in particular, do **not** add `haptic_feedback`.

## STOP if

- `lib/shared/widgets/lookta_expressive.dart:103` does not match the excerpt in
  "Where".
- A toggle's `onChanged` turns out to be `null` unconditionally (a
  permanently-disabled control); skip that one and say which.
- You find yourself editing a `showSnackBar` call. That is in "Don't touch".
- A check fails twice.

## When you're done

Switching tabs and flipping any switch or checkbox now gives a small tap in the
hand, matching what the save button already does. Try it on a physical device;
emulators do not vibrate. Mention to the developer that snackbar success and
error moments are still silent and need a shared snackbar helper first.
