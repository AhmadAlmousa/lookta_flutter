import 'package:cached_network_image/cached_network_image.dart';
import 'package:croppy/croppy.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' as intl;

import '../../../app/theme/lookta_tokens.dart';
import '../../../core/domain/app_failure.dart';
import '../../../core/domain/media_crop.dart';
import '../../../l10n/generated/app_localizations.dart';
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
  final _tagIds = <String>{};
  final _translations = <String, _TranslationFields>{};
  late List<CuratorMedia> _media;
  late List<CuratorVariant> _variants;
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
    _media = normalizedMedia(widget.data.media);
    _variants = normalizedVariants(widget.data.variants);
    _tagIds.addAll(widget.data.selectedTagIds);
    // Every language the patch will replace needs a form, or saving would
    // delete stored copy the editor never showed. That is the app's own
    // languages besides Arabic, plus anything already written for this product.
    for (final languageCode in <String>{
      ...AppLocalizations.supportedLocales.map((locale) => locale.languageCode),
      ...widget.data.translations.keys,
    }..remove('ar')) {
      _translations[languageCode] = _TranslationFields(
        widget.data.translations[languageCode] ??
            ProductTranslation.empty(languageCode),
      );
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
    for (final fields in _translations.values) {
      fields.dispose();
    }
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
    'media': mediaPatch(_media),
    'variants': variantsPatch(_variants),
    'tags': _tagIds.toList(growable: false),
    'translations': translationsPatch(
      _translations.values.map((fields) => fields.read()),
    ),
  };

  List<SubmissionBlocker> get _blockers => <SubmissionBlocker>[
    if (_description.text.trim().isEmpty) SubmissionBlocker.description,
    if (_editorialReason.text.trim().isEmpty) SubmissionBlocker.editorialReason,
    if (missingRequiredSpecs(widget.data.templateFields, _specs).isNotEmpty)
      SubmissionBlocker.specifications,
    if (_media.isEmpty) SubmissionBlocker.heroImage,
  ];

  List<SubmissionWarning> get _warnings => submissionWarnings(
    tagCount: _tagIds.length,
    imageCount: _media.length,
    translationCount: _translations.values
        .where((fields) => fields.read().isWritten)
        .length,
  );

  /// Reframes one image, storing only the rectangle the curator chose.
  ///
  /// `croppy` also produces a rendered image; it is disposed unused. Lookta
  /// keeps displaying the provider URL and applies these fractions on load, so
  /// no new pixels are ever stored. Rotation and mirroring are left out
  /// deliberately: neither can be expressed as a rectangle, so offering them
  /// would silently discard the curator's work on save.
  Future<void> _cropImage(CuratorMedia item) async {
    final source = item.sourceUrl;
    if (source == null) {
      return;
    }
    final provider = CachedNetworkImageProvider(source);
    var initial = await CroppableImageData.fromImageProvider(
      provider,
      cropPathFn: aabbCropShapeFn,
    );
    if (item.crop case final stored?) {
      initial = initial.copyWithProperCropShape(
        cropRect: stored.toRect(initial.imageSize),
        cropShapeFn: aabbCropShapeFn,
      );
    }
    if (!mounted) {
      return;
    }
    final result = await showMaterialImageCropper(
      context,
      imageProvider: provider,
      initialData: initial,
      enabledTransformations: const [
        Transformation.panAndScale,
        Transformation.resize,
      ],
    );
    if (result == null) {
      return;
    }
    result.uiImage.dispose();
    final crop = MediaCrop.fromRect(
      result.transformationsData.cropRect,
      result.transformationsData.imageSize,
    );
    setState(() => _media = croppedMedia(_media, item.key, crop));
  }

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
  /// Submits, asking first when the draft carries quality warnings.
  ///
  /// The warnings never block: the server accepts every one of them, so
  /// refusing here would invent a rule the catalogue does not have. Naming
  /// them once before the reviewer sees them is the whole point.
  Future<void> _confirmThenSubmit() async {
    final warnings = _warnings;
    if (warnings.isNotEmpty) {
      final proceed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(context.l10n.submitAnywayTitle),
          content: Text(
            warnings
                .map((why) => submissionWarningMessage(context, why))
                .join('\n'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(context.l10n.submitAnyway),
            ),
          ],
        ),
      );
      if (proceed != true) {
        return;
      }
    }
    await _submit();
  }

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
    final warnings = _warnings;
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
          _Gallery(
            media: _media,
            editable: product.isEditable && !_busy,
            onMove: (from, to) =>
                setState(() => _media = movedMedia(_media, from, to)),
            onHero: (key) => setState(() => _media = promotedHero(_media, key)),
            onRemove: (key) =>
                setState(() => _media = removedMedia(_media, key)),
            onCrop: _cropImage,
            onAdd: (url) => setState(() => _media = addedMedia(_media, url)),
          ),
          const SizedBox(height: 26),
          _Variants(
            variants: _variants,
            editable: product.isEditable && !_busy,
            onMove: (from, to) =>
                setState(() => _variants = movedVariant(_variants, from, to)),
            onRemove: (id) =>
                setState(() => _variants = removedVariant(_variants, id)),
          ),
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
            const SizedBox(height: 28),
            _Tags(
              tags: widget.data.tags,
              selected: _tagIds,
              enabled: !_busy,
              onToggle: (tagId, isSelected) => setState(() {
                if (isSelected) {
                  _tagIds.add(tagId);
                } else {
                  _tagIds.remove(tagId);
                }
              }),
            ),
            const SizedBox(height: 28),
            _Translations(languages: _translations, enabled: !_busy),
            const SizedBox(height: 24),
            if (blockers.isNotEmpty)
              _Callout(
                accent: context.lookta.warning,
                title: context.l10n.submissionBlockedTitle,
                body: blockers
                    .map((why) => submissionBlockerMessage(context, why))
                    .join('\n'),
              )
            // Only once nothing is actually blocking: a warning shown beside a
            // blocker reads as a second obstacle rather than as advice.
            else if (warnings.isNotEmpty)
              _Callout(
                accent: context.lookta.mutedInk,
                title: context.l10n.submissionWarningsTitle,
                body: warnings
                    .map((why) => submissionWarningMessage(context, why))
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
                  onPressed: _busy || blockers.isNotEmpty
                      ? null
                      : _confirmThenSubmit,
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

/// Read-only provider facts.
class _SourceEvidence extends StatelessWidget {
  const _SourceEvidence({required this.product});

  final CuratorProduct product;

  @override
  Widget build(BuildContext context) {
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

/// The product gallery, ordered and staged before the draft is saved.
///
/// Ordering uses explicit move actions rather than a drag gesture: the editor
/// is one long scrolling form, and buttons work with a keyboard and a screen
/// reader without any extra handling.
class _Gallery extends StatelessWidget {
  const _Gallery({
    required this.media,
    required this.editable,
    required this.onMove,
    required this.onHero,
    required this.onRemove,
    required this.onCrop,
    required this.onAdd,
  });

  final List<CuratorMedia> media;
  final bool editable;
  final void Function(int from, int to) onMove;
  final ValueChanged<String> onHero;
  final ValueChanged<String> onRemove;
  final ValueChanged<CuratorMedia> onCrop;
  final ValueChanged<String> onAdd;

  @override
  Widget build(BuildContext context) {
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
            context.l10n.productImages,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 6),
          Text(
            editable
                ? context.l10n.productImagesBody
                : context.l10n.productImagesReadOnlyBody,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: context.lookta.mutedInk),
          ),
          const SizedBox(height: 14),
          if (media.isEmpty)
            Text(
              context.l10n.noSourceImages,
              style: Theme.of(context).textTheme.bodyMedium,
            )
          else
            for (final (index, item) in media.indexed)
              _MediaRow(
                key: ValueKey(item.key),
                item: item,
                position: index,
                total: media.length,
                editable: editable,
                onMove: onMove,
                onHero: onHero,
                onRemove: onRemove,
                onCrop: onCrop,
              ),
          if (editable) ...[
            const SizedBox(height: 14),
            _AddImageByUrl(onAdd: onAdd),
          ],
        ],
      ),
    );
  }
}

