# Fix: The keyboard stays up covering half the screen when the user scrolls

> Follow the steps in order. Run every check. If anything in "STOP if"
> happens, stop and report instead of improvising.

- **Link**: https://flutterpro.design/details/md/dismiss-keyboard-on-scroll
- **Needs new dependency**: none

## Why

Someone types into a field, then swipes down to read what is below it. The
keyboard stays, covering the bottom half of the screen, and they have to
dismiss it by hand before they can see anything. Scrolling is the signal that
they are done with the field. Thirteen scrollables in this app hold text
fields, and not one of them acts on that signal.

## Where

Nothing sets it anywhere. Verify before starting:

```
grep -rn "keyboardDismissBehavior" lib --include=*.dart    # expect: no output
```

Thirteen scrollables contain a text field. Each is quoted at its opening line;
the change in every case is one added argument.

```dart
// lib/features/catalog/presentation/pages/search_page.dart:166 — current
        child: SingleChildScrollView(
          key: const ValueKey('catalog-search-scroll'),
          controller: _scrollController,
```

```dart
// lib/features/catalog/presentation/pages/search_page.dart:299 — current
        child: SingleChildScrollView(
          child: _FilterControls(
```

```dart
// lib/features/account/presentation/account_settings_page.dart:30 — current
      body: SingleChildScrollView(
        child: LooktaPage(
          maxWidth: 640,
```

```dart
// lib/features/auth/presentation/auth_page.dart:57 — current
      body: SingleChildScrollView(
        child: LooktaPage(
          maxWidth: 560,
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 60),
```

```dart
// lib/features/auth/presentation/set_password_page.dart:108 — current
      body: SingleChildScrollView(
        child: LooktaPage(
          maxWidth: 560,
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 60),
```

```dart
// lib/features/operations/presentation/new_product_page.dart:71 — current
      body: SingleChildScrollView(
        child: LooktaPage(
          maxWidth: 760,
```

```dart
// lib/features/engagement/presentation/watchlists_page.dart:33 — current
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: LooktaPage(
            maxWidth: 760,
```

```dart
// lib/features/curator/presentation/campaign_editor_page.dart:33 — current
      body: SingleChildScrollView(
        child: LooktaPage(
          maxWidth: 860,
```

```dart
// lib/features/curator/presentation/discover_page.dart:242 — current
    return SingleChildScrollView(
      // Room for the floating bar, so the last candidate and the paging
      // controls can still be reached rather than sitting under it.
      padding: EdgeInsets.only(bottom: showImportBar ? 168 : 0),
```

```dart
// lib/features/curator/presentation/my_products_page.dart:39 — current
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: LooktaPage(
          maxWidth: 920,
```

```dart
// lib/features/curator/presentation/product_editor_page.dart:902 — current
          child: SingleChildScrollView(
            child: LooktaPage(
              maxWidth: 860,
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 140),
```

```dart
// lib/features/admin/presentation/homepage_block_sheet.dart:197 — current
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
```

```dart
// lib/shared/widgets/lookta_emoji_picker.dart:271 — current
    return CustomScrollView(
      slivers: [
```

## The fix

Add one argument as the **first** named argument of each scrollable, so it
reads consistently across the thirteen sites:

```dart
// target — the shape of every one of the thirteen edits
        SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          key: const ValueKey('catalog-search-scroll'),
          controller: _scrollController,
```

`ScrollViewKeyboardDismissBehavior` comes from `package:flutter/widgets.dart`,
which every one of these files already reaches through
`package:flutter/material.dart`. No import changes.

Two notes on scope:

- The emoji picker's `CustomScrollView` is the grid the user scrolls *after*
  typing a filter into the search field above it, exactly like search results.
  It takes `onDrag` for the same reason Search does.
- There is no chat screen in this app, so the article's `manual` exemption
  does not apply anywhere.

## Steps

Work through the list in order. For each file, find the quoted scrollable and
add `keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,` as its
first named argument.

1. `lib/features/catalog/presentation/pages/search_page.dart` — **two** sites,
   lines 166 and 299.
