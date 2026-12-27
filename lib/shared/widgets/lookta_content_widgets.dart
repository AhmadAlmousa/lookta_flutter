import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/lookta_tokens.dart';
import '../../core/domain/money.dart';
import '../../core/foundation/gcc_currency.dart';
import '../../l10n/l10n.dart';
import 'lookta_expressive.dart';

/// The source concept represented by a trust signal.
enum LooktaTrustSignalKind {
  /// AliExpress positive-feedback percentage.
  positiveFeedback,

  /// AliExpress order volume over the last 30 days.
  orderVolume,

  /// The AliExpress shopper rating and how many buyers left one.
  marketplaceRating,

  /// Lookta's independent Curator rating.
  curatorRating,
}

/// A descriptive trust signal that never relies on color alone.
class LooktaTrustSignal extends StatelessWidget {
  /// Creates a labeled trust signal.
  const LooktaTrustSignal({
    required this.kind,
    required this.label,
    this.compact = false,
    super.key,
  });

  /// Concept represented by the signal.
  final LooktaTrustSignalKind kind;

  /// Complete visible and spoken description.
  final String label;

  /// Whether to use the smaller card treatment.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final (color, icon) = switch (kind) {
      LooktaTrustSignalKind.positiveFeedback => (
        context.semantics.positiveSignal,
        Icons.thumb_up_alt_outlined,
      ),
      LooktaTrustSignalKind.orderVolume => (
        context.semantics.orderSignal,
        Icons.shopping_bag_outlined,
      ),
      LooktaTrustSignalKind.marketplaceRating => (
        context.semantics.marketplaceRatingSignal,
        // A group of people, not a star. A star here would be read as the
        // page's rating, and the page's rating is the Curator's.
        Icons.groups_outlined,
      ),
      LooktaTrustSignalKind.curatorRating => (
        context.semantics.curatorSignal,
        Icons.auto_awesome_outlined,
      ),
    };
    final background = Color.alphaBlend(
      color.withValues(alpha: 0.12),
      Theme.of(context).colorScheme.surfaceContainerLow,
    );
    return Semantics(
      label: label,
      readOnly: true,
      child: ExcludeSemantics(
        child: Container(
          constraints: const BoxConstraints(minHeight: 44),
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 10 : 13,
            vertical: compact ? 7 : 9,
          ),
          decoration: BoxDecoration(
            color: background,
            border: Border.all(color: color.withValues(alpha: 0.48)),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: compact ? 16 : 18, color: color),
              const SizedBox(width: 7),
              Flexible(
                child: Text(
                  label,
                  maxLines: compact ? 1 : null,
                  overflow: compact ? TextOverflow.ellipsis : null,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: color,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Localized price text with tabular figures and descriptive semantics.
class LooktaCurrencyText extends StatelessWidget {
  /// Creates localized currency text.
  const LooktaCurrencyText({
    required this.money,
    this.style,
    this.unavailable = '—',
    super.key,
  });

  /// Amount to render, or `null` when no current price is available.
  final Money? money;

  /// Optional visible text style.
  final TextStyle? style;

  /// Honest placeholder used when [money] is unavailable.
  final String unavailable;

  @override
  Widget build(BuildContext context) {
    final value = money;
    final amountStyle = style?.copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    if (value == null) {
      return Semantics(
        label: context.l10n.priceUnavailable,
        readOnly: true,
        child: ExcludeSemantics(child: Text(unavailable, style: amountStyle)),
      );
    }

    // The full locale, not just its language: `ar_SA` and `ar` group and
    // separate differently, and this widget was dropping the country subtag
    // that every other part of the market context carries.
    final locale = Localizations.localeOf(context);
    final amount = value.format(locale.toLanguageTag());
    return Semantics(
      // Spoken as the code, always. A screen reader cannot pronounce a glyph
      // that has no name yet, and `#` would be read as "number sign".
      label: context.l10n.priceSemantics(
        context.l10n.currencyPrice(amount, value.currency),
      ),
      readOnly: true,
      child: ExcludeSemantics(
        child: Text.rich(
          TextSpan(children: moneySpans(value, amount, amountStyle)),
        ),
      ),
    );
  }
}

/// The amount and its currency mark, as spans that keep the mark's own font.
///
/// Shared with [LooktaPriceRangeText] rather than copied into it: for SAR the
/// symbol character is a literal hash in any family but its own, so a second
/// renderer that forgot to carry `fontFamily` would print `#` at the exact
/// moment a shopper is deciding whether to spend money.
List<InlineSpan> moneySpans(Money value, String amount, TextStyle? style) {
  final symbol = GccCurrency.symbolFor(value.currency);
  return [
    TextSpan(text: '$amount ', style: style),
    TextSpan(
      text: symbol.text,
      style: (style ?? const TextStyle()).copyWith(
        fontFamily: symbol.fontFamily,
      ),
    ),
  ];
}

/// The cheapest and dearest an item's options cost.
///
/// Rendered only where the two genuinely differ — [PriceRange] does not exist
/// otherwise — so this never prints a range a shopper cannot act on.
///
/// The currency mark is repeated on both ends rather than factored out to one
/// side of the dash. It reads as redundant in English and is not: this renders
/// right-to-left as well, where a single mark shared across a dash attaches
/// visually to whichever end the direction happens to put last.
class LooktaPriceRangeText extends StatelessWidget {
  /// Creates a spread label.
  const LooktaPriceRangeText({required this.range, this.style, super.key});

  /// Bounds to render, cheapest first.
  final PriceRange range;

  /// Optional visible text style.
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final amountStyle = style?.copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final locale = Localizations.localeOf(context);
    final low = range.low.format(locale.toLanguageTag());
    final high = range.high.format(locale.toLanguageTag());
    return Semantics(
      label: context.l10n.priceRangeSemantics(
        context.l10n.currencyPrice(low, range.low.currency),
        context.l10n.currencyPrice(high, range.high.currency),
      ),
      readOnly: true,
      child: ExcludeSemantics(
        child: Text.rich(
          TextSpan(
            children: [
              ...moneySpans(range.low, low, amountStyle),
              TextSpan(text: ' – ', style: amountStyle),
              ...moneySpans(range.high, high, amountStyle),
            ],
          ),
        ),
      ),
    );
  }
}

/// Accessible save control with immediate tactile feedback.
class LooktaSaveButton extends StatelessWidget {
  /// Creates a save or unsave button.
  const LooktaSaveButton({
    required this.isSaved,
    required this.onPressed,
    this.compact = false,
    this.onImage = false,
    super.key,
  });

  /// Whether the represented item is currently saved.
  final bool isSaved;

  /// Called after light tactile feedback.
  final VoidCallback? onPressed;

  /// Whether to render as an icon-only control.
  final bool compact;

  /// Whether this sits directly on a photograph rather than on a surface.
  ///
  /// A filled container over a product photograph puts a grey slab on the
  /// picture the card exists to show. On an image the glyph carries itself
  /// instead: white with a soft dark shadow, which stays legible over both a
  /// bright and a dark photograph without measuring either.
  final bool onImage;

  @override
  Widget build(BuildContext context) {
    final label = isSaved ? context.l10n.saved : context.l10n.save;
    final icon = isSaved ? Icons.bookmark : Icons.bookmark_border_rounded;
    void activate() {
      HapticFeedback.selectionClick();
      onPressed?.call();
    }

    if (onImage) {
      return IconButton(
        tooltip: label,
        onPressed: onPressed == null ? null : activate,
        // Overrides the global icon-button theme, which pins every icon to
        // `ink` — correct on a surface, invisible on a dark photograph.
        style: IconButton.styleFrom(foregroundColor: Colors.white),
        icon: Icon(
          icon,
          color: isSaved ? Theme.of(context).colorScheme.primary : Colors.white,
          shadows: onImageShadows,
        ),
      );
    }
    if (compact) {
      return LooktaMorphingIconButton(
        selected: isSaved,
        tooltip: label,
        onPressed: onPressed == null ? null : activate,
        icon: Icons.bookmark_border_rounded,
        selectedIcon: Icons.bookmark_rounded,
      );
    }
    final scheme = Theme.of(context).colorScheme;
    return FilledButton.tonalIcon(
      onPressed: onPressed == null ? null : activate,
      icon: Icon(icon),
      label: Text(label),
      style: FilledButton.styleFrom(
        backgroundColor: isSaved
            ? scheme.primaryContainer
            : scheme.secondaryContainer,
        foregroundColor: isSaved
            ? scheme.onPrimaryContainer
            : scheme.onSecondaryContainer,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(isSaved ? 16 : 1000),
        ),
      ),
    );
  }
}

/// Separates a glyph or a word from whatever photograph is behind it.
///
/// Two shadows rather than one: a tight opaque core that survives a bright
/// image, and a wide soft halo that survives a busy one.
const onImageShadows = <Shadow>[
  Shadow(color: Color(0x8A000000), blurRadius: 3),
  Shadow(color: Color(0x66000000), blurRadius: 10),
];

/// Selectable presentation for codes, identifiers, URLs, and timestamps.
class LooktaOperationalText extends StatelessWidget {
  /// Creates selectable operational text.
  const LooktaOperationalText(this.data, {super.key});

  /// Operational value to render.
  final String data;

  @override
  Widget build(BuildContext context) {
    return SelectableText(data, style: context.operationalTextStyle);
  }
}
