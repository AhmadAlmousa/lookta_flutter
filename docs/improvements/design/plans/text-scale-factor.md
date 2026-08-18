# Fix: Nothing limits system text scaling, so a large setting can overflow layouts

> Follow the steps in order. Run every check. If anything in "STOP if"
> happens, stop and report instead of improvising.

- **Link**: https://flutterpro.design/details/md/text-scale-factor
- **Needs new dependency**: none

## Why

Users who raise their device's text size for accessibility can push a layout
past what it can hold, and the screen overflows. Nothing in this app caps the
scale, so whatever the device asks for is what the app renders.

**Read the next section before writing any code.** Unlike most fixes in this
set, the right answer here is not a fixed value; it is whatever the app is
measured to survive.

## This app has already adapted, so measure before you cap

The article's own rule is: adapt where you can, and cap "only if you have to".
This app has adapted, in 34 places. A blanket clamp would make all of it dead
code and would lower the accessibility ceiling the app already reaches.

Evidence, all current:

```dart
// lib/app/theme/lookta_breakpoints.dart:27 — current
  /// Large text deliberately removes columns so that cards can preserve their
  /// reading order and meaning without clipping.
  static int editorialColumns({
    required double availableWidth,
    required TextScaler textScaler,
  }) {
    final scale = textScaler.scale(1);
```

```dart
// lib/features/catalog/presentation/widgets/product_grid.dart:55 — current
        final scale = textScaler.scale(1).clamp(1.0, 2.4);
```

```dart
// lib/features/account/presentation/profile_page.dart:49 — current
    final segmentDirection = MediaQuery.textScalerOf(context).scale(1) >= 1.35
        ? Axis.vertical
        : Axis.horizontal;
```

```dart
// lib/features/catalog/presentation/pages/home_page.dart:95 — current
  double get _pillHeight => textScaler.scale(56).clamp(56.0, 88.0);
```

```dart
// lib/features/shell/presentation/shopper_shell.dart:75 — current
          final textScale = MediaQuery.textScalerOf(context).scale(1);
```

Other deliberate breakpoints live at `search_page.dart:118` (≥1.6),
`editorial_page.dart:197` (<1.6), `product_detail_page.dart:205` (<1.8),
`product_card.dart:236` (clamp to 2.0), `home_page.dart:327` (clamp to 2.0),
`profile_page.dart:206` (≥1.5), `product_editor_page.dart:1286` (≥1.35),
`browse_page.dart:76`, `home_grid.dart:478`, `lookta_expressive.dart:194` and
`:444`.

A clamp at 1.1 would mean none of those branches above 1.1 could ever run.

## Where

`MaterialApp.router` has no `builder:`, which is where an app-wide cap would go:

```dart
// lib/app/lookta_app.dart:142 — current
        return MaterialApp.router(
          debugShowCheckedModeBanner: false,
          title: 'Lookta',
          theme: LooktaTheme.build(
            colorScheme: schemes.light,
            languageCode: locale.languageCode,
          ),
          darkTheme: LooktaTheme.build(
            colorScheme: schemes.dark,
            languageCode: locale.languageCode,
          ),
          themeMode: themeMode,
```

## The fix

### Step one: measure (this is most of the work)

Run the app and step the system text size up, recording what breaks at each
level. On Android: Settings → Display → Font size, or
`adb shell settings put system font_scale 1.8`.

Walk this route at each of **1.0, 1.35, 1.6, 1.8, 2.0, 2.4**, in both English
and Arabic (Arabic is the app's first language and its glyphs are taller):

1. Home feed, including the category rail and Today's Edit rail
2. Search, with the filters sheet open
3. Browse
4. A product detail page, top to bottom, including the section tabs
5. Likes
6. Profile and Account settings
7. Curator: My Products, and the product editor
8. Admin: one console list page

Record, for each level, any `RenderFlex overflowed` in the console and any
clipped or unreadable text. Watch the debug console; overflow reports there
even when the yellow bars are hard to spot.

### Step two: act on what you measured

- **If nothing overflows through 2.4**: no cap is needed. Do not add a
  `builder:`. Write the measurements into the "When you're done" report and
  stop. This is a legitimate and likely outcome given the adaptation above.

- **If something overflows at some level `N`**: prefer fixing that one screen
  the way the rest of the app already does it — a branch on
  `MediaQuery.textScalerOf(context).scale(1)`, an `Expanded`/`Flexible`, or a
  `Wrap`. Imitate `profile_page.dart:49`, which switches a row to a column
  above 1.35.

- **Only if a screen cannot be made to hold** at the highest level you need,
  add the app-wide clamp, set to the highest scale the app actually survives —
  not 1.1:

```dart
// target — lib/app/lookta_app.dart, inside MaterialApp.router(...)
          // <N> is the highest scale the app was measured to hold; the
          // screens adapt on their own up to that point.
          builder: (context, child) {
            final media = MediaQuery.of(context);
            return MediaQuery(
              data: media.copyWith(
                textScaler: media.textScaler.clamp(maxScaleFactor: <N>),
              ),
              child: child!,
            );
          },
```

Place `builder:` before `routerConfig:`. Replace `<N>` with the measured
number and replace the comment with the real one naming the screen that forced
it.

Never clamp to 1.0. The app has working layouts well past that, and 1.0 would
remove the accessibility support it already ships.

## Steps

1. Run the measurement sweep described above and write down the results.
2. If nothing overflows, make no code change and report the measurements.
3. If a single screen overflows, fix that screen locally in the style of the
   existing scale branches, and re-measure it.
4. Add the app-wide clamp only as a last resort, at the measured value.
5. If you changed code, run `dart format` on the changed files.

## Check it

- `dart analyze` exits clean.
- `flutter test` passes.
- If you added the clamp: `grep -c "maxScaleFactor" lib/app/lookta_app.dart`
  → `1`, and the value is **not** `1.0`.
- If you added no clamp: `grep -c "maxScaleFactor" lib/app/lookta_app.dart`
  → `0`, and your report carries the measurements that justify it.
- Re-run the sweep after any change and confirm no `RenderFlex overflowed`
  appears in the console at the levels you support.

## Don't touch

- Any of the 34 existing `textScaler` sites listed in "This app has already
  adapted", unless your measurement showed that specific one overflowing.
  They are deliberate.
- `lib/app/theme/lookta_breakpoints.dart`'s `editorialColumns`. Its comment
  states the intent explicitly; dropping columns at large text is the design.
- The `LooktaMotion` / `LooktaShapes` theme extensions. Unrelated.
- No new dependencies.

## STOP if

- You cannot change the device or emulator text scale, so you cannot measure.
  Report that rather than guessing a cap.
- `grep -c "maxScaleFactor" lib/app/lookta_app.dart` returns non-zero before
  you start.
- You find yourself about to write `maxScaleFactor: 1.1` without having
  measured. That is the failure mode this plan exists to prevent.
- A check fails twice.

## When you're done

Report the measurement table first: each text scale you tested, and what broke.
Then say either "no cap needed, the app holds through x2.4" or which screen
forced a cap and where the cap now sits. Open Profile at a large system font
size to see the app's existing adaptation working.
