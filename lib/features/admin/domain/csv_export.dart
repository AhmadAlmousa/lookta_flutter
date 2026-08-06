/// A pure, dependency-free RFC 4180 CSV encoder for the admin analytics
/// export.
///
/// Nothing here touches Flutter, l10n, or the network: callers assemble a
/// header row and data rows out of already-formatted, already-localized
/// text, and this library's only job is turning that into bytes a
/// spreadsheet opens correctly.
///
/// Three rules the rest of the admin surfaces already live by carry over
/// here rather than being reinvented:
///
/// Money stays text. [CurrencyAmount.amount] is written through unchanged —
/// never parsed through a [double] — so the cent a `numeric(16, 2)` column
/// stored is the cent the spreadsheet shows.
///
/// A null is not a zero. Callers pass an empty string for an unmeasured
/// figure, never `'0'`; this library does not invent a default for missing
/// cells.
///
/// Currency is never summed across rows. [MoneyColumns] emits one column per
/// currency code that actually appears in the data, so two currencies are
/// two columns rather than one added-together number.
library;

import 'dart:convert';

import 'earnings_models.dart';

/// An RFC 4180 CSV document built from rows of plain text cells.
class CsvDocument {
  /// Creates a document from [rows]. The first row is conventionally the
  /// header, but this type does not enforce that.
  const CsvDocument(this.rows);

  /// Every row, header included, in write order.
  final List<List<String>> rows;

  /// Encodes the document as UTF-8 bytes with a leading byte-order mark.
  ///
  /// The mark exists for Excel: without it, a CSV with Arabic header text
  /// opens as mis-decoded bytes instead of as UTF-8. Rows join with `\r\n`,
  /// which is what RFC 4180 specifies and what every spreadsheet expects,
  /// rather than the bare `\n` Dart string literals default to.
  List<int> toBytes() {
    final buffer = StringBuffer();
    for (final row in rows) {
      buffer
        ..writeAll(row.map(_encodeField), ',')
        ..write('\r\n');
    }
    return <int>[..._utf8Bom, ...utf8.encode(buffer.toString())];
  }

  static const List<int> _utf8Bom = [0xEF, 0xBB, 0xBF];

  /// Quotes one field only when RFC 4180 requires it, doubling inner quotes.
  static String _encodeField(String value) {
    final needsQuoting =
        value.contains('"') ||
        value.contains(',') ||
        value.contains('\n') ||
        value.contains('\r');
    if (!needsQuoting) return value;
    return '"${value.replaceAll('"', '""')}"';
  }
}

/// Characters that a spreadsheet reads as the start of a formula.
const _formulaPrefixes = {'=', '+', '-', '@', '\t', '\r'};

/// Neutralizes a spreadsheet formula-injection prefix in user-authored text.
///
/// Catalogue titles and shop names are user- or provider-authored text that
/// lands directly in a cell someone opens in Excel or Sheets. A value
/// beginning with `=`, `+`, `-`, `@`, a tab, or a carriage return is read by
/// the spreadsheet as the start of a formula rather than as text, so this
/// prefixes a single quote to force it back to being a literal — the
/// standard mitigation for CSV injection.
///
/// Only applied to free text. Numbers, counts, and money strings are never
/// run through this: a negative money amount legitimately starts with `-`,
/// and altering it would corrupt the very figure the export exists to carry
/// unchanged.
String sanitizeForSpreadsheet(String value) {
  if (value.isEmpty) return value;
  return _formulaPrefixes.contains(value[0]) ? "'$value" : value;
}

/// Builds one CSV column per currency a money field actually uses.
///
/// A single field such as "lowest price" can carry more than one
/// [CurrencyAmount] across the rows being exported — one shop's cheapest
/// item settles in USD, another's in EUR. Collapsing that into one column
/// would force a choice between dropping a currency and adding two amounts
/// that do not share a unit, so this instead scans every row up front,
/// finds every distinct currency code, and gives each its own column.
class MoneyColumns {
  /// Scans [rows] — one list of [CurrencyAmount] per exported row — for
  /// every currency code that appears, so [headers] and [valuesFor] agree
  /// on a fixed column set.
  MoneyColumns(this.label, List<List<CurrencyAmount>> rows)
    : currencyCodes = _distinctCodes(rows);

  /// The column's base label, before the currency code is appended.
  final String label;

  /// Every currency code seen across the scanned rows, sorted for a stable
  /// column order.
  final List<String> currencyCodes;

  static List<String> _distinctCodes(List<List<CurrencyAmount>> rows) {
    final codes = <String>{};
    for (final amounts in rows) {
      for (final amount in amounts) {
        codes.add(amount.currencyCode.isEmpty ? '?' : amount.currencyCode);
      }
    }
    return codes.toList()..sort();
  }

  /// One header per currency column, e.g. `Cheapest (USD)`. Falls back to
  /// the bare [label] when no row ever carried an amount, so the column
  /// still appears rather than vanishing along with data nobody measured.
  List<String> headers() => currencyCodes.isEmpty
      ? [label]
      : [for (final code in currencyCodes) '$label ($code)'];

  /// One value per currency column for one row's [amounts].
  ///
  /// Empty, never `'0'`, for a currency this row did not carry an amount
  /// in — that absence is the row's own, not a measurement of zero.
  List<String> valuesFor(List<CurrencyAmount> amounts) {
    if (currencyCodes.isEmpty) return const [''];
    final byCode = <String, String>{
      for (final amount in amounts)
        (amount.currencyCode.isEmpty ? '?' : amount.currencyCode):
            amount.amount,
    };
    return [for (final code in currencyCodes) byCode[code] ?? ''];
  }
}

/// Builds the export file name Excel and every other spreadsheet expects:
/// the app, the surface, the reporting window, and the day it was pulled —
/// e.g. `lookta-shop-analytics-30d-2026-08-06.csv`.
String csvExportFilename({
  required String surface,
  required int windowDays,
  required DateTime exportedAt,
}) {
  final year = exportedAt.year.toString().padLeft(4, '0');
  final month = exportedAt.month.toString().padLeft(2, '0');
  final day = exportedAt.day.toString().padLeft(2, '0');
  return 'lookta-$surface-${windowDays}d-$year-$month-$day.csv';
}
