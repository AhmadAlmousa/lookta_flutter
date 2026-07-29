import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/lookta_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/lookta_state_widgets.dart';
import '../application/admin_providers.dart';
import '../domain/operations_models.dart';
import 'admin_widgets.dart';

/// Which provider and model each assisted surface calls, and on whose key.
///
/// Reads the same `provider_grant_status` the connections card does and shows
/// the other half of it: the providers configured with a pasted key rather
/// than a granted authorization. Neither surface can display a credential —
/// the function that reports them cannot return one.
class AiServicesPage extends ConsumerWidget {
  /// Creates the AI services surface.
  const AiServicesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final grants = ref.watch(adminProviderGrantsProvider);
    return AdminPage(
      title: context.l10n.navAiServices,
      description: context.l10n.aiServicesBody,
      onRefresh: () async => ref.invalidate(adminProviderGrantsProvider),
      child: AdminAsync<List<ProviderGrant>>(
        value: grants,
        onRetry: () => ref.invalidate(adminProviderGrantsProvider),
        builder: (context, value) {
          final services = value.where((grant) => grant.usesApiKey).toList();
          if (services.isEmpty) {
            return LooktaEmptyState(
              icon: Icons.auto_awesome_outlined,
              title: context.l10n.navAiServices,
              body: context.l10n.aiServicesBody,
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final service in services)
                _AiProviderCard(key: ValueKey(service.kind), service: service),
            ],
          );
        },
      ),
    );
  }
}

class _AiProviderCard extends ConsumerStatefulWidget {
  const _AiProviderCard({required this.service, super.key});

  final ProviderGrant service;

  @override
  ConsumerState<_AiProviderCard> createState() => _AiProviderCardState();
}

class _AiProviderCardState extends ConsumerState<_AiProviderCard> {
  late final _name = TextEditingController(text: widget.service.name);
  late final _model = TextEditingController(text: widget.service.modelName);
  late final _fallbackName = TextEditingController(
    text: widget.service.fallbackProviderName,
  );
  late final _fallbackModel = TextEditingController(
    text: widget.service.fallbackModelName,
  );
  final _key = TextEditingController();
  var _busy = false;

  @override
  void dispose() {
    _name.dispose();
    _model.dispose();
    _fallbackName.dispose();
    _fallbackModel.dispose();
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
          Text(
            widget.service.isConnected
                ? l10n.aiProviderConfigured
                : l10n.aiProviderNotConfigured,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: context.lookta.mutedInk),
          ),
          const SizedBox(height: 16),
          _Field(controller: _name, label: l10n.aiProviderNameLabel),
          _Field(controller: _model, label: l10n.aiProviderModelLabel),
          _Field(
            controller: _fallbackName,
            label: l10n.aiProviderFallbackNameLabel,
          ),
          _Field(
            controller: _fallbackModel,
            label: l10n.aiProviderFallbackModelLabel,
          ),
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
        providerName: _name.text.trim(),
        modelName: _model.text.trim(),
        fallbackProviderName: _fallbackName.text.trim(),
        fallbackModelName: _fallbackModel.text.trim(),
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
