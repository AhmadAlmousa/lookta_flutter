import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/lookta_tokens.dart';
import '../../../core/transport/ai_contract.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/lookta_state_widgets.dart';
import '../../operations/application/ai_provider.dart';
import '../application/admin_providers.dart';
import '../domain/operations_models.dart';
import 'admin_widgets.dart';

/// Which model the assisted surfaces call, and which providers still hold a key.
///
/// Text assistance moved to Gemini through the Firebase AI Logic SDK, so it has
/// no key and no endpoint to configure — one model name is the whole setting.
/// Translation and image editing still authenticate with a pasted key, so their
/// cards remain below, unchanged.
class AiServicesPage extends ConsumerWidget {
  /// Creates the AI services surface.
  const AiServicesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final grants = ref.watch(adminProviderGrantsProvider);
    return AdminPage(
      title: context.l10n.navAiServices,
      description: context.l10n.aiServicesBody,
      onRefresh: () async {
        ref
          ..invalidate(adminProviderGrantsProvider)
          ..invalidate(aiModelCatalogueProvider)
          ..invalidate(aiTextModelProvider);
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _ModelCard(),
          AdminAsync<List<ProviderGrant>>(
            value: grants,
            onRetry: () => ref.invalidate(adminProviderGrantsProvider),
            builder: (context, value) {
              // `ai_text` is excluded: it no longer authenticates with a key, so
              // offering one would invite exactly the misconfiguration the model
              // card above replaces.
              final services = value
                  .where((grant) => grant.usesApiKey && grant.kind != 'ai_text')
                  .toList();
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final service in services)
                    _AiProviderCard(
                      key: ValueKey(service.kind),
                      service: service,
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

/// Picks the one Gemini model every assisted action uses.
class _ModelCard extends ConsumerStatefulWidget {
  const _ModelCard();

  @override
  ConsumerState<_ModelCard> createState() => _ModelCardState();
}

class _ModelCardState extends ConsumerState<_ModelCard> {
  String? _selected;
  var _busy = false;
  String? _notice;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final catalogue = ref.watch(aiModelCatalogueProvider);
    final saved = ref
        .watch(aiTextModelProvider)
        .maybeWhen(
          data: (value) => value,
          orElse: () => FirebaseAiRepository.defaultModelName,
        );
    final selected = _selected ?? saved;

    return AdminCard(
      title: l10n.aiModelCardTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Muted(l10n.aiModelBody),
          const SizedBox(height: 8),
          // Stated rather than left to be inferred from an absent field: this
          // card has no API key because it does not authenticate with one, and
          // an operator looking for the field they see on every other card
          // deserves to be told why it is missing.
          _Muted(l10n.aiModelNoKeyNote),
          const SizedBox(height: 16),
          switch (catalogue) {
            AsyncData(:final value) => _ModelDropdown(
              models: value,
              selected: selected,
              onChanged: _busy
                  ? null
                  : (value) => setState(() {
                      _selected = value;
                      _notice = null;
                    }),
            ),
            AsyncError() => LooktaInlineError(
              message: l10n.aiModelListFailed,
              onRetry: () => ref.invalidate(aiModelCatalogueProvider),
            ),
            _ => const LooktaSkeleton(height: 56),
          },
          const SizedBox(height: 10),
          _Muted(l10n.aiModelListNote),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              // Test sits before Save deliberately: a withdrawn model is offered
              // by the catalogue and only fails on a real call, so the order of
              // these two buttons is the whole point of having both.
              OutlinedButton.icon(
                onPressed: _busy ? null : () => _test(selected),
                icon: const Icon(Icons.bolt_outlined),
                label: Text(l10n.aiModelTest),
              ),
              FilledButton.tonalIcon(
                onPressed: _busy ? null : () => _save(selected),
                icon: const Icon(Icons.save_outlined),
                label: Text(l10n.save),
              ),
              TextButton.icon(
                onPressed: _busy
                    ? null
                    : () => ref.invalidate(aiModelCatalogueProvider),
                icon: const Icon(Icons.refresh),
                label: Text(l10n.aiModelReload),
              ),
            ],
          ),
          if (_notice case final notice?) ...[
            const SizedBox(height: 14),
            Text(notice, style: Theme.of(context).textTheme.bodyMedium),
          ],
        ],
      ),
    );
  }

  /// Runs the probe and always says what happened.
  ///
  /// This used to catch `AiException` alone, over a call with no timeout at
  /// all. Anything else — an unreachable network, App Check refusing the
  /// request, a reply that never arrives — escaped uncaught with `_busy` still
  /// true, and the button sat spinning forever. A test whose failure mode is
  /// silence is worse than no test, because the operator waits.
  Future<void> _test(String modelName) async {
    final passed = context.l10n.aiModelTestPassed;
    final unknown = context.l10n.aiModelTestFailed;
    setState(() {
      _busy = true;
      _notice = null;
    });
    String notice;
    try {
      await FirebaseAiRepository.probe(modelName);
      notice = passed;
    } on AiException catch (failure) {
      notice = failure.message;
    } catch (error) {
      notice = '$unknown $error';
    } finally {
      if (mounted) setState(() => _busy = false);
    }
    if (mounted) setState(() => _notice = notice);
  }

  Future<void> _save(String modelName) async {
    final repository = ref.read(aiModelRepositoryProvider);
    if (repository == null) return;
    setState(() => _busy = true);
    await runAdminAction(
      context,
      ref,
      () => repository.write(modelName),
      refresh: () => ref.invalidate(aiTextModelProvider),
      successMessage: context.l10n.aiModelSaved,
    );
    if (mounted) setState(() => _busy = false);
  }
}

