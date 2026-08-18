# Fix: The keyboard's action key does nothing but close the keyboard

> Follow the steps in order. Run every check. If anything in "STOP if"
> happens, stop and report instead of improvising.

- **Link**: https://flutterpro.design/details/md/text-input-action
- **Needs new dependency**: none

## Why

Filling a form should be possible from the keyboard alone: the action key moves
to the next field, and on the last one it submits. In five of this app's forms
the key is Flutter's default "done", which just closes the keyboard, so the
user has to reach up and tap each field by hand — including on the
set-password screen, where both fields are obscured and tapping the wrong one
is easy to miss.

## Where

Some fields in the app already do this right, and are the exemplars:

```dart
// lib/features/auth/presentation/auth_page.dart:102 — current
                  textInputAction: widget.mode == AuthPageMode.forgotPassword
```

```
lib/features/auth/presentation/auth_page.dart:121          TextInputAction.done
lib/features/operations/presentation/new_product_page.dart:90   TextInputAction.done
lib/features/catalog/presentation/pages/search_page.dart:457    TextInputAction.search
lib/features/curator/presentation/discover_page.dart:270        TextInputAction.search
lib/features/admin/presentation/template_fields_page.dart:344   TextInputAction.newline
```

Five forms have two or more **single-line** fields and set nothing.

### 1. Set password — `lib/features/auth/presentation/set_password_page.dart`

```dart
// lib/features/auth/presentation/set_password_page.dart:232 — current
          TextFormField(
            key: const ValueKey('set-password-new-field'),
            controller: passwordController,
            obscureText: true,
            autofillHints: const [AutofillHints.newPassword],
            decoration: InputDecoration(
              labelText: l10n.setPasswordNew,
              prefixIcon: const Icon(Icons.lock_outline_rounded),
            ),
            validator: (value) =>
                (value?.length ?? 0) < 6 ? l10n.passwordTooShort : null,
          ),
          const SizedBox(height: 14),
          TextFormField(
            key: const ValueKey('set-password-confirm-field'),
            controller: confirmController,
            obscureText: true,
            autofillHints: const [AutofillHints.newPassword],
            decoration: InputDecoration(
              labelText: l10n.setPasswordConfirm,
              prefixIcon: const Icon(Icons.lock_outline_rounded),
            ),
            validator: (value) => value == passwordController.text
                ? null
                : l10n.setPasswordMismatch,
          ),
```

The form's submit is passed in as `onSubmit` (see `set_password_page.dart:126`,
`onSubmit: _submit`). Use whatever name the enclosing widget gives it.

### 2. Change password — `lib/features/account/presentation/account_settings_page.dart`

```dart
// lib/features/account/presentation/account_settings_page.dart:161 — current
        TextField(
          controller: _current,
          obscureText: true,
          enabled: !_busy,
          autocorrect: false,
          enableSuggestions: false,
          decoration: InputDecoration(
            labelText: context.l10n.currentPasswordLabel,
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _next,
          obscureText: true,
          enabled: !_busy,
          autocorrect: false,
          enableSuggestions: false,
          decoration: InputDecoration(labelText: context.l10n.newPasswordLabel),
        ),
```

### 3. Add/edit tag — `lib/features/admin/presentation/catalog_tags_page.dart`

```dart
// lib/features/admin/presentation/catalog_tags_page.dart:151 — current
          TextField(
            controller: _name,
            decoration: InputDecoration(labelText: context.l10n.fieldName),
            onChanged: (value) {
              if (!_slugEdited) _slug.text = slugify(value);
            },
          ),
          TextField(
            controller: _slug,
            decoration: InputDecoration(
              labelText: context.l10n.fieldSlug,
              // A slug is a public filter value, so changing it changes a URL
              // somebody may already have shared.
              helperText: context.l10n.slugHelp,
            ),
            onChanged: (_) => _slugEdited = true,
          ),
```

### 4. Broadcast — `lib/features/admin/presentation/broadcasts_page.dart`

```dart
// lib/features/admin/presentation/broadcasts_page.dart:51 — current
                TextField(
                  controller: _title,
                  decoration: InputDecoration(
                    labelText: context.l10n.fieldTitle,
                  ),
                  maxLength: 160,
                ),
                TextField(
                  controller: _body,
                  decoration: InputDecoration(
                    labelText: context.l10n.fieldBody,
                  ),
                  maxLines: 3,
                  maxLength: 1000,
                ),
                TextField(
                  controller: _path,
```

The middle field has `maxLines: 3`, so it is multiline and **exempt** — its
return key must keep inserting a line break.

### 5. Block titles — `lib/features/admin/presentation/homepage_block_sheet.dart`

```dart
// lib/features/admin/presentation/homepage_block_sheet.dart:542 — current
        TextField(
          controller: _arabic,
          textDirection: TextDirection.rtl,
          decoration: InputDecoration(labelText: context.l10n.blockTitleArabic),
          onChanged: (value) => widget.controller.update(
            widget.block.id,
            (current) => current.copyWith(title: value),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _english,
          textDirection: TextDirection.ltr,
          decoration: InputDecoration(
            labelText: context.l10n.blockTitleEnglish,
          ),
```

