import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/lookta_tokens.dart';
import '../../../../core/foundation/latin_digits.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/lookta_content_widgets.dart';
import '../../../../shared/widgets/lookta_state_widgets.dart';
import '../../application/product_detail_providers.dart';
import '../../domain/market_context.dart';

/// Delivery estimate and shipping cost for the selected shipping country.
///
/// Loads independently of the editorial record: when the provider is down or
/// unconfigured this module says so and the rest of the page is unaffected.
class ProductDeliveryModule extends ConsumerWidget {
  /// Creates the delivery module for [productId].
  const ProductDeliveryModule({
    required this.productId,
    required this.countryCode,
    super.key,
  });

  /// Product being displayed.
  final String productId;

  /// Shipping country in effect.
  final String countryCode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final market = ref.watch(liveMarketProvider(productId));
    return _MarketCard(
      title: l10n.deliveryTitle,
      icon: Icons.local_shipping_outlined,
      child: market.when(
        loading: () => Text(l10n.deliveryChecking(countryCode)),
        error: (error, stackTrace) => _Unavailable(
          message: l10n.deliveryUnavailable(countryCode),
          onRetry: () => ref.invalidate(liveMarketProvider(productId)),
        ),
        data: (value) => value == null
            ? Text(l10n.deliveryUnavailable(countryCode))
            : _DeliveryDetails(market: value, countryCode: countryCode),
      ),
    );
  }
}

class _DeliveryDetails extends StatelessWidget {
  const _DeliveryDetails({required this.market, required this.countryCode});

  final LiveMarket market;
  final String countryCode;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (!market.isAvailable) {
      return Text(l10n.deliveryNotStocked(countryCode));
    }
    // The source quotes delivery only for some methods and destinations. With
    // neither an estimate nor a shipping cost there is nothing to report, and
    // an observation time alone would look like an answer.
    if (_estimate(context) == null && market.shipping == null) {
      return Text(l10n.deliveryUnavailable(countryCode));
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_estimate(context) case final estimate?) Text(estimate),
        if (market.hasFreeShipping)
          Text(
            l10n.deliveryFreeShipping,
            style: TextStyle(color: context.semantics.success),
          )
        else if (market.shipping case final shipping?)
          LooktaCurrencyText(
            money: shipping,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        const SizedBox(height: 6),
        // The observation time lets the shopper judge how current this is
        // rather than assuming it was fetched this second.
        Text(
          l10n.observedAt(_observedAt(context)),
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  String? _estimate(BuildContext context) {
    final minimum = market.deliveryMinDays;
    final maximum = market.deliveryMaxDays;
    if (minimum == null) {
      return null;
    }
    if (maximum == null || maximum == minimum) {
      return context.l10n.deliveryEstimateSingle(minimum);
    }
    return context.l10n.deliveryEstimate(minimum, maximum);
  }

  String _observedAt(BuildContext context) => LatinDigits.dateTime(
    Localizations.localeOf(context).toString(),
    market.observedAt.toLocal(),
  );
}

/// Up to three current promotions or coupons for the selected country.
class ProductOffersModule extends ConsumerWidget {
  /// Creates the offers module for [productId].
  const ProductOffersModule({
    required this.productId,
    required this.countryCode,
    super.key,
  });

  /// Product being displayed.
  final String productId;

  /// Shipping country in effect.
  final String countryCode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final promotions = ref.watch(productPromotionsProvider(productId));
    return _MarketCard(
      title: l10n.offersTitle,
      icon: Icons.local_offer_outlined,
      child: promotions.when(
        loading: () => const LooktaSkeleton(height: 20, width: 180),
        error: (error, stackTrace) => _Unavailable(
          message: l10n.offersNone(countryCode),
          onRetry: () => ref.invalidate(productPromotionsProvider(productId)),
        ),
        data: (value) => switch (value) {
          // "Not published for this country" and "none right now" are
          // different facts, so they read differently.
          null => Text(l10n.offersNone(countryCode)),
          PromotionResult(isSupportedCountry: false) => Text(
            l10n.offersCountryUnsupported(countryCode),
          ),
          PromotionResult(offers: final offers) when offers.isEmpty => Text(
            l10n.offersNone(countryCode),
          ),
          PromotionResult(offers: final offers) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: offers
                .take(3)
                .map((offer) => _OfferRow(offer: offer))
                .toList(growable: false),
          ),
        },
      ),
    );
  }
}

class _OfferRow extends StatelessWidget {
  const _OfferRow({required this.offer});

  final PromotionOffer offer;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toString();
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            offer.title ?? offer.benefit,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          if (offer.code case final code?)
            LooktaOperationalText(l10n.offerCode(code)),
          if (offer.minimumPurchase case final minimum?)
            Text(
              l10n.offerMinimumSpend(minimum),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          if (offer.endsAt case final endsAt?)
            Text(
              l10n.offerEnds(LatinDigits.date(locale, endsAt.toLocal())),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
        ],
      ),
    );
  }
}

/// A factual price comparison against the curator's accepted snapshot.
class ProductPriceMovement extends ConsumerWidget {
  /// Creates the market-movement pill for [productId].
  const ProductPriceMovement({required this.productId, super.key});

  /// Product being displayed.
  final String productId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final market = ref.watch(liveMarketProvider(productId)).asData?.value;
    if (market == null || !market.hasMeaningfulPriceDrop) {
      return const SizedBox.shrink();
    }
    final locale = Localizations.localeOf(context).languageCode;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Color.alphaBlend(
          context.semantics.success.withValues(alpha: 0.12),
          Theme.of(context).colorScheme.surfaceContainerLow,
        ),
        border: Border.all(
          color: context.semantics.success.withValues(alpha: 0.4),
        ),
        borderRadius: BorderRadius.circular(context.shapes.medium),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.l10n.priceDropTitle,
            style: Theme.of(context).textTheme.labelLarge,
          ),
          Text(
            context.l10n.priceDropDetail(
              market.snapshotPrice!.format(locale),
              market.price!.format(locale),
            ),
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _MarketCard extends StatelessWidget {
  const _MarketCard({
    required this.title,
    required this.icon,
    required this.child,
  });

  final String title;
  final IconData icon;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLow,
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(context.shapes.medium),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Theme.of(context).colorScheme.onSurfaceVariant),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                const SizedBox(height: 6),
                child,
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Unavailable extends StatelessWidget {
  const _Unavailable({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(message),
        const SizedBox(height: 6),
        LooktaRetryButton(onPressed: onRetry),
      ],
    );
  }
}
