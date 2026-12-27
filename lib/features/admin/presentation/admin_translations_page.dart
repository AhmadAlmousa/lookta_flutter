import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/lookta_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/lookta_state_widgets.dart';
import '../../curator/presentation/curator_widgets.dart';
import '../../operations/application/ai_provider.dart';
import '../application/admin_providers.dart';
import '../data/admin_repository.dart';
import '../domain/admin_models.dart';
import 'admin_widgets.dart';

/// Finds catalogue copy missing a language and translates it in batches.
///
/// The run is a client-side loop on purpose: nothing on the server iterates
/// the catalogue, and every write goes through `save_product_draft`, which is
/// the one call carrying both sides — Arabic in the product's own columns,
/// English in a `product_translations` row.
class AdminTranslationsPage extends ConsumerStatefulWidget {
  /// Creates the translation console.
  const AdminTranslationsPage({super.key});

  @override
  ConsumerState<AdminTranslationsPage> createState() =>
      _AdminTranslationsPageState();
}

class _AdminTranslationsPageState extends ConsumerState<AdminTranslationsPage> {
  var _direction = TranslationDirection.toEnglish;
  final _selected = <String>{};
  var _busy = false;
  var _completed = 0;
  var _total = 0;
  List<BulkOutcome> _report = const [];
  String? _failure;

  @override
  Widget build(BuildContext context) {
    return AdminPage(
      title: context.l10n.navTranslations,
      description: context.l10n.translationsBody,
      onRefresh: () async => ref.invalidate(adminTranslationCandidatesProvider),
      child: AdminAsync<List<TranslationCandidate>>(
        value: ref.watch(adminTranslationCandidatesProvider),
        onRetry: () => ref.invalidate(adminTranslationCandidatesProvider),
        builder: _body,
      ),
    );
  }

  Widget _body(BuildContext context, List<TranslationCandidate> candidates) {
    final visible = candidates
        .where((candidate) => candidate.needs(_direction))
        .toList(growable: false);
    final chosen = visible
        .where((candidate) => _selected.contains(candidate.id))
        .toList(growable: false);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _RunCard(
          direction: _direction,
          chosen: chosen.length,
          busy: _busy,
          completed: _completed,
          total: _total,
          onDirection: _setDirection,
          onRun: () => _run(chosen),
          onClear: () => setState(_selected.clear),
        ),
        if (_failure case final message?)
          AdminCard(
            title: context.l10n.translationsFailedTitle,
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.error,
              ),
            ),
          ),
        BulkReport(outcomes: _report),
        if (visible.isEmpty)
          LooktaEmptyState(
            icon: Icons.translate_outlined,
            title: context.l10n.translationsEmptyTitle,
            body: switch (_direction) {
              TranslationDirection.toEnglish =>
                context.l10n.translationsEmptyEnglish,
              TranslationDirection.toArabic =>
                context.l10n.translationsEmptyArabic,
            },
          )
        else
          for (final candidate in visible)
            _CandidateRow(
              candidate: candidate,
              selected: _selected.contains(candidate.id),
              onSelected: (value) => setState(() {
                if (value) {
                  _selected.add(candidate.id);
                } else {
                  _selected.remove(candidate.id);
                }
              }),
            ),
      ],
    );
  }

  void _setDirection(TranslationDirection direction) => setState(() {
    _direction = direction;
    // Selection is scoped to the bucket on screen: a product kept selected
    // across buckets would be translated in the direction nobody chose.
    _selected.clear();
    _report = const [];
    _failure = null;
  });

  Future<void> _run(List<TranslationCandidate> chosen) async {
    if (chosen.isEmpty) return;
    final admin = ref.read(adminRepositoryProvider);
    // Read before confirming, so an unconfigured build says why instead of
    // asking a person to confirm a run that cannot start.
    final AiRepository ai;
    try {
      ai = ref.read(aiRepositoryProvider);
    } on AiException catch (error) {
      setState(() => _failure = error.message);
      return;
    }
    if (admin == null) return;

    final capped = chosen.take(AdminRepository.bulkLimit).toList();
    final confirmed = await confirmAction(
      context,
      title: context.l10n.translationsRun,
      body: context.l10n.bulkConfirmBody(capped.length),
      confirmLabel: context.l10n.translationsRun,
    );
    if (!confirmed || !mounted) return;

    setState(() {
      _busy = true;
      _failure = null;
      _report = const [];
      _completed = 0;
      _total = capped.length;
    });
    final outcomes = await runTranslationBatch(
      admin: admin,
      ai: ai,
      candidates: capped,
      direction: _direction,
      onProgress: (completed) {
        if (mounted) setState(() => _completed = completed);
      },
    );
    if (!mounted) return;
    setState(() {
      _busy = false;
      _report = outcomes;
      _selected.clear();
    });
    ref.invalidate(adminTranslationCandidatesProvider);
  }
}

class _RunCard extends StatelessWidget {
  const _RunCard({
    required this.direction,
    required this.chosen,
    required this.busy,
    required this.completed,
    required this.total,
    required this.onDirection,
    required this.onRun,
    required this.onClear,
  });

  final TranslationDirection direction;
  final int chosen;
  final bool busy;
  final int completed;
  final int total;
  final ValueChanged<TranslationDirection> onDirection;
  final VoidCallback onRun;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final muted = Theme.of(context).textTheme.bodySmall?.copyWith(
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    );
    return AdminCard(
      title: l10n.bulkSelected(chosen),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final candidate in TranslationDirection.values)
                ChoiceChip(
                  selected: direction == candidate,
                  onSelected: busy ? null : (_) => onDirection(candidate),
                  label: Text(switch (candidate) {
                    TranslationDirection.toEnglish =>
                      l10n.translationsMissingEnglish,
                    TranslationDirection.toArabic =>
                      l10n.translationsMissingArabic,
                  }),
                ),
            ],
          ),
          const SizedBox(height: 12),
          if (direction == TranslationDirection.toArabic) ...[
            Text(l10n.translationsHeuristicNote, style: muted),
            const SizedBox(height: 8),
          ],
          Text(l10n.translationsScopeNote, style: muted),
          if (chosen > AdminRepository.bulkLimit) ...[
            const SizedBox(height: 8),
            Text(
              l10n.bulkCapped(AdminRepository.bulkLimit),
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: context.semantics.warning),
            ),
          ],
          const SizedBox(height: 12),
          if (busy)
            Row(
              children: [
                const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                const SizedBox(width: 12),
                Text(l10n.translationsProgress(completed, total)),
              ],
            )
          else
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                FilledButton(
                  onPressed: chosen == 0 ? null : onRun,
                  child: Text(l10n.translationsRun),
                ),
                TextButton(
                  onPressed: chosen == 0 ? null : onClear,
                  child: Text(l10n.bulkClear),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _CandidateRow extends StatelessWidget {
  const _CandidateRow({
    required this.candidate,
    required this.selected,
    required this.onSelected,
  });

  final TranslationCandidate candidate;
  final bool selected;
  final ValueChanged<bool> onSelected;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: Checkbox(
          value: selected,
          onChanged: (value) => onSelected(value ?? false),
        ),
        title: Text(candidate.titleAr),
        subtitle: Wrap(
          spacing: 8,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            StatusPill(status: candidate.status),
            if (candidate.needsEnglish)
              Text(context.l10n.translationsMissingEnglish),
            if (candidate.needsArabic)
              Text(context.l10n.translationsMissingArabic),
          ],
        ),
      ),
    );
  }
}