/// Adds one more provider photograph by pasting its address.
///
/// Nothing is uploaded and nothing is re-hosted: the address is stored and
/// the image is displayed from the provider, exactly as an ingested one is.
/// The host is checked here so the curator hears about a wrong address
/// immediately, and again in the database, which is the side that decides.
class _AddImageByUrl extends StatefulWidget {
  const _AddImageByUrl({required this.onAdd});

  final ValueChanged<String> onAdd;

  @override
  State<_AddImageByUrl> createState() => _AddImageByUrlState();
}

class _AddImageByUrlState extends State<_AddImageByUrl> {
  final _controller = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _add() {
    final value = _controller.text.trim();
    if (!isApprovedMediaUrl(value)) {
      setState(() => _error = context.l10n.imageUrlNotApproved);
      return;
    }
    widget.onAdd(value);
    _controller.clear();
    setState(() => _error = null);
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: TextField(
            controller: _controller,
            keyboardType: TextInputType.url,
            textDirection: TextDirection.ltr,
            decoration: InputDecoration(
              labelText: context.l10n.imageUrlLabel,
              helperText: context.l10n.imageUrlHelp,
              helperMaxLines: 2,
              errorText: _error,
            ),
            onSubmitted: (_) => _add(),
          ),
        ),
        const SizedBox(width: 12),
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: FilledButton.tonalIcon(
            onPressed: _add,
            icon: const Icon(Icons.add_photo_alternate_outlined, size: 18),
            label: Text(context.l10n.addImage),
          ),
        ),
      ],
    );
  }
}

