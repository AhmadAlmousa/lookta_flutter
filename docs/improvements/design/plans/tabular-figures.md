# Fix: Numbers in the admin consoles do not line up column to column

> Follow the steps in order. Run every check. If anything in "STOP if"
> happens, stop and report instead of improvising.

- **Link**: https://flutterpro.design/details/md/tabular-figures
- **Needs new dependency**: none

## Why

In most fonts a `1` is narrower than an `8`, so a row of metric tiles or a
column of totals never quite aligns, and a figure that updates on refresh
shifts the digits after it. The admin consoles are made of exactly those: 34
metric tiles across analytics, earnings, jobs and health, plus a column of
money amounts per country. The shopper-facing prices already use tabular
figures; the operational surfaces do not.

## Where

The app already has the token and two widgets that use it correctly — these are
the exemplars:

```dart
// lib/app/theme/lookta_tokens.dart:376 — current
  /// Compact tabular style for operational metadata.
  TextStyle get operationalTextStyle => Theme.of(this).textTheme.bodySmall!
      .copyWith(fontFamily: 'monospace', fontFeatures: _tabularFigures);
}

const _tabularFigures = <FontFeature>[FontFeature.tabularFigures()];
```

```dart
// lib/shared/widgets/lookta_content_widgets.dart:130 — current
    final amountStyle = style?.copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
    );
```

`lookta_content_widgets.dart:204` does the same for price ranges.

The admin metric tile draws its figure with no such feature. This one widget is
used 34 times:

```dart
// lib/features/admin/presentation/admin_widgets.dart:386 — current
                        Text(
                          value,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.headlineSmall?.copyWith(
                            color: emphasis
                                ? scheme.onPrimaryContainer
                                : accent,
                          ),
                        ),
```

Its `value` is always a figure — counts, orders, rates, money — supplied at 34
call sites such as:

```dart
// lib/features/admin/presentation/admin_analytics_page.dart:375 — current
              AdminMetric(
                label: l10n.analyticsOrders30d,
                value:
                    summary.orders30d?.toString() ?? l10n.analyticsNotMeasured,
                accent: _accent(context, measured: summary.orders30d != null),
              ),
```

And a column of money amounts, stacked so they are read against each other:

```dart
// lib/features/admin/presentation/admin_analytics_page.dart:1511 — current
        else
          for (final amount in amounts)
            Text(_moneyLabel(amount), style: theme.textTheme.titleMedium),
```

## The fix

Two edits. `FontFeature` comes from `dart:ui` by way of
`package:flutter/material.dart`, which both files already import — the same as
`lookta_content_widgets.dart`, which uses it with no extra import.

```dart
// target — lib/features/admin/presentation/admin_widgets.dart:386
                        Text(
                          value,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          // Every metric's value is a figure, and a row of
                          // tiles is read across, so the digits have to be
                          // the same width or the columns never line up.
                          style: textTheme.headlineSmall?.copyWith(
                            fontFeatures: const [
                              FontFeature.tabularFigures(),
                            ],
                            color: emphasis
                                ? scheme.onPrimaryContainer
                                : accent,
                          ),
                        ),
```

```dart
// target — lib/features/admin/presentation/admin_analytics_page.dart:1511
        else
          for (final amount in amounts)
            Text(
              _moneyLabel(amount),
              style: theme.textTheme.titleMedium?.copyWith(
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
```

A metric whose value is a phrase rather than a figure — the
`l10n.analyticsNotMeasured` fallback — is unaffected: tabular figures change
digit widths only, and there are no digits in it.

## Steps

1. Add `fontFeatures: const [FontFeature.tabularFigures()],` to the value
   `Text`'s `copyWith` in
   `lib/features/admin/presentation/admin_widgets.dart:386`, with the comment
   above it.
2. Wrap the money amount at
   `lib/features/admin/presentation/admin_analytics_page.dart:1513` in a
   `copyWith` carrying the same feature.
3. Run `dart format` on both files.
4. Manually: open Admin → Analytics and confirm a row of metric tiles keeps
   its figures aligned, and that the per-country money column lines up
   decimal to decimal.

## Check it

- `dart analyze` exits clean.
- `grep -c "FontFeature.tabularFigures" lib/features/admin/presentation/admin_widgets.dart`
  → `1`
- `grep -c "FontFeature.tabularFigures" lib/features/admin/presentation/admin_analytics_page.dart`
  → `1`
- `grep -c "AdminMetric(" lib` (recursive, `--include=*.dart`) → `34`, unchanged
  — this plan edits the widget, never its call sites.
- `flutter test` passes.

## Don't touch

- The 34 `AdminMetric(...)` call sites. One edit inside the widget covers all
  of them; touching the call sites would be 34 chances to introduce a
  difference.
- `LooktaPrice` and `LooktaPriceRange` in
  `lib/shared/widgets/lookta_content_widgets.dart:130` and `:204`. They already
  do this.
- `operationalTextStyle` and `_tabularFigures` in
  `lib/app/theme/lookta_tokens.dart`. Already correct, and used by
  `lookta_content_widgets.dart:329` and `lookta_state_widgets.dart:233`.
- Numbers inside sentences — labels, body copy, the `analyticsNotMeasured`
  phrase. The article is explicit that equal-width digits look loose in running
  text.
- The app's global `textTheme`. Tabular figures are not a global setting.
- `lib/core/foundation/latin_digits.dart`. It decides which digits are printed;
  this fix decides how wide they are drawn. Unrelated.
- No new dependencies.

## STOP if

- `AdminMetric`'s value `Text` does not match the excerpt in "Where".
- `grep -c "AdminMetric(" lib --include=*.dart` returns something other than
  34 before you start — the plan's leverage claim would be stale, though the
  fix is still correct.
- A check fails twice.

## When you're done

Figures across every admin console tile, and the per-country money column in
analytics, now use equal-width digits, so rows and columns of numbers line up
and a refreshed figure no longer nudges the ones beside it. Open Admin →
Analytics.
