import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' as intl;

import '../../../app/theme/lookta_tokens.dart';
import '../../../core/domain/app_failure.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/lookta_content_widgets.dart';
import '../../../shared/widgets/lookta_image.dart';
import '../../../shared/widgets/lookta_page.dart';
import '../../../shared/widgets/lookta_state_widgets.dart';
import '../application/curator_providers.dart';
import '../data/curator_repository.dart';
import '../domain/curator_models.dart';
import 'curator_widgets.dart';

/// Edits one owned draft and submits it for administrator review.
class ProductEditorPage extends ConsumerWidget {
  /// Creates the editor for [productId].
  const ProductEditorPage({required this.productId, super.key});

  /// Product being edited.
  final String productId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final editorData = ref.watch(ownedProductProvider(productId));
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => context.go('/curator/products'),
          icon: const Icon(Icons.arrow_back),
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
        ),
        title: Text(context.l10n.editProduct),
      ),
      body: SingleChildScrollView(
        child: LooktaPage(
          maxWidth: 860,
          child: switch (editorData) {
            // Re-keying on the revision reseeds the form whenever the server
            // record moves, which is exactly what a conflict reload needs.
            AsyncData(:final value) => _EditorForm(
              key: ValueKey(
                '${value.product.id}#${value.product.editorRevision}',
              ),
              data: value,
            ),
            AsyncError(:final error) => LooktaInlineError(
              message: error is AppFailure
                  ? curatorFailureMessage(context, error)
                  : context.l10n.editProductLoadFailed,
              onRetry: () => ref.invalidate(ownedProductProvider(productId)),
            ),
            _ => const LooktaSkeleton(expand: true, height: 320),
          },
        ),
      ),
    );
  }
}

class _EditorForm extends ConsumerStatefulWidget {
  const _EditorForm({required this.data, super.key});

  final ProductEditorData data;

  @override
  ConsumerState<_EditorForm> createState() => _EditorFormState();
}

class _EditorFormState extends ConsumerState<_EditorForm> {
  final _formKey = GlobalKey<FormState>();
  final _specs = <String, Object?>{};
  late final TextEditingController _title;
  late final TextEditingController _description;
  late final TextEditingController _editorialReason;
  late final TextEditingController _pros;
  late final TextEditingController _cons;
  late final TextEditingController _useCases;
  late double _rating;
  var _ratingTouched = false;
  var _busy = false;
  String? _serverDetail;

  CuratorProduct get _product => widget.data.product;

  @override
  void initState() {
    super.initState();
    final product = _product;
    // A multi-select arrives as an untyped JSON list; copying it keeps the
    // loaded record immutable while chips are toggled.
    for (final field in widget.data.templateFields) {
      final stored = widget.data.specs[field.id];
      _specs[field.id] = stored is List<Object?>
          ? stored.whereType<String>().toList()
          : stored;
    }
    _title = TextEditingController(text: product.titleAr);
    _description = TextEditingController(text: product.descriptionAr);
    _editorialReason = TextEditingController(text: product.editorialReasonAr);
    _pros = TextEditingController(text: product.pros.join('\n'));
    _cons = TextEditingController(text: product.cons.join('\n'));
    _useCases = TextEditingController(text: product.useCases.join('\n'));
    _rating = product.curatorRating ?? 0;
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _editorialReason.dispose();
    _pros.dispose();
    _cons.dispose();
    _useCases.dispose();
    super.dispose();
  }

  Map<String, Object?> get _patch => <String, Object?>{
    'title_ar': _title.text.trim(),
    'description_ar': _description.text.trim(),
    'editorial_reason_ar': _editorialReason.text.trim(),
    'pros': _lines(_pros.text),
    'cons': _lines(_cons.text),
    'use_cases': _lines(_useCases.text),
    // An untouched slider on a product that was never rated would invent a
    // zero, so the key is omitted until the rating is genuinely set.
    if (_ratingTouched || _product.curatorRating != null)
      'curator_rating': _rating,
    // Sent as the complete set for the template: an answer the curator cleared
    // is absent here, which is what removes the stored value.
    'specs': <Map<String, Object?>>[
      for (final field in widget.data.templateFields)
        if (isUsableSpecValue(_specs[field.id]))
          <String, Object?>{'field_id': field.id, 'value': _specs[field.id]},
    ],
  };