class _MediaRow extends StatelessWidget {
  const _MediaRow({
    required this.item,
    required this.position,
    required this.total,
    required this.editable,
    required this.onMove,
    required this.onHero,
    required this.onRemove,
    required this.onCrop,
    super.key,
  });

  final CuratorMedia item;
  final int position;
  final int total;
  final bool editable;
  final void Function(int from, int to) onMove;
  final ValueChanged<String> onHero;
  final ValueChanged<String> onRemove;
  final ValueChanged<CuratorMedia> onCrop;

  @override
  Widget build(BuildContext context) {
    final framing = item.crop == null
        ? context.l10n.imageFullFrame
        : context.l10n.imageCropped;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 84,
            height: 84,
            // The thumbnail applies the stored crop, so the row shows the
            // framing the catalogue will publish rather than the raw image.
            child: item.sourceUrl == null
                ? const LooktaSkeleton(width: 84, height: 84)
                : LooktaImage.network(
                    item.sourceUrl!,
                    semanticLabel: context.l10n.imagePosition(
                      position + 1,
                      total,
                    ),
                    crop: item.crop,
                    borderRadius: BorderRadius.circular(14),
                  ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  // Stated in words so the hero is not signalled by position
                  // or colour alone.
                  item.isHero
                      ? '${context.l10n.heroImage} · $framing'
                      : '${context.l10n.imagePosition(position + 1, total)} · '
                            '$framing',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                if (editable) ...[
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 4,
                    children: [
                      IconButton(
                        onPressed: position == 0
                            ? null
                            : () => onMove(position, position - 1),
                        icon: const Icon(Icons.arrow_upward),
                        tooltip: context.l10n.moveImageEarlier,
                      ),
                      IconButton(
                        onPressed: position == total - 1
                            ? null
                            : () => onMove(position, position + 1),
                        icon: const Icon(Icons.arrow_downward),
                        tooltip: context.l10n.moveImageLater,
                      ),
                      IconButton(
                        onPressed: item.isHero ? null : () => onHero(item.key),
                        icon: const Icon(Icons.star_outline_rounded),
                        tooltip: context.l10n.makeHeroImage,
                      ),
                      IconButton(
                        onPressed: () => onCrop(item),
                        icon: const Icon(Icons.crop_rotate_outlined),
                        tooltip: context.l10n.cropImage,
                      ),
                      IconButton(
                        onPressed: () => onRemove(item.key),
                        icon: const Icon(Icons.delete_outline),
                        tooltip: context.l10n.removeImage,
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The imported options, ordered and pruned before the draft is saved.
///
/// There is no action that writes one: an option is the provider's own SKU
/// list, so a label, price, or image entered here would be a claim about the
/// seller's catalogue that Lookta cannot make. Ordering uses the same explicit
/// move actions as the gallery, for the same keyboard and screen reader
/// reasons.
class _Variants extends StatelessWidget {
  const _Variants({
    required this.variants,
    required this.editable,
    required this.onMove,
    required this.onRemove,
  });

  final List<CuratorVariant> variants;
  final bool editable;
  final void Function(int from, int to) onMove;
  final ValueChanged<String> onRemove;

  @override
  Widget build(BuildContext context) {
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
            context.l10n.optionsTitle,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 6),
          Text(
            editable
                ? context.l10n.productVariantsBody
                : context.l10n.productVariantsReadOnlyBody,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: context.lookta.mutedInk),
          ),
          const SizedBox(height: 14),
          if (variants.isEmpty)
            Text(
              context.l10n.noProductVariants,
              style: Theme.of(context).textTheme.bodyMedium,
            )
          else
            for (final (index, item) in variants.indexed)
              _VariantRow(
                key: ValueKey(item.id),
                item: item,
                position: index,
                total: variants.length,
                editable: editable,
                onMove: onMove,
                onRemove: onRemove,
              ),
        ],
      ),
    );
  }
}

class _VariantRow extends StatelessWidget {
  const _VariantRow({
    required this.item,
    required this.position,
    required this.total,
    required this.editable,
    required this.onMove,
    required this.onRemove,
    super.key,
  });

