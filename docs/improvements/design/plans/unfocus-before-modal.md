# Fix: Closing a sheet brings the keyboard back for a field the user had finished with

> Follow the steps in order. Run every check. If anything in "STOP if"
> happens, stop and report instead of improvising.

- **Link**: https://flutterpro.design/details/md/unfocus-before-modal
- **Needs new dependency**: none

## Why

On Search, someone types a query, then taps Filters. The sheet opens over the
keyboard so it looks like the keyboard went away — but the search field is
still focused. When the sheet closes, the keyboard comes straight back and eats
the bottom half of the screen, over results the user is now trying to read.
The same happens in the curator product editor and on account settings.

## Where

The app calls neither `FocusManager` nor `FocusScope` anywhere. Verify before
starting:

```
grep -rn "FocusManager\|FocusScope" lib --include=*.dart    # expect: no output
```

Five modal openers can be reached while a field on the same surface holds
focus.

```dart
// lib/features/catalog/presentation/pages/search_page.dart:282 — current
  Future<void> _openFilters(CatalogSearchState state) async {
    final categories =
        ref.read(homeDiscoveryProvider).asData?.value.categories ??
        const <DiscoveryCategory>[];
    final filters = await showModalBottomSheet<CatalogFilters>(
```

```dart
// lib/features/catalog/presentation/pages/search_page.dart:316 — current
  Future<void> _openSort(CatalogSearchState state) async {
    final chosen = await showModalBottomSheet<CatalogSort>(
```

```dart
// lib/features/catalog/presentation/pages/search_page.dart:358 — current
  Future<void> _saveSearch(CatalogSearchState state) async {
    final parameters = Map<String, String>.from(state.queryParameters)
      ..remove('q');
    await saveCurrentSearch(
```

All three are toolbar actions on a page whose search field
(`_searchFocus`, declared at `search_page.dart:70`) is very likely focused when
they are tapped. `saveCurrentSearch` opens a dialog of its own in
`lib/features/engagement/presentation/save_search_dialog.dart`.

```dart
// lib/features/curator/presentation/product_editor_page.dart:813 — current
  Future<void> _confirmThenSubmit() async {
    final warnings = _warnings;
    if (warnings.isNotEmpty) {
      final proceed = await showDialog<bool>(
```

The product editor is a long form; submit is reached straight from a field.

```dart
// lib/features/account/presentation/account_settings_page.dart:211 — current
  Future<void> _close() async {
    final repository = ref.read(accountRepositoryProvider);
    if (repository == null) return;
    final confirmed = await showDialog<bool>(
```

Account settings holds three fields above this action.

## The fix

Call `FocusManager.instance.primaryFocus?.unfocus();` as the first statement of
each handler, before anything that can open the modal.

`FocusManager` — not `FocusScope`. `FocusScope.of(context)` finds the nearest
scope in the tree, which is not necessarily the field that actually has focus;
`FocusManager.instance.primaryFocus` is the one that does.

```dart
// target — lib/features/catalog/presentation/pages/search_page.dart:282
  Future<void> _openFilters(CatalogSearchState state) async {
    // The search field may still hold focus, and the keyboard would spring
    // back when the sheet closes over results the user is now reading.
    FocusManager.instance.primaryFocus?.unfocus();
    final categories =
        ref.read(homeDiscoveryProvider).asData?.value.categories ??
        const <DiscoveryCategory>[];
    final filters = await showModalBottomSheet<CatalogFilters>(
```

```dart
// target — lib/features/catalog/presentation/pages/search_page.dart:316
  Future<void> _openSort(CatalogSearchState state) async {
    FocusManager.instance.primaryFocus?.unfocus();
    final chosen = await showModalBottomSheet<CatalogSort>(
```

```dart
// target — lib/features/catalog/presentation/pages/search_page.dart:358
  Future<void> _saveSearch(CatalogSearchState state) async {
    FocusManager.instance.primaryFocus?.unfocus();
    final parameters = Map<String, String>.from(state.queryParameters)
      ..remove('q');
```

```dart
// target — lib/features/curator/presentation/product_editor_page.dart:813
  Future<void> _confirmThenSubmit() async {
    FocusManager.instance.primaryFocus?.unfocus();
    final warnings = _warnings;
```

```dart
// target — lib/features/account/presentation/account_settings_page.dart:211
  Future<void> _close() async {
    FocusManager.instance.primaryFocus?.unfocus();
    final repository = ref.read(accountRepositoryProvider);
```

Write the explanatory comment once, on `_openFilters`. The other four need no
comment; the call reads for itself.

`FocusManager` comes from `package:flutter/widgets.dart`, reached through
`package:flutter/material.dart` in all three files. No import changes.

## Steps

1. `lib/features/catalog/presentation/pages/search_page.dart` — three
   handlers, at 282, 316 and 358.
2. `lib/features/curator/presentation/product_editor_page.dart` — one, at 813.
3. `lib/features/account/presentation/account_settings_page.dart` — one, at
   211.
4. Run `dart format` on the three changed files.
5. Manually: on Search, type a query, tap Filters, close the sheet, and confirm
   the keyboard stays down.

## Check it

- `dart analyze` exits clean.
- `grep -c "FocusManager.instance.primaryFocus" lib/features/catalog/presentation/pages/search_page.dart`
  → `3`
- `grep -c "FocusManager.instance.primaryFocus" lib/features/curator/presentation/product_editor_page.dart`
  → `1`
- `grep -c "FocusManager.instance.primaryFocus" lib/features/account/presentation/account_settings_page.dart`
  → `1`
- `grep -rc "FocusScope" lib --include=*.dart | grep -v ':0'` → no output.
  `FocusScope` is the wrong tool and must not appear.
- `flutter test` passes.

## Don't touch

- `lib/features/curator/presentation/campaigns_list_page.dart:82` and
  `lib/features/admin/presentation/catalog_tags_page.dart:103`. Both open a
  dialog that *contains* the only field on that surface — there is nothing
  focused when the dialog opens, and both dialogs autofocus their field on
  purpose.
- `lib/features/engagement/presentation/watchlists_page.dart:343`. That sheet
  is opened from a list row, not from beside a field.
- `lib/features/curator/presentation/image_studio_sheet.dart:51`. It runs
  inside a sheet that has no text field.
- The dialogs and sheets themselves. This fix is entirely on the opener side.
- Adding a "tap outside to dismiss the keyboard" gesture anywhere. Different
  rule, not in scope.
- No new dependencies.

## STOP if

- `grep -rn "FocusManager\|FocusScope" lib --include=*.dart` returns anything
  before you start.
- Any of the five handlers does not match its excerpt in "Where".
- A handler has an early `return` above the point where you would insert the
  call — the unfocus must still come first, before any branch that can open a
  modal.
- A check fails twice.

## When you're done

Opening the filter, sort or save sheet from Search, submitting from the curator
product editor, or closing an account no longer leaves the keyboard waiting to
pop back when the modal closes. Type a search query, tap Filters, then dismiss
the sheet.
