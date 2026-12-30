import 'package:lookta_ui/lookta_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/lookta_tokens.dart';
import '../../core/domain/money.dart';
import '../../core/foundation/gcc_currency.dart';
import '../../l10n/l10n.dart';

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
          // On a card it is one more line of words. Only the product page,
          // where the four facts stand side by side, gives each its own box.
          constraints: BoxConstraints(minHeight: compact ? 0 : 44),
          padding: compact
              ? EdgeInsets.zero
              : const EdgeInsets.symmetric(
                  horizontal: Gap.sm,
                  vertical: Gap.xs,
                ),
          decoration: compact
              ? null
              : BoxDecoration(
                  color: background,
                  border: Border.all(color: color.withValues(alpha: 0.48)),
                  borderRadius: BorderRadius.circular(context.shapes.medium),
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
          textDirection: _directionOf(value),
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
  final mark = TextSpan(
    text: symbol.text,
    style: (style ?? const TextStyle()).copyWith(fontFamily: symbol.fontFamily),
  );
  // The new Gulf symbols go to the left of the number in both languages. A
  // written code or abbreviation still follows it.
  return symbol.fontFamily == null
      ? [TextSpan(text: '$amount ', style: style), mark]
      : [mark, TextSpan(text: '\u2009$amount', style: style)];
}

/// Holds a symbol to the left of its number, whatever the page's direction.
TextDirection? _directionOf(Money value) =>
    GccCurrency.symbolFor(value.currency).fontFamily == null
    ? null
    : TextDirection.ltr;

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
          textDirection: _directionOf(range.low),
        ),
      ),
    );
  }
}

/// Saves a product: an open frame that closes around it.
class LooktaSaveButton extends StatelessWidget {
  /// Creates a save control for the product called [title].
  const LooktaSaveButton({
    required this.isSaved,
    required this.title,
    required this.onPressed,
    super.key,
  });

  /// Whether the product is saved.
  final bool isSaved;

  /// The product's name, spoken with the control.
  final String title;

  /// Saves or lets go.
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => FrameSave(
    saved: isSaved,
    label: '${isSaved ? context.l10n.saved : context.l10n.save}: $title',
    onChanged: (_) => onPressed(),
  );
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
