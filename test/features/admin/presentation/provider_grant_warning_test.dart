import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/app/theme/lookta_theme.dart';
import 'package:lookta/features/admin/application/admin_providers.dart';
import 'package:lookta/features/admin/domain/admin_models.dart';
import 'package:lookta/features/admin/domain/operations_models.dart';
import 'package:lookta/features/admin/presentation/admin_dashboard.dart';
import 'package:lookta/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

ProviderGrant _grant({required Duration until}) => ProviderGrant(
  kind: 'aliexpress_ds',
  name: 'AliExpress Dropshipping',
  isConnected: true,
  account: 'operations@example.com',
  refreshExpiresAt: DateTime.now().add(until),
);

void main() {
  group('ProviderGrant', () {
    test('an expired grant is distinguished from a dying one', () {
      expect(_grant(until: const Duration(hours: -1)).needsReconnect, isTrue);
      expect(_grant(until: const Duration(hours: 3)).needsReconnect, isFalse);
      expect(_grant(until: const Duration(hours: 3)).isExpiringSoon, isTrue);
      expect(_grant(until: const Duration(days: 30)).isExpiringSoon, isFalse);
    });
  });

  group('the console home', () {
    testWidgets('names a dead connection above everything else', (
      tester,
    ) async {
      // The July lapse was not a missing alarm — one notification was written
      // on schedule and was the only row in the table. It was that nothing
      // said so on the screen an administrator opens.
      await tester.pumpWidget(
        _Harness(grant: _grant(until: const Duration(hours: -6))),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('AliExpress Dropshipping is disconnected'),
        findsOneWidget,
      );
      expect(
        find.textContaining('Shipping cost, delivery window'),
        findsOneWidget,
      );
    });

    testWidgets('counts down before the connection dies', (tester) async {
      await tester.pumpWidget(
        _Harness(grant: _grant(until: const Duration(hours: 5))),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('disconnects in 4 hours'), findsOneWidget);
    });

    testWidgets('a healthy connection says nothing at all', (tester) async {
      await tester.pumpWidget(
        _Harness(grant: _grant(until: const Duration(days: 200))),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('disconnect'), findsNothing);
    });
  });
}

class _Harness extends StatelessWidget {
  const _Harness({required this.grant});

  final ProviderGrant grant;

  @override
  Widget build(BuildContext context) {
    return ProviderScope(
      overrides: [
        adminProviderGrantsProvider.overrideWith((ref) => [grant]),
        adminOverviewProvider.overrideWith(
          (ref) => AdminOverview.fromJson(const <String, Object?>{}),
        ),
        reviewQueueProvider.overrideWith((ref) => const <AdminProduct>[]),
      ],
      child: MaterialApp(
        theme: LooktaTheme.light,
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        // The real console supplies this from `RoleWorkspacePage`; the
        // dashboard's own ink needs a Material ancestor either way.
        home: const MediaQuery(
          data: MediaQueryData(disableAnimations: true),
          child: Scaffold(body: AdminDashboard()),
        ),
      ),
    );
  }
}
