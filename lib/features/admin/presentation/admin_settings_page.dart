import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/domain/app_failure.dart';
import '../../../core/foundation/latin_digits.dart';
import '../../../l10n/l10n.dart';
import '../application/admin_providers.dart';
import '../domain/operations_models.dart';
import 'admin_widgets.dart';

/// Interface and localization settings, which are one row in `app_settings`.
class AdminSettingsPage extends ConsumerWidget {
  /// Creates the settings surface.
  const AdminSettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(adminSettingsProvider);
    return AdminPage(
      title: context.l10n.navSettings,
      description: context.l10n.settingsBody,
      onRefresh: () async => ref.invalidate(adminSettingsProvider),
      child: AdminAsync<InterfaceSettings>(
        value: settings,
        onRetry: () => ref.invalidate(adminSettingsProvider),
        builder: (context, value) => _SettingsForm(settings: value),
      ),
    );
  }
}

class _SettingsForm extends ConsumerStatefulWidget {
  const _SettingsForm({required this.settings});

  final InterfaceSettings settings;

  @override
  ConsumerState<_SettingsForm> createState() => _SettingsFormState();
}

class _SettingsFormState extends ConsumerState<_SettingsForm> {
  /// Languages the interface itself ships translations for.
  ///
  /// Adding a language the bundle has no strings for would leave an editor
  /// offering a field nobody can read, so the choices are the app's own.
  static const _offered = ['ar', 'en'];

  late InterfaceSettings _draft = widget.settings;
  var _busy = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AdminCard(
          title: context.l10n.settingsCoreTitle,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(context.l10n.settingsSupportedLanguages),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  for (final language in _offered)
                    FilterChip(
                      label: Text(language),
                      selected: _draft.supportedLanguages.contains(language),
                      onSelected: (selected) =>
                          _toggleLanguage(language, selected: selected),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                // The schema keeps stored translations when a language is
                // dropped; only the editors and preference lists change.
                context.l10n.settingsLanguageRemovalNote,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                isExpanded: true,
                initialValue:
                    _draft.supportedLanguages.contains(_draft.defaultLanguage)
                    ? _draft.defaultLanguage
                    : null,
                decoration: InputDecoration(
                  labelText: context.l10n.settingsDefaultLanguage,
                ),
                items: [
                  for (final language in _draft.supportedLanguages)
                    DropdownMenuItem(value: language, child: Text(language)),
                ],
                onChanged: (value) => setState(() {
                  if (value != null) {
                    _draft = _draft.copyWith(defaultLanguage: value);
                  }
                }),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                isExpanded: true,
                initialValue: _draft.defaultTheme,
                decoration: InputDecoration(
                  labelText: context.l10n.settingsDefaultTheme,
                ),
                items: [
                  for (final theme in InterfaceSettings.themes)
                    DropdownMenuItem(value: theme, child: Text(theme)),
                ],
                onChanged: (value) => setState(() {
                  if (value != null) {
                    _draft = _draft.copyWith(defaultTheme: value);
                  }
                }),
              ),
            ],
          ),
        ),
        AdminCard(
          title: context.l10n.settingsMonitoringTitle,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.l10n.settingsDigestHours(_draft.savedSearchDigestHours),
              ),
              Slider(
                value: _draft.savedSearchDigestHours.toDouble(),
                min: 1,
                max: 168,
                divisions: 167,
                label: '${_draft.savedSearchDigestHours}',
                onChanged: (value) => setState(() {
                  _draft = _draft.copyWith(
                    savedSearchDigestHours: value.round(),
                  );
                }),
              ),
            ],
          ),
        ),
        FilledButton.icon(
          onPressed: _busy || !_draft.isValid ? null : _save,
          icon: const Icon(Icons.save_outlined),
          label: Text(context.l10n.save),
        ),
        const _ProviderConnectionsCard(),
      ],
    );
  }

  void _toggleLanguage(String language, {required bool selected}) {
    setState(() {
      final languages = [..._draft.supportedLanguages];
      if (selected) {
        if (!languages.contains(language)) languages.add(language);
      } else {
        languages.remove(language);
      }
      _draft = _draft.copyWith(
        supportedLanguages: languages,
        // Dropping the default language would fail the row's own check, so the
        // default follows the remaining list rather than being left dangling.
        defaultLanguage: languages.contains(_draft.defaultLanguage)
            ? _draft.defaultLanguage
            : (languages.firstOrNull ?? 'ar'),
      );
    });
  }

  Future<void> _save() async {
    final repository = ref.read(adminRepositoryProvider);
    if (repository == null) return;
    setState(() => _busy = true);
    await runAdminAction(
      context,
      ref,
      () => repository.saveSettings(_draft),
      refresh: () => ref.invalidate(adminSettingsProvider),
      successMessage: context.l10n.settingsSaved,
    );
    if (mounted) setState(() => _busy = false);
  }
}

