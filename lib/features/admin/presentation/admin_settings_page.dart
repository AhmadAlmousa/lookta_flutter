import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/lookta_tokens.dart';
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
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: context.lookta.mutedInk),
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
