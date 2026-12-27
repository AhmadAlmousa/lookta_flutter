import 'dart:convert';

import 'package:checks/checks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/features/admin/domain/csv_export.dart';
import 'package:lookta/features/admin/domain/shop_analytics.dart';
import 'package:lookta/features/admin/presentation/csv_export_action.dart';
import 'package:lookta/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:share_plus_platform_interface/share_plus_platform_interface.dart';

void main() {
  group('CsvExportAction', () {
    testWidgets('renders an enabled export button when there is data', (
      tester,
    ) async {
      await tester.pumpWidget(
        const _Harness(
          header: ['Name', 'Orders'],
          rows: [
            ['Nadia', '3'],
          ],
        ),
      );

      expect(find.text('Export CSV'), findsOneWidget);
      final button = tester.widget<OutlinedButton>(find.byType(OutlinedButton));
      expect(button.onPressed, isNotNull);
    });

    testWidgets('refuses with a named reason when there is nothing to '
        'export', (tester) async {
      await tester.pumpWidget(
        const _Harness(header: ['Name', 'Orders'], rows: []),
      );

      final button = tester.widget<OutlinedButton>(find.byType(OutlinedButton));
      // Disabled rather than silently a no-op tap.
      expect(button.onPressed, isNull);
      // And the reason is named, not just a greyed-out control.
      expect(find.byTooltip('Nothing to export yet'), findsOneWidget);
    });

    testWidgets('a full encode of a real shop row survives to the shared '
        'file unchanged', (tester) async {
      final fake = _FakeSharePlatform();
      SharePlatform.instance = fake;
      addTearDown(() => SharePlatform.instance = _FakeSharePlatform());

      // A real ShopRow, parsed the same way the shop analytics screen
      // parses one — money as text, a null demand reading, and a title
      // that could pass for a spreadsheet formula if it were not guarded.
      final shop = ShopRow.fromRow(<String, Object?>{
        'shop_name': '=cmd|/c calc',
        'product_count': 3,
        'approved_count': 2,
        'added_in_window': 1,
        'drift_count': 0,
        'orders_30d': null,
        'products_with_orders': 0,
        'demand_reason': 'no_order_readings',
        'feedback_percent': 88.125,
        'feedback_reason': null,
        'lowest_price': const [
          {'currency_code': 'USD', 'amount': '6.920000'},
        ],
        'highest_price': const <Object?>[],
        'catalogue_value': const <Object?>[],
      });
      final price = MoneyColumns('Cheapest', [shop.lowestPrice]);

      await tester.pumpWidget(
        _Harness(
          header: ['Shop', 'Orders (30 days)', ...price.headers()],
          rows: [
            [
              sanitizeForSpreadsheet(shop.shopName),
              shop.orders30d?.toString() ?? '',
              ...price.valuesFor(shop.lowestPrice),
            ],
          ],
        ),
      );

      await tester.tap(find.byType(OutlinedButton));
      await tester.pumpAndSettle();

      expect(fake.lastParams, isNotNull);
      final file = fake.lastParams!.files!.single;
      final bytes = await file.readAsBytes();
      // The BOM Excel needs for the header row.
      check(bytes.take(3).toList()).deepEquals([0xEF, 0xBB, 0xBF]);
      final text = utf8.decode(bytes.skip(3).toList());
      check(text).equals(
        'Shop,Orders (30 days),Cheapest (USD)\r\n'
        "'=cmd|/c calc,,6.920000\r\n",
      );
      // The unmeasured order count is a blank cell, never a zero.
      check(text).not(.it()..contains(',0,'));
    });
  });
}

class _Harness extends StatelessWidget {
  const _Harness({required this.header, required this.rows});

  final List<String> header;
  final List<List<String>> rows;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: CsvExportAction(
          header: header,
          rows: rows,
          filename: 'lookta-shop-analytics-30d-2026-08-06.csv',
          shareSubject: 'Lookta shop analytics',
        ),
      ),
    );
  }
}

/// Captures the last share request instead of touching a real platform
/// channel, so the encode can be inspected without a device.
class _FakeSharePlatform extends SharePlatform with MockPlatformInterfaceMixin {
  ShareParams? lastParams;

  @override
  Future<ShareResult> share(ShareParams params) async {
    lastParams = params;
    return const ShareResult('ok', ShareResultStatus.success);
  }
}
