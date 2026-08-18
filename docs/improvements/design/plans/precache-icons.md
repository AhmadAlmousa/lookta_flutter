# Fix: The fallback hero image pops in a few frames after the screen appears

> Follow the steps in order. Run every check. If anything in "STOP if"
> happens, stop and report instead of improvising.

- **Link**: https://flutterpro.design/details/md/precache-icons
- **Needs new dependency**: none

## Why

Flutter loads and decodes an asset the first time a widget asks for it, so the
image paints one or two frames after everything around it. This app ships a
single asset image, `assets/images/lookta_folio_hero.png`, and it is the
fallback picture on every product card without a photo — which means it is on
screen within the first moments of the shopper feed, arriving late, on a
surface the user is looking straight at.

## Where

There is exactly one asset image in the project:

```
assets/images/lookta_folio_hero.png
```

(`assets/fonts/currency/*.ttf` are fonts, not images, and are out of scope.
The app uses no SVGs, so the article's `flutter_svg` branch does not apply and
`flutter_svg` must **not** be added.)

It is drawn from four places, all through `LooktaImage.asset`:

```dart
// lib/features/catalog/presentation/widgets/product_card.dart:293 — current
            ? LooktaImage.asset(
                'assets/images/lookta_folio_hero.png',
                semanticLabel: product.title(languageCode),
                fit: BoxFit.cover,
                alignment: alignment,
                borderRadius: BorderRadius.circular(context.shapes.medium - 1),
              )
```

```
lib/features/catalog/presentation/widgets/product_gallery.dart:335
lib/features/catalog/presentation/pages/editorial_page.dart:236
lib/features/catalog/presentation/pages/home_page.dart:369
```

Nothing precaches. Verify before starting:

```
grep -rn "precacheImage" lib --include=*.dart    # expect: no output
```

The app already has the right host: a splash shown while startup restore
settles, at `lib/app/lookta_app.dart:226`.

```dart
// lib/app/lookta_app.dart:226 — current
class _StartupSplash extends StatelessWidget {
  const _StartupSplash();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: LooktaTheme.light,
      darkTheme: LooktaTheme.dark,
      home: const Scaffold(body: Center(child: CircularProgressIndicator())),
    );
  }
}
```

It is reached from:

```dart
// lib/app/lookta_app.dart:114 — current
    final startup = ref.watch(appStartupProvider);
    if (!_shareReady || startup.isLoading) {
      return const _StartupSplash();
    }
```

## The fix

`precacheImage` needs a `BuildContext` beneath the `MaterialApp`, so the call
belongs inside the splash's subtree, not in `main()`. Turn the splash body into
a small stateful widget that precaches once in `didChangeDependencies` and
otherwise renders exactly what it renders today.

There is one asset and the user sees it immediately, so it is awaited-in-spirit
rather than backgrounded: kick it off as early as the splash exists, and let
the splash's own lifetime cover the decode. Do not block the splash on it — if
the decode fails the app must still start.

```dart
// target — lib/app/lookta_app.dart, replacing _StartupSplash
/// Assets the first screen paints, decoded during the splash so they do not
/// arrive a frame or two after the widgets around them.
const _preloadedAssets = <String>['assets/images/lookta_folio_hero.png'];

class _StartupSplash extends StatelessWidget {
  const _StartupSplash();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: LooktaTheme.light,
      darkTheme: LooktaTheme.dark,
      home: const Scaffold(body: _SplashBody()),
    );
  }
}

/// Splash contents, which also warm the image cache while they are shown.
class _SplashBody extends StatefulWidget {
  const _SplashBody();

  @override
  State<_SplashBody> createState() => _SplashBodyState();
}

class _SplashBodyState extends State<_SplashBody> {
  bool _requested = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_requested) {
      return;
    }
    _requested = true;
    for (final asset in _preloadedAssets) {
      // Deliberately not awaited: a decode failure must not keep the app on
      // the splash, and the image widgets fall back to their error state.
      unawaited(precacheImage(AssetImage(asset), context));
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Center(child: CircularProgressIndicator());
  }
}
```

`unawaited` comes from `dart:async`, which `lib/app/lookta_app.dart` already
imports — it is used for `_shareCoordinator.dispose()` in the same file. Do not
add a second import.

Write enum values out in full; this codebase uses no dot shorthands.

## Steps

1. Open `lib/app/lookta_app.dart`.
2. Replace the `_StartupSplash` class with the `_preloadedAssets` constant,
   the updated `_StartupSplash`, and the new `_SplashBody` pair above.
3. Confirm `dart:async` is already imported at the top of the file; if it is
   not, add it in the `dart:` group.
4. Run `dart format lib/app/lookta_app.dart`.

## Check it

- `dart analyze` exits clean.
- `grep -c "precacheImage" lib/app/lookta_app.dart` → `1`
- `grep -c "_preloadedAssets" lib/app/lookta_app.dart` → `2`
- `grep -c "lookta_folio_hero.png" lib/app/lookta_app.dart` → `1`
- `grep -c "CircularProgressIndicator" lib/app/lookta_app.dart` → `1`
  (it moved into `_SplashBody`; it must not exist twice).
- `grep -c "flutter_svg" pubspec.yaml` → `0`
- `flutter test` passes.

## Don't touch

- The four `LooktaImage.asset` call sites. They stay exactly as they are;
  precaching changes when the bytes are decoded, not how they are drawn.
- `lib/shared/widgets/lookta_image.dart`. Its `errorBuilder` and placeholder
  behaviour are already correct and a separate concern.
- The network images. `CachedNetworkImage` has its own cache and its own
  placeholder; precaching does not apply.
- The currency fonts in `assets/fonts/`. Fonts are not images and
  `precacheImage` cannot take them.
- No new dependencies — in particular, do **not** add `flutter_svg`.

## STOP if

- `grep -rn "precacheImage" lib --include=*.dart` returns anything before you
  start.
- `_StartupSplash` in `lib/app/lookta_app.dart` does not match the excerpt in
  "Where".
- `find assets -name '*.svg'` returns anything — the plan assumed none exist
  and its "one asset" list would be incomplete.
- A check fails twice.

## When you're done

The fallback hero image is decoded while the startup spinner is on screen, so
product cards without a photo show their picture on the first frame instead of
a beat later. Cold-start the app and watch the Home feed's cards as they
appear.
