import 'package:checks/checks.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/app/app_config.dart';
import 'package:lookta/app/theme/lookta_theme.dart';
import 'package:lookta/app/theme/lookta_tokens.dart';
import 'package:lookta/features/admin/application/admin_providers.dart';
import 'package:lookta/features/admin/data/admin_repository.dart';
import 'package:lookta/features/admin/domain/drift_models.dart';
import 'package:lookta/features/admin/presentation/admin_snapshots_page.dart';
import 'package:lookta/features/auth/application/auth_controller.dart';
import 'package:lookta/features/auth/domain/app_user.dart';
import 'package:lookta/l10n/generated/app_localizations.dart';

const _administrator = AppUser(id: 'admin-1', email: 'admin@lookta.test');

DriftedProduct _drifted({Map<String, Object?>? diff}) =>
    DriftedProduct.fromRow(<String, Object?>{
      'id': 'product-1',
      'slug': 'drifted-lamp',
      'title_ar': 'Drifted lamp',
      'price_currency': 'SAR',
      'ali_change_diff':
          diff ??
          <String, Object?>{
            'price_amount': <String, Object?>{'from': 129.0, 'to': 99.0},
            'positive_feedback_percent': <String, Object?>{
              'from': 96.5,
              'to': 94,
            },
            'orders_30d': <String, Object?>{'from': 320, 'to': 410},
            'syncedAt': '2026-08-03T09:00:00Z',
          },
      'product_media': const <Object?>[],
    });

void main() {
  group('Snapshot drift queue', () {
    testWidgets('renders each field as "was X → Y" in its own units', (
      tester,
    ) async {
      await tester.pumpWidget(
        _Harness(
          repository: _FakeAdminRepository(),
          drifted: <DriftedProduct>[_drifted()],
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Price: was 129.00 SAR → 99.00 SAR'), findsOneWidget);
      expect(find.text('Positive feedback: was 96.5% → 94%'), findsOneWidget);
      expect(find.text('Orders in 30 days: was 320 → 410'), findsOneWidget);
    });

    testWidgets('a price drop takes the price colour and a rise does not', (
      tester,
    ) async {
      await tester.pumpWidget(
        _Harness(
          repository: _FakeAdminRepository(),
          drifted: <DriftedProduct>[_drifted()],
        ),
      );
      await tester.pumpAndSettle();

      final priceColour = LooktaTheme.light
          .extension<LooktaSemanticColors>()!
          .success;
      final drop = tester.widget<Text>(
        find.text('Price: was 129.00 SAR → 99.00 SAR'),
      );
      final orders = tester.widget<Text>(
        find.text('Orders in 30 days: was 320 → 410'),
      );

      check(drop.style?.color).equals(priceColour);
      check(orders.style?.color).not((it) => it.equals(priceColour));
    });

    testWidgets('a price that rose is not coloured as a drop', (tester) async {
      await tester.pumpWidget(
        _Harness(
          repository: _FakeAdminRepository(),
          drifted: <DriftedProduct>[
            _drifted(
              diff: <String, Object?>{
                'price_amount': <String, Object?>{'from': 99.0, 'to': 129.0},
              },
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();

      final rise = tester.widget<Text>(
        find.text('Price: was 99.00 SAR → 129.00 SAR'),
      );
      check(rise.style?.color).not(
        (it) => it.equals(
          LooktaTheme.light.extension<LooktaSemanticColors>()!.success,
        ),
      );
    });

    testWidgets('a value the sync never recorded is named, not blanked', (
      tester,
    ) async {
      await tester.pumpWidget(
        _Harness(
          repository: _FakeAdminRepository(),
          drifted: <DriftedProduct>[
            _drifted(
              diff: <String, Object?>{
                'orders_30d': <String, Object?>{'from': null, 'to': 410},
              },
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('Orders in 30 days: was not recorded → 410'),
        findsOneWidget,
      );
    });

    testWidgets('Accept writes the three columns and clears the flag only', (
      tester,
    ) async {
      final repository = _FakeAdminRepository();
      await tester.pumpWidget(
        _Harness(repository: repository, drifted: <DriftedProduct>[_drifted()]),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Accept update'));
      await tester.pumpAndSettle();

      final accepted = repository.accepted.single;
      check(accepted.id).equals('product-1');
      check(accepted.acceptPatch).deepEquals(<String, Object?>{
        'price_amount': 99.0,
        'positive_feedback_percent': 94,
        'orders_30d': 410,
        'snapshot_has_drift': false,
        'ali_change_diff': null,
      });
      // The curator's edit-conflict token covers columns a curator writes.
      // None of these are, so bumping it would refuse their next save for a
      // change they never made.
      check(accepted.acceptPatch.keys).not((keys) {
        keys.contains('editor_revision');
      });
      check(repository.dismissed).isEmpty();
    });

    testWidgets('Dismiss clears the flag without copying any value', (
      tester,
    ) async {
      final repository = _FakeAdminRepository();
      await tester.pumpWidget(
        _Harness(repository: repository, drifted: <DriftedProduct>[_drifted()]),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Dismiss'));
      await tester.pumpAndSettle();

      check(repository.dismissed).deepEquals(<String>['product-1']);
      check(repository.accepted).isEmpty();
      check(DriftedProduct.dismissPatch).deepEquals(<String, Object?>{
        'snapshot_has_drift': false,
        'ali_change_diff': null,
      });
    });

    testWidgets('an empty queue says why it is empty', (tester) async {
      await tester.pumpWidget(
        _Harness(
          repository: _FakeAdminRepository(),
          drifted: const <DriftedProduct>[],
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Nothing has drifted'), findsOneWidget);
      expect(
        find.text('Drift appears here after the next catalogue sync.'),
        findsOneWidget,
      );
    });
  });
}

class _Harness extends StatelessWidget {
  const _Harness({required this.repository, required this.drifted});

  final AdminRepository repository;
  final List<DriftedProduct> drifted;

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
        adminRepositoryProvider.overrideWithValue(repository),
        driftedProductsProvider.overrideWith((ref) => drifted),
      ],
      child: MaterialApp(
        locale: const Locale('en'),
        theme: LooktaTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(body: AdminSnapshotsPage()),
      ),
    );
  }
}

class _FakeAuthController extends AuthController {
  @override
  AppUser? build() => _administrator;
}

class _FakeAdminRepository implements AdminRepository {
  final List<DriftedProduct> accepted = <DriftedProduct>[];
  final List<String> dismissed = <String>[];

  @override
  Future<void> acceptDrift(DriftedProduct product) async {
    accepted.add(product);
  }

  @override
  Future<void> dismissDrift(String productId) async {
    dismissed.add(productId);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName} is not faked');
}
