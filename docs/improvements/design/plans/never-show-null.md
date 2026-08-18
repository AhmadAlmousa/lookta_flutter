# Fix: A missing value from the API shows as a blank spot on screen

> Follow the steps in order. Run every check. If anything in "STOP if"
> happens, stop and report instead of improvising.

- **Link**: https://flutterpro.design/details/md/never-show-null
- **Needs new dependency**: none

## Why

Several repositories turn a missing API string into an empty one, and the
screen then draws nothing where a value should be — a shop with no name renders
as a blank line in the admin analytics table, and the reader cannot tell
whether the name is missing or the row is broken. The `?? ''` and `.isNotEmpty`
guards scattered through the app each cover one of the three cases; none of
them covers a backend that serialises null as the literal string `"null"`.

## Where

There is no shared display guard. The one similarly-named helper is a
*submission validator* for typed spec values, not a display guard, and must not
be confused with it:

```dart
// lib/features/curator/domain/curator_models.dart:415 — current
bool isUsableSpecValue(Object? value) => switch (value) {
```

Repositories that collapse a missing string to empty, so the emptiness reaches
the UI rather than staying nullable:

```dart
// lib/features/catalog/data/supabase_discovery_repository.dart:108 — current
      description: ContractValidation.nullableString(json, 'description') ?? '',
```

```
lib/features/catalog/data/supabase_discovery_repository.dart:188  description
lib/features/catalog/data/supabase_discovery_repository.dart:208  description
lib/features/admin/domain/shop_analytics.dart:199                 shop_name
lib/features/admin/domain/product_analytics.dart:287, 672, 884    title
lib/features/admin/domain/product_analytics.dart:581              name
lib/features/admin/domain/system_health.dart:283                  summary
lib/features/admin/domain/system_health.dart:380                  name
```

Display sites that guard by hand — correct for `null` and `''`, blind to
`"null"`:

```dart
// lib/features/catalog/presentation/widgets/home_grid.dart:274 — current
        if (wide && section.description.isNotEmpty) ...[
```

```
lib/features/catalog/presentation/widgets/home_grid.dart:369
lib/features/catalog/presentation/pages/editorial_page.dart:217
lib/features/catalog/presentation/pages/editorial_page.dart:315
lib/features/admin/presentation/product_review_page.dart:268
```

And one display site with no guard at all — an empty shop name renders as a
blank row:

```dart
// lib/features/admin/presentation/admin_shop_analytics_page.dart:195 — current
            Text(shop.shopName, style: theme.textTheme.titleMedium),
```

## The fix

One shared extension, then use it at the display sites. Do **not** change the
repositories: their `?? ''` keeps the model types non-nullable, which the rest
of the app depends on, and the guard belongs where the value is drawn.

### New file

Create `lib/core/foundation/display_string.dart`:

```dart
/// Display guards for strings that came from an API.
///
/// A field can arrive missing in three shapes — `null`, empty, or the literal
/// text `'null'` from a backend that serialised it that way — and all three
/// draw as a blank or as the word "null" on screen. `?? '-'` catches only the
/// first, so the check lives here once instead of being re-guessed per screen.
extension DisplayString on String? {
  /// Whether this is worth showing to a person.
  bool get isUsable {
    final value = this;
    return value != null && value.isNotEmpty && value != 'null';
  }

  /// This string, or [placeholder] when it is not worth showing.
  String orPlaceholder([String placeholder = '—']) {
    return isUsable ? this! : placeholder;
  }
}
```

The default placeholder is an em dash, which is what
`lib/features/admin/presentation/product_review_page.dart:152` already uses for
a missing timestamp. Keep it consistent with that rather than introducing `-`.

### Applying it

Replace each hand-rolled guard with `isUsable`, which reads the same and covers
the third case:

```dart
// target — lib/features/catalog/presentation/widgets/home_grid.dart:274
        if (wide && section.description.isUsable) ...[
```

```dart
// target — lib/features/catalog/presentation/widgets/home_grid.dart:369
      body: section.description.isUsable ? section.description : null,
```

Note the inversion at 369: the current line is
`section.description.isEmpty ? null : section.description`, so the branches
swap when you move to the positive test.

`editorial_page.dart:217` and `:315` and `product_review_page.dart:268` follow
the same shape as line 274 — `.isNotEmpty` becomes `.isUsable`.

Give the unguarded display a placeholder:

```dart
// target — lib/features/admin/presentation/admin_shop_analytics_page.dart:195
            Text(
              shop.shopName.orPlaceholder(),
              style: theme.textTheme.titleMedium,
            ),
```

Add the import to each of the four changed feature files, matching the `../`
depth of the other `core/foundation` imports already in that file — for example
`import '../../../../core/foundation/display_string.dart';`.

Because the extension is on `String?`, it applies to non-nullable `String`
values too; no casts or `?.` are needed at any of these sites.

## Steps

1. Create `lib/core/foundation/display_string.dart` with the file above.
2. `lib/features/catalog/presentation/widgets/home_grid.dart` — lines 274 and
   369, plus the import.
3. `lib/features/catalog/presentation/pages/editorial_page.dart` — lines 217
   and 315, plus the import.
4. `lib/features/admin/presentation/product_review_page.dart` — line 268, plus
   the import.
5. `lib/features/admin/presentation/admin_shop_analytics_page.dart` — line 195,
   plus the import.
6. Run `dart format` on the five changed files.

## Check it

- `dart analyze` exits clean.
- `grep -c "extension DisplayString" lib/core/foundation/display_string.dart`
  → `1`
- `grep -c "isUsable" lib/features/catalog/presentation/widgets/home_grid.dart`
  → `2`
- `grep -c "isUsable" lib/features/catalog/presentation/pages/editorial_page.dart`
  → `2`
- `grep -c "isUsable" lib/features/admin/presentation/product_review_page.dart`
  → `1`
- `grep -c "orPlaceholder" lib/features/admin/presentation/admin_shop_analytics_page.dart`
  → `1`
- `grep -c "description.isNotEmpty" lib/features/catalog/presentation/pages/editorial_page.dart`
  → `0`
- `flutter test` passes.

## Don't touch

- `isUsableSpecValue` at
  `lib/features/curator/domain/curator_models.dart:415` and its three callers.
  It validates typed spec values before *submission* — a different job, and
  renaming or merging it would change what the curator studio refuses to send.
- The repository `?? ''` lines. Making those nullable would ripple through the
  models, the drift cache and the contract tests. The guard belongs at the
  display.
- `?? l10n.analyticsNotMeasured` and the other localized fallbacks at
  `admin_analytics_page.dart:377`, `:481`, `:647`, `:739`,
  `admin_shop_analytics_page.dart:216`, `affiliate_alerts_page.dart:74`
  and `:75`. Each already names *why* the value is absent, in the user's
  language, which is better than a dash. Leave them.
- Numbers and dates. `lib/core/foundation/latin_digits.dart` already formats
  those.
- No new dependencies.

## STOP if

- `lib/core/foundation/display_string.dart` already exists.
- Adding the extension makes `dart analyze` report an ambiguous member on
  `String` — something else in scope already defines `isUsable` on strings.
- Any excerpt in "Where" does not match the file.
- A check fails twice.

## When you're done

Missing text from the API is now caught by one shared check that covers null,
empty and the literal word "null", instead of five different hand-written
guards. A shop with no name shows an em dash in the admin shop analytics table
rather than a blank line — open Admin → Shop analytics to see it.