2. `lib/features/account/presentation/account_settings_page.dart:30`
3. `lib/features/auth/presentation/auth_page.dart:57`
4. `lib/features/auth/presentation/set_password_page.dart:108`
5. `lib/features/operations/presentation/new_product_page.dart:71`
6. `lib/features/engagement/presentation/watchlists_page.dart:33`
7. `lib/features/curator/presentation/campaign_editor_page.dart:33`
8. `lib/features/curator/presentation/discover_page.dart:242`
9. `lib/features/curator/presentation/my_products_page.dart:39`
10. `lib/features/curator/presentation/product_editor_page.dart:902`
11. `lib/features/admin/presentation/homepage_block_sheet.dart:197`
12. `lib/shared/widgets/lookta_emoji_picker.dart:271`
13. Run `dart format` on all twelve changed files.

## Check it

- `dart analyze` exits clean.
- `grep -c "keyboardDismissBehavior" lib/features/catalog/presentation/pages/search_page.dart`
  → `2`
- Each of these returns `1`:
  - `grep -c "keyboardDismissBehavior" lib/features/account/presentation/account_settings_page.dart`
  - `grep -c "keyboardDismissBehavior" lib/features/auth/presentation/auth_page.dart`
  - `grep -c "keyboardDismissBehavior" lib/features/auth/presentation/set_password_page.dart`
  - `grep -c "keyboardDismissBehavior" lib/features/operations/presentation/new_product_page.dart`
  - `grep -c "keyboardDismissBehavior" lib/features/engagement/presentation/watchlists_page.dart`
  - `grep -c "keyboardDismissBehavior" lib/features/curator/presentation/campaign_editor_page.dart`
  - `grep -c "keyboardDismissBehavior" lib/features/curator/presentation/discover_page.dart`
  - `grep -c "keyboardDismissBehavior" lib/features/curator/presentation/my_products_page.dart`
  - `grep -c "keyboardDismissBehavior" lib/features/curator/presentation/product_editor_page.dart`
  - `grep -c "keyboardDismissBehavior" lib/features/admin/presentation/homepage_block_sheet.dart`
  - `grep -c "keyboardDismissBehavior" lib/shared/widgets/lookta_emoji_picker.dart`
- `flutter test` passes.
- Manual: open the curator product editor, tap a field, type, then drag the
  page. The keyboard should slide away as the drag begins.

## Don't touch

- `lib/features/admin/presentation/homepage_block_sheet.dart:83`. That is the
  block palette sheet and it holds no text field.
- `lib/features/curator/presentation/product_editor_page.dart:78` and `:89`.
  Those are the error and loading states of the same page; neither has a field.
- The horizontal lists at
  `lib/features/curator/presentation/image_studio_sheet.dart:245` and
  `lib/features/admin/presentation/product_review_page.dart:166`.
  `keyboardDismissBehavior` is about vertical drags away from a field.
- The `ReorderableListView`s at
  `lib/features/admin/presentation/catalog_categories_page.dart:88` and
  `lib/features/admin/presentation/template_fields_page.dart:103`. Both are
  `shrinkWrap` lists with `NeverScrollableScrollPhysics` nested inside a parent
  scroll; they never scroll themselves.
- `AlertDialog` `content:` scrollables
  (`campaigns_list_page.dart:128`, `catalog_categories_page.dart:295` and
  `:454`, `template_fields_page.dart:699`,
  `account_settings_page.dart:216`). A dialog is a few lines tall and its
  field is the reason the dialog opened; dismissing on a drag there fights the
  user rather than helping.
- No new dependencies.

## STOP if

- `grep -rn "keyboardDismissBehavior" lib --include=*.dart` returns anything
  before you start.
- Any of the thirteen excerpts in "Where" does not match the file.
- A check fails twice.

## When you're done

Typing into a field and then scrolling now puts the keyboard away by itself,
across search, the auth pages, the curator studio and the admin sheets. Open
the curator product editor, type into any field, and drag the page.