  final CuratorVariant item;
  final int position;
  final int total;
  final bool editable;
  final void Function(int from, int to) onMove;
  final ValueChanged<String> onRemove;

  @override
  Widget build(BuildContext context) {
    final place = context.l10n.variantPosition(position + 1, total);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (item.imageUrl case final image?) ...[
            SizedBox(
              width: 84,
              height: 84,
              child: LooktaImage.network(
                image,
                semanticLabel: place,
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            const SizedBox(width: 14),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  // An imported option can reach us without a label, and its
                  // place is the only other thing that identifies it.
                  item.label.trim().isEmpty ? place : item.label,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 2),
                Text(
                  // Both facts are stated in words, so neither the order nor
                  // a colour is the only way to read them.
                  item.isAvailable
                      ? place
                      : '$place · ${context.l10n.optionUnavailable}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: context.lookta.mutedInk,
                  ),
                ),
                if (item.price case final price?)
                  LooktaCurrencyText(
                    money: price,
                    style: Theme.of(context).textTheme.labelMedium,
                  ),
                if (editable) ...[
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 4,
                    children: [
                      IconButton(
                        onPressed: position == 0
                            ? null
                            : () => onMove(position, position - 1),
                        icon: const Icon(Icons.arrow_upward),
                        tooltip: context.l10n.moveVariantEarlier,
                      ),
                      IconButton(
                        onPressed: position == total - 1
                            ? null
                            : () => onMove(position, position + 1),
                        icon: const Icon(Icons.arrow_downward),
                        tooltip: context.l10n.moveVariantLater,
                      ),
                      IconButton(
                        onPressed: () => onRemove(item.id),
                        icon: const Icon(Icons.delete_outline),
                        tooltip: context.l10n.removeVariant,
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The administrator-governed tag vocabulary, as a selection.
///
/// There is no "create tag" action by design: the same tag filters the public
/// catalogue for every product, so inventing one is catalogue governance
/// rather than a per-product editorial decision.
class _Tags extends StatelessWidget {
  const _Tags({
    required this.tags,
    required this.selected,
    required this.enabled,
    required this.onToggle,
  });

  final List<ProductTag> tags;
  final Set<String> selected;
  final bool enabled;
  final void Function(String tagId, bool isSelected) onToggle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.l10n.productTags,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 6),
        Text(
          context.l10n.productTagsBody,
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: context.lookta.mutedInk),
        ),
        const SizedBox(height: 12),
        if (tags.isEmpty)
          Text(
            context.l10n.noTagsAvailable,
            style: Theme.of(context).textTheme.bodyMedium,
          )
        else
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final tag in tags)
                FilterChip(
                  label: Text(tag.name),
                  selected: selected.contains(tag.id),
                  onSelected: enabled
                      ? (isSelected) => onToggle(tag.id, isSelected)
                      : null,
                ),
            ],
          ),
      ],
    );
  }
}

