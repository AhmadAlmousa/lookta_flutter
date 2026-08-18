# Fix: Long lists have no scrollbar, so there is no sense of position or length

> Follow the steps in order. Run every check. If anything in "STOP if"
> happens, stop and report instead of improvising.

- **Link**: https://flutterpro.design/details/md/scrollbars
- **Needs new dependency**: none

## Why

A scrollbar tells the user where they are in a list and how much is left. This
app has 35 files containing vertical scrollables — the shopper feed, search
results, every curator and admin console list — and not one of them shows a
scrollbar. Flutter adds them automatically on desktop, but this app ships to
Android only, where it is the app's job.

## Where

Nothing in the app wraps a scrollable in `Scrollbar`, and `MaterialApp.router`
sets no `scrollBehavior`. Verify both before you start:

```
grep -rn "Scrollbar" lib --include=*.dart          # expect: no output
grep -rn "scrollBehavior" lib --include=*.dart     # expect: no output
```

The single place to fix it is the app's `MaterialApp.router`:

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

and further down the same widget:

```dart
// lib/app/lookta_app.dart:167 — current
          onNavigationNotification: _handlesBack,
          routerConfig: router,
        );
```

## The fix

Take the article's app-wide route rather than wrapping scrollables one by one:
there are 35 files with scrollables, and a per-widget `Scrollbar` would have to
be repeated in each and kept in sync as screens are added.

The article's `MagicalScrollbar` guards against mobile-vs-desktop double
scrollbars with a `defaultTargetPlatform` check. That guard is unnecessary
here — this app builds for Android only — but the app-wide override is the
form the article recommends when you want scrollbars everywhere, so use that.

Add this class at the bottom of `lib/app/lookta_app.dart`, after the existing
top-level classes:

```dart
// target — new, at the end of lib/app/lookta_app.dart
/// Draws a scrollbar on every scrollable that accepts one.
///
/// Flutter supplies scrollbars automatically on desktop only, and this app
/// ships to Android, so the behaviour is installed once here rather than
/// wrapping 35 files' worth of lists individually.
class _AlwaysScrollbarBehavior extends MaterialScrollBehavior {
  const _AlwaysScrollbarBehavior();

  @override
  Widget buildScrollbar(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    return Scrollbar(controller: details.controller, child: child);
  }
}
```

Then set it on the router app:

```dart
// target — lib/app/lookta_app.dart, inside MaterialApp.router(...)
          onNavigationNotification: _handlesBack,
          scrollBehavior: const _AlwaysScrollbarBehavior(),
          routerConfig: router,
        );
```

Widgets that override the inherited behaviour locally stay scrollbar-free on
purpose — single-line `EditableText`, `PageView`, `ListWheelScrollView`,
`NestedScrollView` and `DropdownButton`. The product gallery's
`PageView.builder` at `lib/features/catalog/presentation/widgets/product_gallery.dart:125`
is one of those; it will correctly keep no scrollbar, and that is expected, not
a bug to chase.

## Steps

1. Open `lib/app/lookta_app.dart`.
2. Append the `_AlwaysScrollbarBehavior` class shown above at the end of the
   file, after the last existing class.
3. In the `MaterialApp.router(...)` call near line 142, add
   `scrollBehavior: const _AlwaysScrollbarBehavior(),` on the line directly
   above `routerConfig: router,`.
4. Keep every line at 80 columns or fewer, and keep the `///` doc comment on
   the class — this file's other classes are documented the same way.
5. Run `dart format lib/app/lookta_app.dart`.

## Check it

- `dart analyze` exits clean.
- `grep -c "_AlwaysScrollbarBehavior" lib/app/lookta_app.dart` → `3`
  (the class declaration, the constructor, and the use site).
- `grep -c "scrollBehavior:" lib/app/lookta_app.dart` → `1`
- `grep -c "buildScrollbar" lib/app/lookta_app.dart` → `1`
- `flutter test` passes.

## Don't touch

- The `_StartupSplash` `MaterialApp` in the same file. It shows a single
  centred spinner and has nothing to scroll.
- Individual `ListView` / `CustomScrollView` / `SingleChildScrollView` call
  sites. Adding a `Scrollbar` there as well would nest two scrollbars on the
  same viewport and both would misbehave.
- `product_gallery.dart`'s `PageView.builder` — see above.
- No new dependencies.

## STOP if

- `grep -rn "scrollBehavior" lib --include=*.dart` returns anything before you
  start; a behaviour already exists and this plan would fight it.
- `grep -rn "Scrollbar" lib --include=*.dart` returns anything before you
  start; wrapping already exists somewhere and would double up.
- The `MaterialApp.router(` block in `lib/app/lookta_app.dart` does not match
  the excerpt in "Where".
- A check fails twice.

## When you're done

Every long list in the app now shows a scrollbar while it is being dragged, so
users can see how far through a list they are. Open Search, run a query with
many results, and drag the results — the bar appears on the trailing edge. The
same is true on every admin and curator console list.
