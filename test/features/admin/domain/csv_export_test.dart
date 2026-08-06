import 'dart:convert';

import 'package:checks/checks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/features/admin/domain/csv_export.dart';
import 'package:lookta/features/admin/domain/earnings_models.dart';

void main() {
  group('CsvDocument', () {
    test('joins rows with CRLF and leaves plain fields untouched', () {
      final document = CsvDocument(const [
        ['Name', 'Orders'],
        ['Nadia', '3'],
      ]);

      final text = utf8.decode(document.toBytes().skip(3).toList());

      check(text).equals('Name,Orders\r\nNadia,3\r\n');
    });

    test('quotes a field containing a comma', () {
      final document = CsvDocument(const [
        ['a,b'],
      ]);

      final text = utf8.decode(document.toBytes().skip(3).toList());

      check(text).equals('"a,b"\r\n');
    });

    test('quotes a field containing a newline', () {
      final document = CsvDocument(const [
        ['line one\nline two'],
      ]);

      final text = utf8.decode(document.toBytes().skip(3).toList());

      check(text).equals('"line one\nline two"\r\n');
    });

    test('quotes a field containing a carriage return', () {
      final document = CsvDocument(const [
        ['a\rb'],
      ]);

      final text = utf8.decode(document.toBytes().skip(3).toList());

      check(text).equals('"a\rb"\r\n');
    });

    test('quotes a field containing a quote and doubles it', () {
      final document = CsvDocument(const [
        ['She said "hi"'],
      ]);

      final text = utf8.decode(document.toBytes().skip(3).toList());

      check(text).equals('"She said ""hi"""\r\n');
    });

    test('leading bytes are the UTF-8 byte-order mark', () {
      final document = CsvDocument(const [
        ['عربي'],
      ]);

      final bytes = document.toBytes();

      check(bytes.take(3).toList()).deepEquals([0xEF, 0xBB, 0xBF]);
      // And the rest decodes as the original Arabic text, unmangled — the
      // whole reason the mark is there.
      check(utf8.decode(bytes.skip(3).toList())).equals('عربي\r\n');
    });

    test('a value with no special characters is never quoted', () {
      final document = CsvDocument(const [
        ['plain value'],
      ]);

      final text = utf8.decode(document.toBytes().skip(3).toList());

      check(text).equals('plain value\r\n');
    });
  });

  group('sanitizeForSpreadsheet', () {
    for (final prefix in ['=', '+', '-', '@', '\t', '\r']) {
      test('neutralizes a value starting with "$prefix"', () {
        final result = sanitizeForSpreadsheet('${prefix}cmd|calc');

        check(result).equals("'${prefix}cmd|calc");
      });
    }

    test('leaves ordinary text unchanged', () {
      check(sanitizeForSpreadsheet('Luxus Store')).equals('Luxus Store');
    });

    test('leaves an empty string unchanged', () {
      check(sanitizeForSpreadsheet('')).equals('');
    });

    test('only inspects the first character', () {
      // A title that merely contains an equals sign mid-string is not a
      // formula and must not be rewritten.
      check(sanitizeForSpreadsheet('A = B')).equals('A = B');
    });
  });

  group('MoneyColumns', () {
    test('one currency yields one header and one value column', () {
      final columns = MoneyColumns('Cheapest', [
        [const CurrencyAmount(currencyCode: 'USD', amount: '6.92')],
      ]);

      check(columns.headers()).deepEquals(['Cheapest (USD)']);
      check(
        columns.valuesFor(const [
          CurrencyAmount(currencyCode: 'USD', amount: '6.92'),
        ]),
      ).deepEquals(['6.92']);
    });

    test('two currencies across rows become two separate columns, never '
        'summed', () {
      final rows = [
        [const CurrencyAmount(currencyCode: 'USD', amount: '10.00')],
        [const CurrencyAmount(currencyCode: 'SAR', amount: '37.50')],
      ];
      final columns = MoneyColumns('Value', rows);

      check(columns.headers()).deepEquals(['Value (SAR)', 'Value (USD)']);
      check(columns.valuesFor(rows[0])).deepEquals(['', '10.00']);
      check(columns.valuesFor(rows[1])).deepEquals(['37.50', '']);
      // Nowhere does '47.50' or any other sum appear.
      check(columns.valuesFor(rows[0]).join()).not((it) => it.contains('47.5'));
    });

    test('a row missing a currency the field uses elsewhere is empty, '
        'never zero', () {
      final rows = [
        [const CurrencyAmount(currencyCode: 'USD', amount: '10.00')],
        const <CurrencyAmount>[],
      ];
      final columns = MoneyColumns('Value', rows);

      check(columns.valuesFor(rows[1])).deepEquals(['']);
      check(columns.valuesFor(rows[1])).not((it) => it.deepEquals(['0']));
    });

    test('no row ever carrying an amount still produces one bare column', () {
      final columns = MoneyColumns('Value', const [[], []]);

      check(columns.headers()).deepEquals(['Value']);
      check(columns.valuesFor(const [])).deepEquals(['']);
    });

    test('money strings survive unchanged, never parsed through a double', () {
      const precise = CurrencyAmount(
        currencyCode: 'USD',
        amount: '19.900000001',
      );
      final columns = MoneyColumns('Price', [
        [precise],
      ]);

      check(columns.valuesFor([precise])).deepEquals(['19.900000001']);
    });
  });

  group('csvExportFilename', () {
    test('composes surface, window, and date as specified', () {
      final name = csvExportFilename(
        surface: 'shop-analytics',
        windowDays: 30,
        exportedAt: DateTime(2026, 8, 6),
      );

      check(name).equals('lookta-shop-analytics-30d-2026-08-06.csv');
    });

    test('pads a single-digit month and day', () {
      final name = csvExportFilename(
        surface: 'product-history',
        windowDays: 7,
        exportedAt: DateTime(2026, 1, 2),
      );

      check(name).equals('lookta-product-history-7d-2026-01-02.csv');
    });
  });
}