  List<SubmissionBlocker> get _blockers => <SubmissionBlocker>[
    if (_description.text.trim().isEmpty) SubmissionBlocker.description,
    if (_editorialReason.text.trim().isEmpty) SubmissionBlocker.editorialReason,
    if (missingRequiredSpecs(widget.data.templateFields, _specs).isNotEmpty)
      SubmissionBlocker.specifications,
  ];

  Future<void> _run(
    Future<CuratorProduct> Function(CuratorRepository repository) action, {
    required String successMessage,
  }) async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    final repository = ref.read(curatorRepositoryProvider);
    if (repository == null) {
      return;
    }
    setState(() {
      _busy = true;
      _serverDetail = null;
    });
    try {
      await action(repository);
    } on AppFailure catch (failure) {
      if (mounted) {
        setState(() => _serverDetail = failure.message);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(curatorFailureMessage(context, failure))),
        );
      }
      // A conflict means the server holds a newer record; reloading it is the
      // only way the curator can see what to merge.
      if (failure.code == AppFailureCode.conflict) {
        ref.invalidate(ownedProductProvider(_product.id));
      }
      return;
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(successMessage)));
    }
    ref
      ..invalidate(ownedProductProvider(_product.id))
      ..invalidate(ownedProductsProvider);
  }

  Future<void> _save() => _run(
    (repository) => repository.saveDraft(
      productId: _product.id,
      expectedRevision: _product.editorRevision,
      patch: _patch,
    ),
    successMessage: context.l10n.draftSaved,
  );

  /// Saves first, then submits the revision the save produced.
  ///
  /// Submitting a stale draft would silently review whatever was last saved,
  /// so the two steps are chained rather than offered as a choice.
  Future<void> _submit() => _run((repository) async {
    final saved = await repository.saveDraft(
      productId: _product.id,
      expectedRevision: _product.editorRevision,
      patch: _patch,
    );
    return repository.submitProduct(
      productId: saved.id,
      expectedRevision: saved.editorRevision,
    );
  }, successMessage: context.l10n.submittedForReview);

  @override
  Widget build(BuildContext context) {
    final product = _product;
    final blockers = _blockers;
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  product.titleAr,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ),
              StatusPill(status: product.status),
            ],
          ),
          const SizedBox(height: 18),
          if (product.rejectionNote case final note?
              when note.trim().isNotEmpty) ...[
            _Callout(
              accent: context.lookta.danger,
              title: context.l10n.administratorFeedback,
              body: note,
            ),
            const SizedBox(height: 18),
          ],
          _SourceEvidence(product: product),
          const SizedBox(height: 26),
          _RevisionHistory(productId: product.id),
          const SizedBox(height: 26),
          if (!product.isEditable)
            LooktaEmptyState(
              icon: Icons.lock_outline_rounded,
              title: context.l10n.editorLockedTitle,
              body: context.l10n.editorLockedBody,
            )
          else ...[
            Text(
              context.l10n.editorialContent,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _title,
              maxLength: 240,
              textDirection: TextDirection.rtl,
              decoration: InputDecoration(labelText: context.l10n.titleArLabel),
              validator: (value) => (value ?? '').trim().isEmpty
                  ? context.l10n.titleArRequired
                  : null,
            ),
            const SizedBox(height: 12),
            _ArabicField(
              controller: _description,
              label: context.l10n.descriptionArLabel,
              lines: 6,
            ),
            const SizedBox(height: 12),
            _ArabicField(
              controller: _editorialReason,
              label: context.l10n.editorialReasonArLabel,
              lines: 4,
            ),
            const SizedBox(height: 12),
            _ArabicField(
              controller: _useCases,
              label: context.l10n.useCasesLabel,
              lines: 3,
            ),
            const SizedBox(height: 12),
            _ArabicField(
              controller: _pros,
              label: context.l10n.prosLabel,
              lines: 3,
            ),
            const SizedBox(height: 12),
            _ArabicField(
              controller: _cons,
              label: context.l10n.consLabel,
              lines: 3,
            ),
            const SizedBox(height: 20),
            Text(
              context.l10n.curatorRatingFieldLabel(_rating.toStringAsFixed(1)),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            Slider(
              value: _rating,
              max: 5,
              divisions: 10,
              label: _rating.toStringAsFixed(1),
              onChanged: _busy
                  ? null
                  : (value) => setState(() {
                      _rating = value;
                      _ratingTouched = true;
                    }),
            ),
            Text(
              context.l10n.curatorRatingHelp,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: context.lookta.mutedInk),
            ),
            const SizedBox(height: 28),
            Text(
              context.l10n.specifications,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 6),
            if (widget.data.templateFields.isEmpty)
              Text(
                context.l10n.noTemplateFields,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: context.lookta.mutedInk,
                ),
              )
            else
              for (final field in widget.data.templateFields) ...[
                const SizedBox(height: 12),
                _SpecificationField(
                  field: field,
                  value: _specs[field.id],
                  enabled: !_busy,
                  onChanged: (value) =>
                      setState(() => _specs[field.id] = value),
                ),
              ],
            const SizedBox(height: 24),
            if (blockers.isNotEmpty)
              _Callout(
                accent: context.lookta.warning,
                title: context.l10n.submissionBlockedTitle,
                body: blockers
                    .map((why) => submissionBlockerMessage(context, why))
                    .join('\n'),
              ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                FilledButton.icon(
                  onPressed: _busy ? null : _save,
                  icon: const Icon(Icons.save_outlined),
                  label: Text(context.l10n.saveDraftAction),
                ),
                OutlinedButton.icon(
                  onPressed: _busy || blockers.isNotEmpty ? null : _submit,
                  icon: const Icon(Icons.outbox_outlined),
                  label: Text(context.l10n.submitForReview),
                ),
              ],
            ),
          ],
          if (_serverDetail case final detail?) ...[
            const SizedBox(height: 18),
            LooktaOperationalText(detail),
          ],
        ],
      ),
    );
  }
}

