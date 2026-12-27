import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/app/app_config.dart';
import 'package:lookta/app/theme/lookta_theme.dart';
import 'package:lookta/features/auth/application/auth_controller.dart';
import 'package:lookta/features/auth/domain/app_user.dart';
import 'package:lookta/features/engagement/application/engagement_providers.dart';
import 'package:lookta/features/engagement/domain/engagement_models.dart';
import 'package:lookta/features/engagement/presentation/saved_searches_page.dart';
import 'package:lookta/features/engagement/presentation/watchlists_page.dart';
import 'package:lookta/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

const _user = AppUser(id: 'user-1', email: 'shopper@lookta.test');

SavedSearch _search({bool isActive = true}) => SavedSearch(
  id: 's1',
  name: 'Warm lamps',
  query: 'lamp',
  filters: const <String, String>{},
  countryCode: 'SA',
  currencyCode: 'SAR',
  digestIntervalHours: 24,
  delivery: DeliveryMode.inApp,
  isActive: isActive,
  createdAt: DateTime(2026, 7, 27),
);

Watchlist _watchlist({bool isActive = true, DateTime? lastCheckedAt}) =>
    Watchlist(
      id: 'w1',
      name: 'Desk refresh',
      isActive: isActive,
      createdAt: DateTime(2026, 7, 27),
      lastCheckedAt: lastCheckedAt,
    );

void main() {
  group('Saved searches', () {
    testWidgets('a guest is asked to sign in, not offered a local save', (
      tester,
    ) async {
      await tester.pumpWidget(const _Harness(child: SavedSearchesPage()));
      await tester.pumpAndSettle();

      expect(find.text('Sign in to monitor products'), findsOneWidget);
    });

    testWidgets('an empty list explains where searches come from', (
      tester,
    ) async {
      await tester.pumpWidget(
        const _Harness(user: _user, child: SavedSearchesPage()),
      );
      await tester.pumpAndSettle();

      expect(find.text('No saved searches'), findsOneWidget);
    });

    testWidgets('a paused search states its status in words', (tester) async {
      await tester.pumpWidget(
        _Harness(
          user: _user,
          savedSearches: [_search(isActive: false)],
          child: const SavedSearchesPage(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Warm lamps'), findsOneWidget);
      expect(find.text('Paused'), findsOneWidget);
      expect(find.text('Resume'), findsOneWidget);
      expect(find.text('SA · SAR'), findsOneWidget);
    });
  });

  group('Watchlists', () {
    testWidgets('a guest is asked to sign in', (tester) async {
      await tester.pumpWidget(const _Harness(child: WatchlistsPage()));
      await tester.pumpAndSettle();

      expect(find.text('Sign in to monitor products'), findsOneWidget);
    });

    testWidgets('a list that has never been evaluated says so', (tester) async {
      await tester.pumpWidget(
        _Harness(
          user: _user,
          watchlists: [_watchlist()],
          child: const WatchlistsPage(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Desk refresh'), findsOneWidget);
      expect(
        find.text('The hourly check has not run for this list yet.'),
        findsOneWidget,
      );
      expect(
        find.text('Nothing is being watched in this list yet.'),
        findsOneWidget,
      );
    });

    testWidgets('deleting a list asks for confirmation first', (tester) async {
      await tester.pumpWidget(
        _Harness(
          user: _user,
          watchlists: [_watchlist()],
          child: const WatchlistsPage(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.delete_outline_rounded));
      await tester.pumpAndSettle();

      expect(find.byType(AlertDialog), findsOneWidget);
      expect(find.textContaining('Delete this list?'), findsOneWidget);
    });
  });
}

class _Harness extends StatelessWidget {
  const _Harness({
    required this.child,
    this.user,
    this.savedSearches = const <SavedSearch>[],
    this.watchlists = const <Watchlist>[],
  });

  final Widget child;
  final AppUser? user;
  final List<SavedSearch> savedSearches;
  final List<Watchlist> watchlists;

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
        authControllerProvider.overrideWith(() => _FakeAuthController(user)),
        savedSearchesProvider.overrideWith((ref) => savedSearches),
        watchlistsProvider.overrideWith((ref) => watchlists),
        watchlistItemsProvider.overrideWith(
          (ref) => const <String, List<WatchlistItem>>{},
        ),
        watchedProductsProvider.overrideWith(
          (ref) => const <String, WatchedProduct>{},
        ),
        watchlistAlertsProvider.overrideWith((ref) => const <WatchlistAlert>[]),
      ],
      child: MaterialApp(
        theme: LooktaTheme.light,
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: child,
      ),
    );
  }
}

class _FakeAuthController extends AuthController {
  _FakeAuthController(this.user);

  final AppUser? user;

  @override
  AppUser? build() => user;
}