## The fix

Every non-last single-line field gets `TextInputAction.next`; the last gets
`TextInputAction.done` with `onFieldSubmitted` (on a `TextFormField`) or
`onSubmitted` (on a `TextField`) wired to the same method the form's button
calls.

With `next`, Flutter moves focus by itself — do not add `FocusNode`s.

```dart
// target — set_password_page.dart, first field
          TextFormField(
            key: const ValueKey('set-password-new-field'),
            controller: passwordController,
            obscureText: true,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.newPassword],
            // ...unchanged
          ),
```

```dart
// target — set_password_page.dart, second field
          TextFormField(
            key: const ValueKey('set-password-confirm-field'),
            controller: confirmController,
            obscureText: true,
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) => onSubmit(),
            autofillHints: const [AutofillHints.newPassword],
            // ...unchanged
          ),
```

Per form, the assignment is:

| Form | `next` | `done` + submit |
|---|---|---|
| set_password_page | `passwordController` field (:232) | `confirmController` field (:245), calls the widget's `onSubmit` |
| account_settings_page | `_current` (:161) | `_next` (:172), calls the same method the section's save button calls |
| catalog_tags_page | `_name` (:151) | `_slug` (:158), calls the same handler as the dialog's confirm `FilledButton` |
| broadcasts_page | `_title` (:51) | `_path` (:66), calls the same method the send button calls |
| homepage_block_sheet | `_arabic` (:542) | `_english` (:552) — this sheet saves live through `onChanged` and has no submit, so use `done` with **no** `onSubmitted` |

To find the submit for each, read the button next to the form in the same file
and reuse the exact expression its `onPressed` uses. Do not invent a new
method, and do not add `onEditingComplete` — supplying it would replace the
automatic focus movement.

## Steps

1. `lib/features/auth/presentation/set_password_page.dart` — fields at 232
   and 245.
2. `lib/features/account/presentation/account_settings_page.dart` — fields at
   161 and 172.
3. `lib/features/admin/presentation/catalog_tags_page.dart` — fields at 151
   and 158.
4. `lib/features/admin/presentation/broadcasts_page.dart` — fields at 51 and
   66. Leave the `maxLines: 3` field at 58 alone.
5. `lib/features/admin/presentation/homepage_block_sheet.dart` — fields at 542
   and 552.
6. Run `dart format` on the five changed files.
7. Manually walk the set-password screen using only the keyboard: type,
   press the action key, type, press it again, confirm the form submits.

## Check it

- `dart analyze` exits clean.
- Each of these returns `2`:
  - `grep -c "textInputAction" lib/features/auth/presentation/set_password_page.dart`
  - `grep -c "textInputAction" lib/features/account/presentation/account_settings_page.dart`
  - `grep -c "textInputAction" lib/features/admin/presentation/catalog_tags_page.dart`
  - `grep -c "textInputAction" lib/features/admin/presentation/broadcasts_page.dart`
  - `grep -c "textInputAction" lib/features/admin/presentation/homepage_block_sheet.dart`
- `grep -c "onEditingComplete" lib` (recursive) → `0`
- `grep -c "TextInputAction.next" lib/features/auth/presentation/set_password_page.dart`
  → `1`
- `flutter test` passes — `test/journeys_test.dart` drives the auth and admin
  flows.

## Don't touch

- Multiline fields. `broadcasts_page.dart:58` (`maxLines: 3`),
  `campaign_editor_page.dart:196` (`minLines: 3, maxLines: 6`),
  `product_review_page.dart:462` and `:749` (`maxLines: 2` and `3`), and
  `template_fields_page.dart:344` (already `TextInputAction.newline`). Their
  return key must insert a line break.
- `lib/features/curator/presentation/campaign_editor_page.dart`. It has one
  single-line field and one multiline one, so it is not a multi-field form for
  this rule.
- Fields that already set `textInputAction`
  (`auth_page.dart:102` and `:121`, `new_product_page.dart:90`,
  `search_page.dart:457`, `discover_page.dart:270`).
- Single-field surfaces: `catalog_collections_page.dart:142`,
  `campaigns_list_page.dart:130`, `save_search_dialog.dart`,
  `account_settings_page.dart:93` (the display-name section is its own
  one-field form with its own button).
- No new dependencies, and no new `FocusNode`s.

## STOP if

- Any of the five excerpts in "Where" does not match the file.
- You cannot find the submit expression for a form from the button beside it.
  Report which one rather than guessing.
- A field you were about to mark `next` turns out to have `maxLines` above 1.
- A check fails twice.

## When you're done

Five forms can now be completed from the keyboard alone — the action key walks
to the next field and submits on the last. Open the set-password screen, type a
password, and press the keyboard's action key twice.
