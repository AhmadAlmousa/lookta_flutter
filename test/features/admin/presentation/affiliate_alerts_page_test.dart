import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/app/app_config.dart';
import 'package:lookta/app/theme/lookta_theme.dart';
import 'package:lookta/features/admin/application/admin_providers.dart';
import 'package:lookta/features/admin/data/admin_repository.dart';
import 'package:lookta/features/admin/domain/drift_models.dart';
import 'package:lookta/features/admin/presentation/affiliate_alerts_page.dart';
import 'package:lookta/features/auth/application/auth_controller.dart';
import 'package:lookta/features/auth/domain/app_user.dart';
import 'package:lookta/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

const _administrator = AppUser(id: 'admin-1', email: 'admin@lookta.test');

AffiliateAlert _alert({
  required String id,
  required String type,
  required String title,
  Object? before,
  Object? after,
}) => AffiliateAlert.fromRow(<String, Object?>{
  'id': id,
  'product_id': 'product-1',
  'alert_type': type,
  'before_value': before,
  'after_value': after,
  'observed_at': '2026-08-03T09:00:00Z',
  'acknowledged_at': null,
  'products': <String, Object?>{'title_ar': title, 'slug': 'drifted-lamp'},
});

void main() {
  group('Affiliate alerts', () {
    testWidgets('the explanatory line names what raises an alert', (
      tester,
    ) async {
      await tester.pumpWidget(const _Harness(alerts: <AffiliateAlert>[]));
      await tester.pumpAndSettle();

      expect(
        find.text(
          'Material price changes (5%), commission drops (1pp), promotion '
          'expiry, and confirmed availability changes.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('each of the four types renders with its own label', (
      tester,
    ) async {
      await tester.pumpWidget(
        _Harness(
          alerts: <AffiliateAlert>[
            _alert(id: 'a', type: 'price', title: 'Lamp'),
            _alert(id: 'b', type: 'commission', title: 'Kettle'),
            _alert(id: 'c', type: 'promotion_expiry', title: 'Mug'),
            _alert(id: 'd', type: 'availability', title: 'Rug'),
          ],
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Price'), findsOneWidget);
      expect(find.text('Commission'), findsOneWidget);
      expect(find.text('Promotion expiry'), findsOneWidget);
      expect(find.text('Availability'), findsOneWidget);
      for (final title in ['Lamp', 'Kettle', 'Mug', 'Rug']) {
        expect(find.text(title), findsOneWidget);
      }
    });

    testWidgets('a recorded payload is rendered as the sync wrote it', (
      tester,
    ) async {
      await tester.pumpWidget(
        _Harness(
          alerts: <AffiliateAlert>[
            _alert(
              id: 'a',
              type: 'price',
              title: 'Lamp',
              before: <String, Object?>{'price_amount': 129.0},
              after: <String, Object?>{'price_amount': 99.0},
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('was price_amount: 129.0 → price_amount: 99.0'),
        findsOneWidget,
      );
    });

    testWidgets('a null payload says so instead of rendering blank', (
      tester,
    ) async {
      await tester.pumpWidget(
        _Harness(
          alerts: <AffiliateAlert>[
            _alert(id: 'a', type: 'availability', title: 'Lamp'),
          ],
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('was not recorded → not recorded'), findsOneWidget);
    });

    testWidgets('an empty feed says why it is empty', (tester) async {
      await tester.pumpWidget(const _Harness(alerts: <AffiliateAlert>[]));
      await tester.pumpAndSettle();

      expect(find.text('No alerts yet'), findsOneWidget);
      expect(
        find.text('Alerts appear here after the next catalogue sync.'),
        findsOneWidget,
      );
    });
  });
}

class _Harness extends StatelessWidget {
  const _Harness({required this.alerts});

  final List<AffiliateAlert> alerts;

  @override
  Widget build(BuildContext context) {
    return ProviderScope(
      overrides: [
        appConfigProvider.overrideWithValue(
          const AppConfig(
            environmentName: 'test',
            siteUrl: 'https://lookta.test',
            supabaseUrl: '',
            supabasePublishableKey: '',
            enableFirebase: false,
          ),
        ),
        authControllerProvider.overrideWith(_FakeAuthController.new),
        adminRepositoryProvider.overrideWithValue(_FakeAdminRepository()),
        affiliateAlertsProvider.overrideWith((ref) => alerts),
      ],
      child: MaterialApp(
        locale: const Locale('en'),
        theme: LooktaTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(body: AffiliateAlertsPage()),
      ),
    );
  }
}

class _FakeAuthController extends AuthController {
  @override
  AppUser? build() => _administrator;
}

class _FakeAdminRepository implements AdminRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName} is not faked');
}
