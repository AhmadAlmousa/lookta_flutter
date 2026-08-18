# Fix: Tapping the tab you are already on does not take you back to the top

> Follow the steps in order. Run every check. If anything in "STOP if"
> happens, stop and report instead of improvising.

- **Link**: https://flutterpro.design/details/md/bottom-nav-reselect
- **Needs new dependency**: none

## Why

Scrolled deep into the Home feed, a user taps Home again to get back to the
top — the gesture both Apple's and Material's guidance specify, and one people
reach for without thinking. In this app nothing scrolls; the tap resets the
branch's route and leaves the page exactly where it was.

## Where

The shell has four branches:

```dart
// lib/app/router/app_router.dart:78 — current
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/',
                name: 'home',
                builder: (context, state) => const HomePage(),
              ),
            ],
          ),
```

followed by `/browse` (`BrowsePage`), `/likes` (`LikesPage`) and `/profile`
(`ProfilePage`), in that order — indices 0 to 3.

The tap handler already detects a reselect, but only re-navigates:

```dart
// lib/features/shell/presentation/shopper_shell.dart:134 — current
  void _select(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }
```

None of the four branch pages attaches a `ScrollController`:

```dart
// lib/features/catalog/presentation/pages/home_page.dart:47 — current
          child: CustomScrollView(
            key: const PageStorageKey<String>('home-scroll'),
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
```

```dart
// lib/features/catalog/presentation/pages/browse_page.dart:55 — current
      child: SingleChildScrollView(
        key: const PageStorageKey<String>('browse-scroll'),
        physics: const AlwaysScrollableScrollPhysics(),
        child: LooktaPage(
```

```dart
// lib/features/catalog/presentation/pages/likes_page.dart:28 — current
      child: SingleChildScrollView(
        key: const PageStorageKey<String>('likes-scroll'),
        physics: const AlwaysScrollableScrollPhysics(),
        child: LooktaPage(
```

```dart
// lib/features/account/presentation/profile_page.dart:52 — current
    return SingleChildScrollView(
      key: const PageStorageKey<String>('profile-scroll'),
      child: LooktaPage(
        maxWidth: 940,
```

## The fix

Give each branch a long-lived `ScrollController`, and make a reselect scroll to
top when there is anywhere to scroll to. Keep the existing branch reset for the
case where the page is *already* at the top — that is the app's current
behaviour and it is a reasonable second action, matching the article's
"tap again when at the top and many apps do a second thing".

### New file

Create `lib/features/shell/presentation/shopper_scroll.dart`:

```dart
import 'package:flutter/widgets.dart';

/// Scroll controllers for the four shopper branches, keyed by branch index.
///
/// They live as long as the app because the shell is always on screen; the
/// branches are kept alive by `StatefulShellRoute`, so no page ever attaches
/// a controller that another page is still using.
///
/// Order matches the branch order in the router: home, browse, likes,
/// profile.
abstract final class ShopperScroll {
  /// Controller for the Home feed.
  static final ScrollController home = ScrollController();

  /// Controller for Browse.
  static final ScrollController browse = ScrollController();

  /// Controller for Likes.
  static final ScrollController likes = ScrollController();

  /// Controller for Profile.
  static final ScrollController profile = ScrollController();

  /// The controller for [branchIndex], matching the router's branch order.
  static ScrollController of(int branchIndex) => switch (branchIndex) {
    0 => home,
    1 => browse,
    2 => likes,
    _ => profile,
  };

  /// Whether [branchIndex] has somewhere to scroll back to.
  ///
  /// A controller with no clients belongs to a branch that was never built,
  /// which counts as already at the top.
  static bool isAtTop(int branchIndex) {
    final controller = of(branchIndex);
    return !controller.hasClients || controller.offset <= 0;
  }

  /// Animates [branchIndex] back to its first item.
  static void toTop(int branchIndex) {
    of(branchIndex).animateTo(
      0,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
    );
  }
}
```

### The tap handler

```dart
// target — lib/features/shell/presentation/shopper_shell.dart:134
  void _select(int index) {
    final reselected = index == navigationShell.currentIndex;
    // Tapping the current tab goes back to the top first, which is what
    // people expect from a bottom bar. Only once the page is already at the
    // top does a second tap reset the branch to its root route.
    if (reselected && !ShopperScroll.isAtTop(index)) {
      ShopperScroll.toTop(index);
      return;
    }
    navigationShell.goBranch(index, initialLocation: reselected);
  }
```

with the import added to `lib/features/shell/presentation/shopper_shell.dart`:

```dart
import 'shopper_scroll.dart';
```