class _ModelDropdown extends StatelessWidget {
  const _ModelDropdown({
    required this.models,
    required this.selected,
    required this.onChanged,
  });

  final List<GeminiModelOption> models;
  final String selected;
  final ValueChanged<String?>? onChanged;

  @override
  Widget build(BuildContext context) {
    // A stored model the catalogue no longer lists still has to appear, or the
    // dropdown would silently show a different model than the one in use.
    final names = models.map((model) => model.name).toSet();
    return DropdownButtonFormField<String>(
      initialValue: selected,
      isExpanded: true,
      decoration: InputDecoration(labelText: context.l10n.aiModelLabel),
      items: [
        if (!names.contains(selected))
          DropdownMenuItem(value: selected, child: Text(selected)),
        for (final model in models)
          DropdownMenuItem(
            value: model.name,
            child: Text(
              '${model.name} · ${model.displayName}',
              overflow: TextOverflow.ellipsis,
            ),
          ),
      ],
      onChanged: onChanged,
    );
  }
}

class _AiProviderCard extends ConsumerStatefulWidget {
  const _AiProviderCard({required this.service, super.key});

  final ProviderGrant service;

  @override
  ConsumerState<_AiProviderCard> createState() => _AiProviderCardState();
}

/// Provider names the Edge Functions will actually resolve.
///
/// The authority is `presetProviderNames` in
/// `supabase/functions/_shared/ai_text.ts`; Dart cannot import it, so this is
/// the second copy and the two must be changed together.
///
/// It is a picker rather than a text field because free text is what broke
/// this: `provider_name` is matched against `^[a-z][a-z0-9_]{0,30}$` and then
/// used to *select* a preset endpoint — an administrator may name a provider,
/// never an address. Both live rows held a pasted URL, so every image edit and
/// every text completion answered 503 with a message no curator ever saw.
const _providerNames = [
  'google',
  'openai',
  'anthropic',
  'groq',
  'openrouter',
  'together',
  'custom',
];

class _AiProviderCardState extends ConsumerState<_AiProviderCard> {
  late String? _name = _providerNames.contains(widget.service.name)
      ? widget.service.name
      : null;
  late final _model = TextEditingController(text: widget.service.modelName);
  final _key = TextEditingController();
  var _busy = false;

  @override
  void dispose() {
    _model.dispose();
    _key.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AdminCard(
      title: widget.service.name,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Muted(
            widget.service.isConnected
                ? l10n.aiProviderConfigured
                : l10n.aiProviderNotConfigured,
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: DropdownButtonFormField<String>(
              isExpanded: true,
              initialValue: _name,
              decoration: InputDecoration(
                labelText: l10n.aiProviderNameLabel,
                // A row seeded with a display label or a pasted URL selects
                // nothing, and saying so is the point: the card would
                // otherwise look configured while every call answered 503.
                helperText: _name == null ? l10n.aiProviderNameUnset : null,
              ),
              items: [
                for (final name in _providerNames)
                  DropdownMenuItem(value: name, child: Text(name)),
              ],
              onChanged: (value) => setState(() => _name = value),
            ),
          ),
          _Field(controller: _model, label: l10n.aiProviderModelLabel),
          TextField(
            controller: _key,
            obscureText: true,
            autocorrect: false,
            enableSuggestions: false,
            decoration: InputDecoration(
              labelText: l10n.aiProviderKeyLabel,
              helperText: l10n.aiProviderKeyHelp,
              helperMaxLines: 3,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton.tonalIcon(
                onPressed: _busy ? null : _save,
                icon: const Icon(Icons.save_outlined),
                label: Text(l10n.save),
              ),
              // Only when there is something to remove. A stored key cannot be
              // read back to check, so this is the only way out of a typo
              // that does not need another working key.
              if (widget.service.isConnected)
                TextButton.icon(
                  onPressed: _busy ? null : _clear,
                  icon: const Icon(Icons.key_off_outlined),
                  label: Text(l10n.aiProviderClear),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _save() async {
    final repository = ref.read(adminRepositoryProvider);
    if (repository == null) return;
    setState(() => _busy = true);
    await runAdminAction(
      context,
      ref,
      () => repository.writeProviderKey(
        kind: widget.service.kind,
        // An empty field means "keep the stored key", which is the only way to
        // change a model without re-pasting a secret nobody can read back.
        apiKey: _key.text.trim().isEmpty ? null : _key.text.trim(),
        // An unrecognised stored name is left exactly as it was rather than
        // blanked. Saving is still allowed with the picker unselected because
        // changing only the model is a legitimate edit, and the translation
        // route ignores the provider name altogether — but writing `''` over
        // whatever is there would turn a wrong name into a missing one.
        providerName: _name ?? widget.service.name,
        modelName: _model.text.trim(),
      ),
      refresh: () => ref.invalidate(adminProviderGrantsProvider),
      successMessage: context.l10n.aiProviderSaved,
    );
    if (mounted) {
      _key.clear();
      setState(() => _busy = false);
    }
  }

  Future<void> _clear() async {
    final repository = ref.read(adminRepositoryProvider);
    if (repository == null) return;
    setState(() => _busy = true);
    await runAdminAction(
      context,
      ref,
      () => repository.clearProviderKey(widget.service.kind),
      refresh: () => ref.invalidate(adminProviderGrantsProvider),
      successMessage: context.l10n.aiProviderCleared,
    );
    if (mounted) setState(() => _busy = false);
  }
}

class _Muted extends StatelessWidget {
  const _Muted(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: Theme.of(
        context,
      ).textTheme.bodySmall?.copyWith(color: context.lookta.mutedInk),
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({required this.controller, required this.label});

  final TextEditingController controller;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(labelText: label),
      ),
    );
  }
}
