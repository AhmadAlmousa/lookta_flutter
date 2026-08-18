# Fix: Text selection and the cursor use Flutter's default colors, not Lookta's

> Follow the steps in order. Run every check. If anything in "STOP if"
> happens, stop and report instead of improvising.

- **Link**: https://flutterpro.design/details/md/selection-color
- **Needs new dependency**: none

## Why

When a user selects text in a field, or drags the selection handles, or just
sees the caret blink, those colors come from `MaterialApp`'s defaults rather
than from Lookta's palette. The app has text fields, `SelectableText` and
`SelectableRegion` across search, auth, the curator studio and the admin
consoles, so this default shows up everywhere someone types or copies.

## Where

The app builds one `ThemeData` for both brightnesses in
`lib/app/theme/lookta_theme.dart`. It sets the other interaction colors but
never `textSelectionTheme`:

```dart
// lib/app/theme/lookta_theme.dart:124 — current
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colorScheme.surface,
      fontFamily: fontFamily,
      fontFamilyFallback: const ['Roboto', 'Noto Sans Arabic', 'sans-serif'],
      textTheme: textTheme,
      focusColor: colorScheme.primary.withValues(alpha: 0.10),
      hoverColor: colorScheme.onSurface.withValues(alpha: 0.08),
      splashColor: colorScheme.onSurface.withValues(alpha: 0.10),
      visualDensity: VisualDensity.standard,
      materialTapTargetSize: MaterialTapTargetSize.padded,
```

`colorScheme` is a parameter of the enclosing builder, so it is already in
scope at this point and resolves per brightness. There is exactly one such
`ThemeData` in the app; confirm with the grep in "Check it".

## The fix

Add `textSelectionTheme` alongside the interaction colors already there.
Selection sits *behind* the text, so it is the brand color at reduced alpha;
the cursor and the drag handles are small enough to take the full color.

```dart
// target — lib/app/theme/lookta_theme.dart, inside the same ThemeData(...)
      focusColor: colorScheme.primary.withValues(alpha: 0.10),
      hoverColor: colorScheme.onSurface.withValues(alpha: 0.08),
      splashColor: colorScheme.onSurface.withValues(alpha: 0.10),
      textSelectionTheme: TextSelectionThemeData(
        selectionColor: colorScheme.primary.withValues(alpha: 0.30),
        selectionHandleColor: colorScheme.primary,
        cursorColor: colorScheme.primary,
      ),
      visualDensity: VisualDensity.standard,
```

Use `withValues(alpha:)`, not the deprecated `withOpacity`. Every other alpha
in this file already uses `withValues`; match it.

Because `colorScheme` differs between the light and dark builds, this one
addition covers both brightnesses. Do not hardcode a `Color(0x...)` literal:
the scheme is generated per user (`ColorScheme.fromSeed`, and the wallpaper
palette when the device supplies one), so a literal would be wrong for most
installs.

## Steps

1. Open `lib/app/theme/lookta_theme.dart` and find the `return ThemeData(`
   near line 124.
2. Insert the three-property `textSelectionTheme: TextSelectionThemeData(...)`
   block shown above, immediately after the `splashColor:` line and before
   `visualDensity:`.
3. Keep every line at 80 columns or fewer.
4. Run `dart format lib/app/theme/lookta_theme.dart`.

## Check it

- `dart analyze` exits clean.
- `grep -c "textSelectionTheme" lib/app/theme/lookta_theme.dart` → `1`
- `grep -c "selectionHandleColor" lib/app/theme/lookta_theme.dart` → `1`
- `grep -c "withOpacity" lib/app/theme/lookta_theme.dart` → `0`

## Don't touch

- `focusColor`, `hoverColor`, `splashColor` and the component `overlayColor`
  entries in this file. This is a Material 3 Expressive app; its ripples and
  overlays are intentional.
- The component themes further down the same file
  (`appBarTheme`, `tabBarTheme`, the button themes). None of them controls
  text selection.
- Any individual `TextField`. This is a theme-level fix; per-field
  `cursorColor` overrides are not part of it and none exist today.
- No new dependencies.

## STOP if

- `lib/app/theme/lookta_theme.dart` does not contain the `return ThemeData(`
  block quoted in "Where", or `colorScheme` is not in scope there.
- `grep -c "textSelectionTheme" lib/app/theme/lookta_theme.dart` returns
  something other than `0` before you start — someone already did this.
- A check fails twice.

## When you're done

Selecting or typing text anywhere in the app now draws the caret, the drag
handles and the selection highlight in the app's own primary color instead of
Flutter's default. Open the search screen and long-press inside the search
field to see it; switch the device between light and dark to confirm both
schemes read cleanly.
