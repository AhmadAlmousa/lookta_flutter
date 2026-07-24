import '../domain/curator_rating.dart';
import 'contract_validation.dart';

/// Schema-aligned localized product returned by a public catalog RPC.
final class PublicProduct {
  /// Creates a validated public product.
  const PublicProduct({
    required this.id,
    required this.slug,
    required this.title,
    required this.description,
    required this.priceAmount,
    required this.priceCurrency,
    required this.positiveFeedbackPercent,
    required this.thirtyDayOrders,
    required this.curatorRating,
  });

  /// Parses a public product while permitting RPC-specific extension fields.
  factory PublicProduct.fromJson(Object? value) {
    const requiredFields = <String>{
      'id',
      'slug',
      'title',
      'description',
      'positive_feedback_percent',
      'orders_30d',
    };
    final json = ContractValidation.object(value, 'public product');
    ContractValidation.requireFields(json, requiredFields, 'public product');
    final slug = ContractValidation.requiredNonEmptyString(json, 'slug');
    if (!_slugPattern.hasMatch(slug)) {
      throw FormatException('Expected "slug" to use canonical slug syntax.');
    }
    final currency = ContractValidation.nullableString(json, 'price_currency');
    if (currency case final value?) {
      ContractValidation.currencyCode(value, 'price_currency');
    }
    final rating = ContractValidation.nullableNumber(
      json,
      'curator_rating',
      minimum: 0,
      maximum: 5,
    );
    return PublicProduct(
      id: ContractValidation.requiredUuid(json, 'id'),
      slug: slug,
      title: ContractValidation.requiredNonEmptyString(json, 'title'),
      description: ContractValidation.requiredString(json, 'description'),
      priceAmount: ContractValidation.nullableNumber(
        json,
        'price_amount',
        minimum: 0,
      ),
      priceCurrency: currency,
      positiveFeedbackPercent: ContractValidation.nullableNumber(
        json,
        'positive_feedback_percent',
        minimum: 0,
        maximum: 100,
      ),
      thirtyDayOrders: ContractValidation.nullableNonNegativeInteger(
        json,
        'orders_30d',
      ),
      curatorRating: rating == null ? null : CuratorRating(rating),
    );
  }

  /// Stable product identity.
  final String id;

  /// Canonical product slug.
  final String slug;

  /// Localized product title.
  final String title;

  /// Localized editorial description.
  final String description;

  /// Current source amount, when the catalog has one.
  final double? priceAmount;

  /// ISO display currency, when the catalog has one.
  final String? priceCurrency;

  /// Source positive-feedback percentage, kept distinct from ratings.
  final double? positiveFeedbackPercent;

  /// Source recent-order volume, when available.
  final int? thirtyDayOrders;

  /// Lookta's editorial Curator rating on the zero-to-five scale.
  final CuratorRating? curatorRating;

  static final RegExp _slugPattern = RegExp(r'^[a-z0-9]+(?:-[a-z0-9]+)*$');
}