/// Whether each granted provider application is authorized, and how to
/// restore one.
///
/// This sits beside the interface settings rather than on a page of its own
/// because it is two facts and one action. What it never shows is a token:
/// `provider_grant_status` cannot return one, which is why reading state and
/// replacing it are two different calls. Key-configured providers come from
/// the same function but land on `/admin/ai`, because pasting a key is a
/// different action from exchanging a code.
class _ProviderConnectionsCard extends ConsumerWidget {
  const _ProviderConnectionsCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final grants = ref.watch(adminProviderGrantsProvider);
    return AdminCard(
      title: context.l10n.settingsProvidersTitle,
      child: AdminAsync<List<ProviderGrant>>(
        value: grants,
        onRetry: () => ref.invalidate(adminProviderGrantsProvider),
        builder: (context, value) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final grant in value.where((grant) => !grant.usesApiKey))
              _ProviderRow(grant: grant),
          ],
        ),
      ),
    );
  }
}

class _ProviderRow extends ConsumerStatefulWidget {
  const _ProviderRow({required this.grant});

  final ProviderGrant grant;

  @override
  ConsumerState<_ProviderRow> createState() => _ProviderRowState();
}

class _ProviderRowState extends ConsumerState<_ProviderRow> {
  final _code = TextEditingController();
  var _busy = false;
  var _readDeepLink = false;
  var _arrivedByLink = false;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  /// Fills the code field from an authorization redirect that reached the app.
  ///
  /// The redirect is registered as `https://<site>/auth/ali/callback`, which a
  /// verified App Link hands straight to Lookta, and answers to
  /// `lookta://auth/ali/callback` when the public origin cannot be reached at
  /// all. Either way the operator no longer copies a code out of an address
  /// bar — the step this used to depend on, at the moment the catalogue is
  /// already degraded.
  ///
  /// It stops at filling the field. Exchanging automatically would make
  /// *arriving at a URL* the whole of the consent: any page can send a browser
  /// to `lookta://auth/ali/callback?code=…`, and a code that came from
  /// somebody else's authorization would silently replace the one grant this
  /// deployment holds with their account. Pressing Connect is the part a
  /// stranger cannot do.
  /// Read through the router rather than `GoRouterState.of`, which throws
  /// where there is no enclosing route — this card is also mounted directly,
  /// and a settings page must not depend on how it was reached.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_readDeepLink) return;
    _readDeepLink = true;
    final code = GoRouter.maybeOf(
      context,
    )?.state.uri.queryParameters['ali_code'];
    if (code == null || code.trim().isEmpty) return;
    _code.text = code.trim();
    _arrivedByLink = true;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final grant = widget.grant;
    final muted = Theme.of(context).textTheme.bodySmall?.copyWith(
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(grant.name, style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 4),
          Text(_status(context), style: muted),
          const SizedBox(height: 12),
          TextField(
            controller: _code,
            decoration: InputDecoration(
              labelText: l10n.settingsProviderCodeLabel,
              helperText: _arrivedByLink
                  ? l10n.settingsProviderCodeFromLink
                  : l10n.settingsProviderCodeHelp,
              helperMaxLines: 3,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              // Before the code field is any use, somebody has to reach the
              // page that issues one — and nothing built that address, so it
              // was known out of band or not at all. A poor thing to depend on
              // for a step repeated under time pressure after a grant lapsed.
              OutlinedButton.icon(
                onPressed: _busy ? null : _openAuthorization,
                icon: const Icon(Icons.open_in_new_rounded),
                label: Text(l10n.settingsProviderOpenAuthorization),
              ),
              FilledButton.tonalIcon(
                onPressed: _busy ? null : _connect,
                icon: const Icon(Icons.link_outlined),
                label: Text(
                  grant.isConnected
                      ? l10n.settingsProviderReconnect
                      : l10n.settingsProviderConnect,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _status(BuildContext context) {
    final l10n = context.l10n;
    final grant = widget.grant;
    if (!grant.isConnected) return l10n.settingsProviderNotConnected;
    if (grant.needsReconnect) return l10n.settingsProviderExpired;

    final account = grant.account;
    final connected = account == null
        ? l10n.settingsProviderConnect
        : l10n.settingsProviderConnected(account);
    final expires = grant.refreshExpiresAt;
    if (expires == null) return connected;
    final locale = Localizations.localeOf(context).toString();
    final formatted = LatinDigits.dateTime(locale, expires);
    return '$connected · ${l10n.settingsProviderExpires(formatted)}';
  }

  /// Opens the provider's authorization page in the operator's own browser.
  Future<void> _openAuthorization() async {
    final repository = ref.read(adminRepositoryProvider);
    if (repository == null) return;
    setState(() => _busy = true);
    try {
      final url = await repository.providerAuthorizationUrl();
      final opened =
          url != null &&
          await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
      if (mounted && !opened) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.l10n.settingsProviderAuthorizationFailed),
          ),
        );
      }
    } on AppFailure catch (failure) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(failure.message)));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _connect() async {
    final repository = ref.read(adminRepositoryProvider);
    final code = _code.text.trim();
    if (repository == null || code.isEmpty) return;
    setState(() => _busy = true);
    await runAdminAction(
      context,
      ref,
      () => repository.connectProviderGrant(code),
      refresh: () => ref.invalidate(adminProviderGrantsProvider),
      successMessage: context.l10n.settingsProviderConnectedNow,
    );
    if (mounted) {
      _code.clear();
      setState(() => _busy = false);
    }
  }
}
