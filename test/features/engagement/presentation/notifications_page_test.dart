import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/app/app_config.dart';
import 'package:lookta/app/theme/lookta_theme.dart';
import 'package:lookta/features/auth/application/auth_controller.dart';
import 'package:lookta/features/auth/domain/app_user.dart';
import 'package:lookta/features/engagement/application/engagement_providers.dart';
import 'package:lookta/features/engagement/domain/engagement_models.dart';
import 'package:lookta/features/engagement/presentation/notification_bell.dart';
import 'package:lookta/features/engagement/presentation/notifications_page.dart';
import 'package:lookta/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

const _user = AppUser(id: 'user-1', email: 'shopper@lookta.test');

AppNotification _notification({String? internalPath, DateTime? readAt}) {
  return AppNotification(
    id: 'n1',
    kind: 'price_drop',
    title: 'Price drop',
    body: 'A watched product changed price.',
    createdAt: DateTime.now().subtract(const Duration(minutes: 5)),
    internalPath: internalPath,
    readAt: readAt,
  );
}

void main() {
  testWidgets('a guest is told monitoring belongs to an account', (
    tester,
  ) async {
    await tester.pumpWidget(const _Harness(child: NotificationsPage()));
    await tester.pumpAndSettle();

    expect(find.text('Sign in to monitor products'), findsOneWidget);
    expect(find.text('Price drop'), findsNothing);
  });

  testWidgets('an empty inbox explains what will appear there', (tester) async {
    await tester.pumpWidget(
      const _Harness(user: _user, child: NotificationsPage()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Nothing to read yet'), findsOneWidget);
  });

  testWidgets('a message without a destination stays readable', (tester) async {
    await tester.pumpWidget(
      _Harness(
        user: _user,
        notifications: [_notification()],
        child: const NotificationsPage(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Price drop'), findsOneWidget);
    await tester.tap(find.text('Price drop'));
    await tester.pumpAndSettle();

    expect(
      find.text('That destination is no longer available.'),
      findsOneWidget,
    );
    expect(find.text('Price drop'), findsOneWidget);
  });

  testWidgets('the bell is hidden for a guest', (tester) async {
    await tester.pumpWidget(const _Harness(child: NotificationBell()));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.notifications_none_rounded), findsNothing);
  });

  testWidgets('the bell states the unread count in words', (tester) async {
    await tester.pumpWidget(
      const _Harness(user: _user, unreadCount: 3, child: NotificationBell()),
    );
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.notifications_none_rounded), findsOneWidget);
    expect(find.bySemanticsLabel('3 unread notifications'), findsOneWidget);
  });
}

class _Harness extends StatelessWidget {
  const _Harness({
    required this.child,
    this.user,
    this.notifications = const <AppNotification>[],
    this.unreadCount = 0,
  });

  final Widget child;
  final AppUser? user;
  final List<AppNotification> notifications;
  final int unreadCount;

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
        notificationsProvider.overrideWith((ref) => notifications),
        unreadNotificationCountProvider.overrideWith((ref) => unreadCount),
      ],
      child: MaterialApp(
        theme: LooktaTheme.light,
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: child),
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