/// Catalogue copy in every language the patch will replace.
class _Translations extends StatelessWidget {
  const _Translations({required this.languages, required this.enabled});

  final Map<String, _TranslationFields> languages;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.l10n.otherLanguages,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 6),
        Text(
          context.l10n.otherLanguagesBody,
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: context.lookta.mutedInk),
        ),
        for (final entry in languages.entries)
          _TranslationSection(
            languageCode: entry.key,
            fields: entry.value,
            enabled: enabled,
          ),
      ],
    );
  }
}

class _TranslationSection extends StatelessWidget {
  const _TranslationSection({
    required this.languageCode,
    required this.fields,
    required this.enabled,
  });

  final String languageCode;
  final _TranslationFields fields;
  final bool enabled;

  /// Names a language the interface knows, and otherwise states its code
  /// rather than hiding a language somebody already wrote copy in.
  String _languageName(BuildContext context) => switch (languageCode) {
    'ar' => context.l10n.arabic,
    'en' => context.l10n.english,
    _ => languageCode,
  };

  @override
  Widget build(BuildContext context) {
    // Collapsed by default: the Arabic fields above are the required work, and
    // a second full set of inputs would bury the submission actions.
    return ExpansionTile(
      tilePadding: EdgeInsets.zero,
      title: Text(context.l10n.translationFor(_languageName(context))),
      children: [
        TextFormField(
          controller: fields.title,
          enabled: enabled,
          maxLength: 240,
          decoration: InputDecoration(labelText: context.l10n.titleLabel),
        ),
        const SizedBox(height: 12),
        _TranslatedField(
          controller: fields.description,
          label: context.l10n.descriptionLabel,
          enabled: enabled,
          lines: 4,
        ),
        const SizedBox(height: 12),
        _TranslatedField(
          controller: fields.editorialReason,
          label: context.l10n.editorialReasonLabel,
          enabled: enabled,
          lines: 3,
        ),
        const SizedBox(height: 12),
        _TranslatedField(
          controller: fields.useCases,
          label: context.l10n.useCasesLabel,
          enabled: enabled,
          lines: 3,
        ),
        const SizedBox(height: 12),
        _TranslatedField(
          controller: fields.pros,
          label: context.l10n.prosLabel,
          enabled: enabled,
          lines: 3,
        ),
        const SizedBox(height: 12),
        _TranslatedField(
          controller: fields.cons,
          label: context.l10n.consLabel,
          enabled: enabled,
          lines: 3,
        ),
        const SizedBox(height: 12),
      ],
    );
  }
}

/// One product's copy in one language, held as editable text.
class _TranslationFields {
  _TranslationFields(ProductTranslation translation)
    : languageCode = translation.languageCode,
      title = TextEditingController(text: translation.title),
      description = TextEditingController(text: translation.description),
      editorialReason = TextEditingController(
        text: translation.editorialReason,
      ),
      pros = TextEditingController(text: translation.pros.join('\n')),
      cons = TextEditingController(text: translation.cons.join('\n')),
      useCases = TextEditingController(text: translation.useCases.join('\n'));

  final String languageCode;
  final TextEditingController title;
  final TextEditingController description;
  final TextEditingController editorialReason;
  final TextEditingController pros;
  final TextEditingController cons;
  final TextEditingController useCases;

  /// The current text as the domain model the patch is built from.
  ProductTranslation read() => ProductTranslation(
    languageCode: languageCode,
    title: title.text,
    description: description.text,
    editorialReason: editorialReason.text,
    pros: _lines(pros.text),
    cons: _lines(cons.text),
    useCases: _lines(useCases.text),
  );

  void dispose() {
    title.dispose();
    description.dispose();
    editorialReason.dispose();
    pros.dispose();
    cons.dispose();
    useCases.dispose();
  }
}

class _TranslatedField extends StatelessWidget {
  const _TranslatedField({
    required this.controller,
    required this.label,
    required this.enabled,
    required this.lines,
  });

  final TextEditingController controller;
  final String label;
  final bool enabled;
  final int lines;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      enabled: enabled,
      minLines: lines,
      maxLines: lines + 4,
      decoration: InputDecoration(labelText: label, alignLabelWithHint: true),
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
      isExpanded: true,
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
