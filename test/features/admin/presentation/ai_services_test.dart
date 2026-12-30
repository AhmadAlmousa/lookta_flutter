import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/app/app_config.dart';
import 'package:lookta/app/theme/lookta_theme.dart';
import 'package:lookta/features/admin/application/admin_providers.dart';
import 'package:lookta/features/admin/data/admin_repository.dart';
import 'package:lookta/features/admin/domain/operations_models.dart';
import 'package:lookta/features/admin/presentation/admin_settings_page.dart';
import 'package:lookta/features/admin/presentation/ai_services_page.dart';
import 'package:lookta/features/operations/application/ai_provider.dart';
import 'package:lookta/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

const _grant = ProviderGrant(
  kind: 'aliexpress_ds',
  name: 'AliExpress Dropshipping',
  credentialKind: 'oauth',
  isConnected: true,
  account: 'operations@example.com',
);

const _service = ProviderGrant(
  kind: 'ai_translation',
  name: 'AI translation',
  credentialKind: 'api_key',
  isConnected: false,
);

/// Text assistance authenticates as the Firebase app now, so it has no key.
const _textService = ProviderGrant(
  kind: 'ai_text',
  name: 'AI text',
  credentialKind: 'api_key',
  isConnected: false,
);

void main() {
  testWidgets('a granted provider is not offered a key field', (tester) async {
    // The two are one function's rows but two different actions: pasting a
    // code into a key field would store a code as a credential.
    await tester.pumpWidget(const _Harness(child: AiServicesPage()));
    await tester.pumpAndSettle();

    expect(find.text('AI translation'), findsWidgets);
    expect(find.text('AliExpress Dropshipping'), findsNothing);
    expect(find.text('Authorization code'), findsNothing);
  });

  testWidgets('a key provider is not offered the connections card', (
    tester,
  ) async {
    await tester.pumpWidget(const _Harness(child: AdminSettingsPage()));
    await tester.pumpAndSettle();

    expect(find.text('AliExpress Dropshipping'), findsOneWidget);
    expect(find.text('AI translation'), findsNothing);
  });

  testWidgets('a blank key field keeps the stored key', (tester) async {
    final repository = _FakeRepository();
    await tester.pumpWidget(
      _Harness(repository: repository, child: const AiServicesPage()),
    );
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextField, 'Model'),
      'claude-opus-5',
    );
    await _save(tester);

    // A null key is the whole point: an administrator changing a model cannot
    // re-paste a secret they were never able to read.
    expect(repository.written?.apiKey, isNull);
    expect(repository.written?.modelName, 'claude-opus-5');
    expect(repository.written?.kind, 'ai_translation');
  });

  testWidgets('nothing stored means nothing to take back', (tester) async {
    await tester.pumpWidget(const _Harness(child: AiServicesPage()));
    await tester.pumpAndSettle();

    expect(find.text('Remove key'), findsNothing);
  });

  testWidgets('a stored key can be removed without pasting another', (
    tester,
  ) async {
    // The only way out of a typo: a stored key cannot be read back to check,
    // and replacing it needs a key that works.
    final repository = _FakeRepository();
    await tester.pumpWidget(
      _Harness(
        repository: repository,
        services: const <ProviderGrant>[
          ProviderGrant(
            kind: 'ai_translation',
            name: 'AI translation',
            credentialKind: 'api_key',
            isConnected: true,
          ),
        ],
        child: const AiServicesPage(),
      ),
    );
    await tester.pumpAndSettle();

    final remove = find.text('Remove key');
    await tester.ensureVisible(remove);
    await tester.pumpAndSettle();
    await tester.tap(remove);
    await tester.pumpAndSettle();

    expect(repository.cleared, 'ai_translation');
  });

  testWidgets('text assistance is not offered a key it no longer uses', (
    tester,
  ) async {
    // It reaches Gemini through the Firebase SDK, so the Firebase app is the
    // credential. Leaving the old card up would invite an administrator to
    // paste a key that nothing reads — which is how the provider field ended up
    // holding an endpoint URL.
    await tester.pumpWidget(
      const _Harness(
        services: <ProviderGrant>[_textService],
        child: AiServicesPage(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('AI text'), findsNothing);
    expect(find.text('API key'), findsNothing);
  });

  testWidgets('the editorial card says why it has no key field', (
    tester,
  ) async {
    // Every other card has one, so an absent field reads as a bug unless the
    // card says otherwise. It authenticates as the Firebase app.
    await tester.pumpWidget(const _Harness(child: AiServicesPage()));
    await tester.pumpAndSettle();

    expect(find.textContaining('no API key is required'), findsOneWidget);
  });

  testWidgets('the Test button always reports, never just spins', (
    tester,
  ) async {
    // The freeze this fixes: `_test` caught `AiException` alone, over a probe
    // with no timeout, so anything else left `_busy` true forever. In this
    // build Firebase is unconfigured, which is exactly such a case.
    await tester.pumpWidget(const _Harness(child: AiServicesPage()));
    await tester.pumpAndSettle();

    final test = find.widgetWithText(OutlinedButton, 'Test');
    await tester.ensureVisible(test);
    await tester.pumpAndSettle();
    await tester.tap(test);
    await tester.pumpAndSettle();

    // Something is said, and the button is usable again.
    expect(
      tester.widget<OutlinedButton>(test).onPressed,
      isNotNull,
      reason: 'the button stayed disabled, which is the freeze',
    );
    expect(find.textContaining('Firebase'), findsWidgets);
  });

  testWidgets('a provider card no longer asks for a fallback', (tester) async {
    // Two of the five fields on every card configured a retry that could only
    // succeed with a second vendor's key in the deployment environment.
    await tester.pumpWidget(const _Harness(child: AiServicesPage()));
    await tester.pumpAndSettle();

    expect(find.textContaining('Fallback'), findsNothing);
  });

  testWidgets('the model card offers the verified default', (tester) async {
    await tester.pumpWidget(const _Harness(child: AiServicesPage()));
    await tester.pumpAndSettle();

    expect(find.text('Editorial model'), findsOneWidget);
    expect(find.text(FirebaseAiRepository.defaultModelName), findsOneWidget);
    // Test before Save: the catalogue lists withdrawn models that fail only on
    // a real call, so saving one unverified is the trap this ordering avoids.
    expect(find.widgetWithText(OutlinedButton, 'Test'), findsOneWidget);
  });

  testWidgets('a pasted key is sent, and not left in the field', (
    tester,
  ) async {
    final repository = _FakeRepository();
    await tester.pumpWidget(
      _Harness(repository: repository, child: const AiServicesPage()),
    );
    await tester.pumpAndSettle();

    final keyField = find.widgetWithText(TextField, 'API key');
    await tester.enterText(keyField, '  sk-pasted  ');
    await _save(tester);

    expect(repository.written?.apiKey, 'sk-pasted');
    expect(tester.widget<TextField>(keyField).controller?.text, isEmpty);
  });
}

/// Scrolls the save control into the viewport before tapping it.
///
/// The card is taller than a test surface, so a bare tap lands on nothing.
Future<void> _save(WidgetTester tester) async {
  final save = find.widgetWithText(FilledButton, 'Save').last;
  await tester.ensureVisible(save);
  await tester.pumpAndSettle();
  await tester.tap(save);
  await tester.pumpAndSettle();
}

class _Harness extends StatelessWidget {
  const _Harness({required this.child, this.repository, this.services});

  final Widget child;
  final AdminRepository? repository;
  final List<ProviderGrant>? services;

  @override
  Widget build(BuildContext context) {
    return ProviderScope(
      overrides: [
        // The model card reads runtime config to decide whether there is a
        // backend to ask for the catalogue, so it has to be present here.
        appConfigProvider.overrideWithValue(
          const AppConfig(
            environmentName: 'test',
            siteUrl: 'https://example.invalid',
            supabaseUrl: '',
            supabasePublishableKey: '',
            enableFirebase: false,
          ),
        ),
        adminRepositoryProvider.overrideWithValue(repository),
        adminProviderGrantsProvider.overrideWith(
          (ref) => <ProviderGrant>[
            _grant,
            ...(services ?? const <ProviderGrant>[_service]),
          ],
        ),
        adminSettingsProvider.overrideWith(
          (ref) => const InterfaceSettings(
            supportedLanguages: ['ar', 'en'],
            defaultLanguage: 'ar',
            defaultTheme: 'system',
            savedSearchDigestHours: 24,
          ),
        ),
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

typedef _Written = ({String kind, String? apiKey, String? modelName});

class _FakeRepository implements AdminRepository {
  _Written? written;
  String? cleared;

  @override
  Future<void> clearProviderKey(String kind) async {
    cleared = kind;
  }

  @override
  Future<void> writeProviderKey({
    required String kind,
    String? apiKey,
    String? providerName,
    String? modelName,
    String? fallbackProviderName,
    String? fallbackModelName,
  }) async {
    written = (kind: kind, apiKey: apiKey, modelName: modelName);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName} is not faked');
}
