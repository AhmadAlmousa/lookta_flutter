# Fix: A page that exists to collect one value still makes you tap the field first

> Follow the steps in order. Run every check. If anything in "STOP if"
> happens, stop and report instead of improvising.

- **Link**: https://flutterpro.design/details/md/autofocus-single-field
- **Needs new dependency**: none

## Why

The "new product" page exists for one purpose: paste an AliExpress link. A
curator arrives having already copied the URL, and then has to tap the field
before they can paste it. Focusing it on open means the keyboard is up and the
paste target is live the moment the page appears.

## Where

The app already does this correctly in three places, which are the exemplars:

```dart
// lib/features/curator/presentation/campaigns_list_page.dart:129 — current
      content: TextField(
        controller: _controller,
        autofocus: true,
        maxLength: 160,
```

```
lib/features/engagement/presentation/save_search_dialog.dart:113
lib/shared/widgets/lookta_emoji_picker.dart:211
```

Two surfaces whose only input is one field miss it.

The page:

```dart
// lib/features/operations/presentation/new_product_page.dart:87 — current
              TextField(
                controller: _urlController,
                keyboardType: TextInputType.url,
                textInputAction: TextInputAction.done,
                autocorrect: false,
                enableSuggestions: false,
                decoration: InputDecoration(
                  labelText: context.l10n.aliExpressUrl,
                  hintText: 'https://www.aliexpress.com/item/…',
                  errorText: _localError,
                  prefixIcon: const Icon(Icons.link),
                ),
                onSubmitted: (_) => _submit(),
              ),
              const SizedBox(height: 18),
              FilledButton.icon(
                onPressed: _submit,
                icon: const Icon(Icons.travel_explore),
                label: Text(context.l10n.fetchSource),
              ),
```

Everything else on that page below the field is a preview of what the URL
resolved to, so the field plus its one button is the whole interaction.

And one dialog, which is the same situation as the two dialogs that already
autofocus:

```dart
// lib/features/admin/presentation/catalog_collections_page.dart:140 — current
    builder: (context) => AlertDialog(
      title: Text(context.l10n.addCollection),
      content: TextField(
        controller: title,
        decoration: InputDecoration(labelText: context.l10n.fieldTitle),
      ),
```

## The fix

One argument in each place, matching how the three existing sites write it —
`autofocus: true` immediately after `controller:`.

```dart
// target — lib/features/operations/presentation/new_product_page.dart:87
              TextField(
                controller: _urlController,
                autofocus: true,
                keyboardType: TextInputType.url,
                textInputAction: TextInputAction.done,
```

```dart
// target — lib/features/admin/presentation/catalog_collections_page.dart:142
      content: TextField(
        controller: title,
        autofocus: true,
        decoration: InputDecoration(labelText: context.l10n.fieldTitle),
      ),
```

The field at `new_product_page.dart:87` already has `textInputAction:
TextInputAction.done` and `onSubmitted: (_) => _submit()`, so the keyboard's
action key already submits. Nothing else is needed there.

## Steps

1. Add `autofocus: true,` after `controller: _urlController,` in
   `lib/features/operations/presentation/new_product_page.dart:87`.
2. Add `autofocus: true,` after `controller: title,` in
   `lib/features/admin/presentation/catalog_collections_page.dart:142`.
3. Run `dart format` on both files.
4. Manually open the curator "new product" page and confirm the keyboard comes
   up with the cursor already in the field.

## Check it

- `dart analyze` exits clean.
- `grep -c "autofocus: true" lib/features/operations/presentation/new_product_page.dart`
  → `1`
- `grep -c "autofocus: true" lib/features/admin/presentation/catalog_collections_page.dart`
  → `1`
- `flutter test` passes.

## Don't touch

- `lib/features/auth/presentation/auth_page.dart`. The sign-in page has an
  email field *and* alternative paths beside it; the article says explicitly
  not to autofocus there, because the keyboard would cover the other choices
  the user might have picked instead.
- `lib/features/auth/presentation/set_password_page.dart`. Two fields, so it is
  not a single-field page.
- `lib/features/catalog/presentation/pages/search_page.dart`. Search opens onto
  results the user reads; it is a page with a field, not a page that *is* a
  field.
- The three sites that already autofocus
  (`campaigns_list_page.dart:132`, `save_search_dialog.dart:113`,
  `lookta_emoji_picker.dart:211`). They are correct; do not restyle them.
- `lib/features/admin/presentation/catalog_tags_page.dart:151`. That dialog has
  two fields, name and slug — the keyboard-action plan covers it, not this one.
- No new dependencies.

## STOP if

- Either excerpt in "Where" does not match the file.
- `new_product_page.dart` turns out to have a second focusable input above the
  URL field.
- A check fails twice.

## When you're done

Opening the curator's "new product" page now puts the cursor in the link field
with the keyboard already up, so a copied URL can be pasted straight away — the
same as the "new campaign" and "save this search" dialogs already do. The
admin's "add collection" dialog behaves the same way now.