/// Read-only provider facts and stored images.
class _SourceEvidence extends ConsumerWidget {
  const _SourceEvidence({required this.product});

  final CuratorProduct product;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final media = ref.watch(ownedProductMediaProvider(product.id));
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: context.lookta.mutedSurface,
        borderRadius: BorderRadius.circular(context.lookta.cardRadius),
        border: Border.all(color: context.lookta.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.l10n.sourceEvidence,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 6),
          Text(
            context.l10n.sourceEvidenceBody,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: context.lookta.mutedInk),
          ),
          const SizedBox(height: 14),
          LooktaOperationalText(
            context.l10n.sourceProductId(product.aliProductId),
          ),
          const SizedBox(height: 4),
          LooktaOperationalText(product.sourceUrl),
          const SizedBox(height: 4),
          LooktaOperationalText(context.l10n.draftSlugPreview(product.slug)),
          const SizedBox(height: 16),
          Text(
            context.l10n.sourceImages,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 10),
          switch (media) {
            AsyncData(:final value) when value.isEmpty => Text(
              context.l10n.noSourceImages,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            AsyncData(:final value) => _MediaStrip(media: value),
            AsyncError() => Text(
              context.l10n.noSourceImages,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            _ => const LooktaSkeleton(height: 96, expand: true),
          },
        ],
      ),
    );
  }
}