### Attaching the controllers

One line in each of the four pages. The `PageStorageKey`s stay — they restore
the offset across rebuilds and do not conflict with a controller.

```dart
// target — lib/features/catalog/presentation/pages/home_page.dart:47
          child: CustomScrollView(
            key: const PageStorageKey<String>('home-scroll'),
            controller: ShopperScroll.home,
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
```

```dart
// target — lib/features/catalog/presentation/pages/browse_page.dart:55
      child: SingleChildScrollView(
        key: const PageStorageKey<String>('browse-scroll'),
        controller: ShopperScroll.browse,
        physics: const AlwaysScrollableScrollPhysics(),
```

```dart
// target — lib/features/catalog/presentation/pages/likes_page.dart:28
      child: SingleChildScrollView(
        key: const PageStorageKey<String>('likes-scroll'),
        controller: ShopperScroll.likes,
        physics: const AlwaysScrollableScrollPhysics(),
```

```dart
// target — lib/features/account/presentation/profile_page.dart:52
    return SingleChildScrollView(
      key: const PageStorageKey<String>('profile-scroll'),
      controller: ShopperScroll.profile,
      child: LooktaPage(
```

Each of the four pages needs the import, with the `../` depth matching the
other cross-feature imports already in that file, for example from
`lib/features/catalog/presentation/pages/home_page.dart`:

```dart
import '../../../shell/presentation/shopper_scroll.dart';
```

The controllers are deliberately never disposed: the shell outlives every
branch, and disposing one while its page is mounted would throw. The doc
comment on the class says so.

## Steps

1. Create `lib/features/shell/presentation/shopper_scroll.dart`.
2. Replace `_select` in `lib/features/shell/presentation/shopper_shell.dart`
   with the target above and add the import.
3. Add `controller: ShopperScroll.home,` to the `CustomScrollView` in
   `lib/features/catalog/presentation/pages/home_page.dart:47`, plus the
   import.
4. Same for `browse_page.dart:55` (`ShopperScroll.browse`),
   `likes_page.dart:28` (`ShopperScroll.likes`) and
   `profile_page.dart:52` (`ShopperScroll.profile`).
5. Run `dart format` on the six changed files.
6. Manually verify all four tabs: scroll down, tap the same tab, confirm it
   animates to the top; tap once more and confirm the branch resets.

## Check it

- `dart analyze` exits clean.
- `grep -c "abstract final class ShopperScroll" lib/features/shell/presentation/shopper_scroll.dart`
  → `1`
- `grep -c "ShopperScroll" lib/features/shell/presentation/shopper_shell.dart`
  → `3` (import plus two uses in `_select`).
- Each of these returns `2` (import plus the `controller:` line):
  - `grep -c "ShopperScroll" lib/features/catalog/presentation/pages/home_page.dart`
  - `grep -c "ShopperScroll" lib/features/catalog/presentation/pages/browse_page.dart`
  - `grep -c "ShopperScroll" lib/features/catalog/presentation/pages/likes_page.dart`
  - `grep -c "ShopperScroll" lib/features/account/presentation/profile_page.dart`
- `flutter test` passes — in particular the navigation journeys in
  `test/journeys_test.dart`, which exercise tab switching.

## Don't touch

- `_handleBack` in `shopper_shell.dart`. It answers the system back gesture and
  its `goBranch(0)` is a different behaviour from a tab tap.
- The `PageStorageKey`s on the four scrollables. They restore offsets on
  rebuild; a controller does not replace them.
- `lib/features/catalog/presentation/pages/search_page.dart`. Search is a
  top-level route, **not** one of the four shell branches, and it already owns
  a private `_scrollController` for pagination. Leave it alone.
- `lib/features/catalog/presentation/pages/product_detail_page.dart`'s
  `_scrollController` — also not a branch.
- The navigation rail path in `shopper_shell.dart` (the wide-window branch). It
  calls the same `_select`, so it inherits the fix for free.
- No new dependencies.

## STOP if

- `_select` in `shopper_shell.dart` does not match the excerpt in "Where".
- The router's branch order is not home, browse, likes, profile — the index
  mapping in `ShopperScroll.of` would be wrong.
- Running the app throws `ScrollController attached to multiple scroll views`.
  That would mean a branch page is built more than once at a time and the
  shared-controller approach needs rethinking; report it rather than adding
  keys or try/catch.
- A check fails twice.

## When you're done

Tapping the tab you are already on now animates that page back to the top, on
all four shopper tabs, and a second tap still resets the tab to its starting
screen. Scroll a long way down Home and tap Home.