/// Read-only list of every recorded save and submission.
class _RevisionHistory extends ConsumerWidget {
  const _RevisionHistory({required this.productId});

  final String productId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final revisions = ref.watch(ownedProductRevisionsProvider(productId));
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: context.lookta.mutedSurface,
        borderRadius: BorderRadius.circular(context.lookta.cardRadius),
        border: Border.all(color: context.lookta.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.l10n.revisionHistory,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 6),
          Text(
            context.l10n.revisionHistoryBody,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: context.lookta.mutedInk),
          ),
          const SizedBox(height: 14),
          switch (revisions) {
            AsyncData(:final value) when value.isEmpty => Text(
              context.l10n.noRevisions,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            AsyncData(:final value) => Column(
              children: [
                for (final revision in value) _RevisionRow(revision: revision),
              ],
            ),
            AsyncError() => Text(
              context.l10n.noRevisions,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            _ => const LooktaSkeleton(height: 64, expand: true),
          },
        ],
      ),
    );
  }
}

class _RevisionRow extends StatelessWidget {
  const _RevisionRow({required this.revision});

  final ProductRevision revision;

  @override
  Widget build(BuildContext context) {
    final timestamp = intl.DateFormat.yMMMd(
      Localizations.localeOf(context).toString(),
    ).add_Hm().format(revision.createdAt);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  context.l10n.productRevision(revision.revision),
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
              StatusPill(status: revision.status),
            ],
          ),
          const SizedBox(height: 2),
          LooktaOperationalText(timestamp),
          if (revision.rejectionNote case final note?
              when note.trim().isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(note, style: Theme.of(context).textTheme.bodySmall),
          ],
        ],
      ),
    );
  }
}

class _MediaStrip extends StatelessWidget {
  const _MediaStrip({required this.media});

  final List<CuratorMedia> media;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 108,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: media.length,
        separatorBuilder: (context, index) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          final item = media[index];
          return Semantics(
            label: item.isHero ? context.l10n.heroImage : null,
            child: Stack(
              children: [
                SizedBox(
                  width: 96,
                  height: 96,
                  // An uploaded image needs a signed storage URL, which this
                  // surface does not request yet, so it shows the same honest
                  // unavailable state as a broken source link.
                  child: item.sourceUrl == null
                      ? const LooktaSkeleton(width: 96, height: 96)
                      : LooktaImage.network(
                          item.sourceUrl!,
                          semanticLabel: context.l10n.sourceImages,
                          borderRadius: BorderRadius.circular(14),
                        ),
                ),
                if (item.isHero)
                  Positioned(
                    bottom: 4,
                    left: 4,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: context.lookta.coral,
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Text(
                        context.l10n.heroImage,
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// One template field, rendered as the input its declared type needs.
///
/// An unanswered field is deliberately left blank rather than defaulted, so a
/// required field that nobody has looked at reads as unanswered instead of
/// silently asserting "no" or zero on the curator's behalf.
class _SpecificationField extends StatelessWidget {
  const _SpecificationField({
    required this.field,
    required this.value,
    required this.enabled,
    required this.onChanged,
  });

  final TemplateField field;
  final Object? value;
  final bool enabled;
  final ValueChanged<Object?> onChanged;

  String get _label {
    final unit = field.unit;
    return unit == null || unit.isEmpty
        ? field.label
        : '${field.label} ($unit)';
  }

  InputDecoration _decoration(BuildContext context) => InputDecoration(
    labelText: _label,
    hintText: field.placeholder,
    // Requirement is stated in words, not by a colour or a lone asterisk.
    helperText: field.isRequired ? context.l10n.requiredField : null,
  );

  @override
  Widget build(BuildContext context) => switch (field.type) {
    TemplateFieldType.text => TextFormField(
      initialValue: value is String ? value! as String : '',
      enabled: enabled,
      textDirection: TextDirection.rtl,
      decoration: _decoration(context),
      onChanged: onChanged,
    ),
    TemplateFieldType.number => TextFormField(
      initialValue: value == null ? '' : '$value',
      enabled: enabled,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: _decoration(context),
      validator: (text) {
        final trimmed = (text ?? '').trim();
        return trimmed.isEmpty || num.tryParse(trimmed) != null
            ? null
            : context.l10n.numberFieldInvalid;
      },
      onChanged: (text) => onChanged(num.tryParse(text.trim())),
    ),
    TemplateFieldType.boolean => DropdownButtonFormField<bool>(
      initialValue: value is bool ? value! as bool : null,
      decoration: _decoration(context),
      items: [
        DropdownMenuItem(value: true, child: Text(context.l10n.answerYes)),
        DropdownMenuItem(value: false, child: Text(context.l10n.answerNo)),
      ],
      onChanged: enabled ? onChanged : null,
    ),
    // A stored value the template no longer offers would assert inside the
    // dropdown, so it reads as unanswered until the curator picks again.
    TemplateFieldType.singleSelect => DropdownButtonFormField<String>(
      initialValue: field.options.contains(value) ? value! as String : null,
      isExpanded: true,
      decoration: _decoration(context),
      items: [
        for (final option in field.options)
          DropdownMenuItem(
            value: option,
            child: Text(
              field.optionLabel(option),
              overflow: TextOverflow.ellipsis,
            ),
          ),
      ],
      onChanged: enabled ? onChanged : null,
    ),
    TemplateFieldType.multiSelect => _MultiSelectField(
      field: field,
      label: _label,
      selected: value is List<Object?>
          ? (value! as List<Object?>).whereType<String>().toSet()
          : const <String>{},
      enabled: enabled,
      onChanged: onChanged,
    ),
    TemplateFieldType.unknown => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(_label, style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 4),
        Text(
          context.l10n.unsupportedFieldType,
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: context.lookta.mutedInk),
        ),
      ],
    ),
  };
}

class _MultiSelectField extends StatelessWidget {
  const _MultiSelectField({
    required this.field,
    required this.label,
    required this.selected,
    required this.enabled,
    required this.onChanged,
  });

  final TemplateField field;
  final String label;
  final Set<String> selected;
  final bool enabled;
  final ValueChanged<Object?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.titleSmall),
        if (field.isRequired)
          Text(
            context.l10n.requiredField,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: context.lookta.mutedInk),
          ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final option in field.options)
              FilterChip(
                label: Text(field.optionLabel(option)),
                selected: selected.contains(option),
                onSelected: enabled
                    ? (isSelected) {
                        final next = {...selected};
                        if (isSelected) {
                          next.add(option);
                        } else {
                          next.remove(option);
                        }
                        // Stored in the template's own order so two curators
                        // choosing the same options store the same value.
                        onChanged(
                          field.options
                              .where(next.contains)
                              .toList(growable: false),
                        );
                      }
                    : null,
              ),
          ],
        ),
      ],
    );
  }
}

class _ArabicField extends StatelessWidget {
  const _ArabicField({
    required this.controller,
    required this.label,
    required this.lines,
  });

  final TextEditingController controller;
  final String label;
  final int lines;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      minLines: lines,
      maxLines: lines + 4,
      // Editorial content is authored in Arabic regardless of the interface
      // language, so the field keeps its own direction.
      textDirection: TextDirection.rtl,
      decoration: InputDecoration(labelText: label, alignLabelWithHint: true),
    );
  }
}

class _Callout extends StatelessWidget {
  const _Callout({
    required this.accent,
    required this.title,
    required this.body,
  });

  final Color accent;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(context.lookta.controlRadius),
        border: Border.all(color: accent.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(
              context,
            ).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          SelectableText(body, style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }
}

List<String> _lines(String value) => value
    .split('\n')
    .map((line) => line.trim())
    .where((line) => line.isNotEmpty)
    .toList(growable: false);
