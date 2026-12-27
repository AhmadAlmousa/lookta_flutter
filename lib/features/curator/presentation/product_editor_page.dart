import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:croppy/croppy.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/lookta_tokens.dart';
import '../../../core/domain/app_failure.dart';
import '../../../core/domain/media_crop.dart';
import '../../../core/foundation/latin_digits.dart';
import '../../../core/transport/ai_contract.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/lookta_content_widgets.dart';
import '../../../shared/widgets/lookta_expressive.dart';
import '../../../shared/widgets/lookta_image.dart';
import '../../../shared/widgets/lookta_page.dart';
import '../../../shared/widgets/lookta_state_widgets.dart';
import '../../account/application/account_providers.dart';
import '../../admin/application/admin_providers.dart';
import '../../admin/domain/catalog_governance_models.dart';
import '../../admin/presentation/admin_widgets.dart';
import '../../catalog/application/discovery_providers.dart';
import '../../catalog/domain/discovery_models.dart';
import '../../operations/application/ai_provider.dart';
import '../application/curator_providers.dart';
import '../data/curator_repository.dart';
import '../domain/curator_models.dart';
import 'curator_widgets.dart';
import 'image_studio_sheet.dart';

/// Edits one owned draft and submits it for administrator review.
class ProductEditorPage extends ConsumerWidget {
  /// Creates the editor for [productId].
  const ProductEditorPage({required this.productId, super.key});

  /// Product being edited.
  final String productId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final editorData = ref.watch(ownedProductProvider(productId));
    final product = editorData.asData?.value.product;
    return Scaffold(
      appBar: AppBar(
        leading: const WorkspaceBackButton(fallback: '/curator/products'),
        // The product's own name, and its status beside it: the boards title
        // an editor with the thing being edited rather than with the verb.
        title: Text(
          product?.titleAr.trim().isNotEmpty ?? false
              ? product!.titleAr
              : context.l10n.editProduct,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          if (product != null)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 12),
              child: Center(child: StatusPill(status: product.status)),
            ),
        ],
      ),
      body: switch (editorData) {
        // Re-keying on the revision reseeds the form whenever the server
        // record moves, which is exactly what a conflict reload needs.
        AsyncData(:final value) => LooktaEntrance(
          child: _EditorForm(
            key: ValueKey(
              '${value.product.id}#${value.product.editorRevision}',
            ),
            data: value,
          ),
        ),
        AsyncError(:final error) => SingleChildScrollView(
          child: LooktaPage(
            maxWidth: 860,
            child: LooktaInlineError(
              message: error is AppFailure
                  ? curatorFailureMessage(context, error)
                  : context.l10n.editProductLoadFailed,
              onRetry: () => ref.invalidate(ownedProductProvider(productId)),
            ),
          ),
        ),
        _ => const SingleChildScrollView(
          child: LooktaPage(
            maxWidth: 860,
            child: LooktaSkeleton(expand: true, height: 320),
          ),
        ),
      },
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
  final _editorialSectionKey = GlobalKey();
  final _mediaSectionKey = GlobalKey();
  final _optionsSectionKey = GlobalKey();
  final _evidenceSectionKey = GlobalKey();
  final _specs = <String, Object?>{};
  final _tagIds = <String>{};
  final _translations = <String, _TranslationFields>{};
  late List<CuratorMedia> _media;
  late List<CuratorVariant> _variants;
  late PriceDisplayMode _priceDisplay;
  late String? _priceVariantId;
  late final TextEditingController _title;
  late final TextEditingController _description;
  late final TextEditingController _editorialReason;
  late final TextEditingController _pros;
  late final TextEditingController _cons;
  late final TextEditingController _useCases;
  late double _rating;
  var _ratingTouched = false;
  var _copyIsWritten = false;
  var _busy = false;
  var _aiBusy = false;
  var _activeSection = _EditorSection.editorial;
  String? _aiNotice;
  String? _serverDetail;

  /// What the last options re-read did, or why it did nothing.
  String? _variantNotice;

  /// Preview addresses for generated images, keyed by storage path.
  ///
  /// `product-media` is private, so a stored object has no address the gallery
  /// can render. These are resolved once when the editor opens and again after
  /// each generation, rather than per rebuild.
  final _generatedUrls = <String, String>{};

  CuratorProduct get _product => widget.data.product;

  /// Whether this caller may change this product right now.
  ///
  /// `private.can_edit_product` has always let an administrator edit a product
  /// at any status, and only the client refused — so the console's own "Edit
  /// directly" button landed on a lock screen. A curator still gets the
  /// status rule: their own draft, or one an administrator returned.
  bool get _editable => _product.isEditable || _canGovernTags;

  /// Whether this caller governs the catalogue's own vocabularies.
  bool get _canGovernTags =>
      ref.watch(accountProfileProvider).asData?.value?.canAdminister ?? false;

  /// Adds a tag to the governed vocabulary and selects it on this product.
  ///
  /// Written through the same table `/admin/tags` writes, under the same
  /// `tags_admin_all` policy — this is a shortcut to an authority the caller
  /// already holds, never a new one.
  Future<void> _createTag(String name) async {
    final repository = ref.read(adminRepositoryProvider);
    if (repository == null) return;
    setState(() => _busy = true);
    try {
      await repository.createTag(name: name, slug: slugify(name));
      ref.invalidate(ownedProductProvider(_product.id));
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(context.l10n.tagCreated)));
      }
    } on AppFailure catch (failure) {
      if (mounted) {
        setState(() => _serverDetail = failure.message);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(curatorFailureMessage(context, failure))),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// The Arabic side of the form, in the shape a translation reads and writes.
  _CopyFields get _arabicCopy => (
    title: _title,
    description: _description,
    editorialReason: _editorialReason,
    pros: _pros,
    cons: _cons,
    useCases: _useCases,
  );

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
    // A generated image already in the gallery has no address until one is
    // signed, so this runs on open rather than only after a generation.
    if (_media.any((item) => item.storagePath != null)) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _resolveGeneratedUrls(),
      );
    }
    _variants = normalizedVariants(widget.data.variants);
    _priceDisplay = _product.priceDisplay;
    _priceVariantId = _product.priceVariantId;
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
    _copyIsWritten = _isCopyWritten;
    _description.addListener(_watchEditorialCopy);
    _editorialReason.addListener(_watchEditorialCopy);
  }

  @override
  void dispose() {
    _description.removeListener(_watchEditorialCopy);
    _editorialReason.removeListener(_watchEditorialCopy);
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
    // The rule, never the amount: the server derives `price_amount` from the
    // options and would only be overwritten with a figure that goes stale the
    // moment a seller reprices one.
    'price_display': _priceDisplay.wireName,
    'price_variant_id': _priceDisplay == PriceDisplayMode.variant
        ? _priceVariantId
        : null,
    'tags': _tagIds.toList(growable: false),
    'translations': translationsPatch(
      _translations.values.map((fields) => fields.read()),
    ),
  };

  /// Whether both fields the curator writes by hand now hold something.
  bool get _isCopyWritten =>
      _description.text.trim().isNotEmpty &&
      _editorialReason.text.trim().isNotEmpty;

  /// Rebuilds the form when writing clears a blocker, or deleting sets one.
  ///
  /// Typing into a `TextFormField` rebuilds the field and nothing else, so
  /// without this the curator writes the description the callout is asking for
  /// and the callout keeps asking: the blocker list and the submit control are
  /// both read from these controllers in [build]. Only the transition is worth
  /// a rebuild, never the keystroke.
  void _watchEditorialCopy() {
    if (_isCopyWritten != _copyIsWritten) {
      setState(() => _copyIsWritten = _isCopyWritten);
    }
  }

  List<SubmissionBlocker> get _blockers => <SubmissionBlocker>[
    if (_description.text.trim().isEmpty) SubmissionBlocker.description,
    if (_editorialReason.text.trim().isEmpty) SubmissionBlocker.editorialReason,
    if (missingRequiredSpecs(widget.data.templateFields, _specs).isNotEmpty)
      SubmissionBlocker.specifications,
    // A hidden image is not one a shopper will ever be shown, so it cannot
    // stand in for the hero this product still owes them.
    if (visibleMedia(_media).isEmpty) SubmissionBlocker.heroImage,
  ];

  List<SubmissionWarning> get _warnings => submissionWarnings(
    tagCount: _tagIds.length,
    imageCount: visibleMedia(_media).length,
    translationCount: _translations.values
        .where((fields) => fields.read().isWritten)
        .length,
    hasGeneratedImage: visibleMedia(_media).any((item) => item.isGenerated),
  );

  /// Resolves preview addresses for every generated image without one.
  ///
  /// Failures are swallowed to a missing thumbnail rather than an error state:
  /// the gallery row still names the image, its position and its origin, so a
  /// preview that will not load costs the curator a picture and not the
  /// ability to reorder, re-hero or remove it.
  Future<void> _resolveGeneratedUrls() async {
    final repository = ref.read(imageEditRepositoryProvider);
    if (repository == null) return;
    final pending = _media
        .map((item) => item.storagePath)
        .nonNulls
        .where((path) => !_generatedUrls.containsKey(path))
        .toSet();
    for (final path in pending) {
      try {
        final url = await repository.displayUrl(path);
        if (!mounted) return;
        setState(() => _generatedUrls[path] = url);
      } on AiException {
        continue;
      }
    }
  }

  /// Sends one gallery image to `image-edit` and stages what comes back.
  ///
  /// The generated object exists in storage the moment this returns, but the
  /// product does not change: the image joins the gallery as an unsaved entry
  /// and reaches Postgres only through the save the curator was going to make
  /// anyway. That is the same rule the assist panel follows, and the reason
  /// undoing a generation is removing a row rather than a server call.
  ///
  /// The new image is never made hero automatically. Promoting a generated
  /// photograph to the one a shopper sees first is a judgement, and doing it
  /// silently would be the single most consequential thing this action could
  /// get wrong.
  /// A generated image is edited from the address its storage path resolves
  /// to, so a second pass builds on the first rather than being refused. The
  /// two are the only ways an image can be addressed, and an entry carrying
  /// neither cannot be sent anywhere — but that is now said rather than
  /// returned from silently, which is what made a tap on a generated image
  /// look like the feature was broken.
  Future<void> _editImage(CuratorMedia item) async {
    final repository = ref.read(imageEditRepositoryProvider);
    if (repository == null) return;
    final source =
        item.sourceUrl ??
        (item.storagePath == null ? null : _generatedUrls[item.storagePath]);
    if (source == null) {
      setState(() => _aiNotice = context.l10n.imageNotAddressable);
      return;
    }
    // The studio owns the whole round trip now, including its own failures:
    // generating is something the curator does repeatedly while comparing, and
    // reporting each attempt on the page behind it meant closing the studio to
    // read why one had failed.
    final accepted = await showImageStudio(
      context,
      repository: repository,
      productId: _product.id,
      original: ImageVersion(displayUrl: source),
    );
    if (accepted?.storagePath case final path?) {
      if (!mounted) return;
      setState(() {
        _media = normalizedMedia([
          ..._media,
          CuratorMedia(
            isHero: false,
            sortOrder: _media.length,
            storagePath: path,
            isGenerated: true,
          ),
        ]);
        _aiNotice = context.l10n.imageGeneratedNotice;
      });
      await _resolveGeneratedUrls();
    }
  }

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

  /// Runs one assisted action and reports what it did in one sentence.
  ///
  /// Nothing here reaches the database: an action edits form state, and the
  /// curator still saves — or types over the result — as they always would.
  /// A refusal is a notice like any other, because "no key is configured" is
  /// exactly what the person looking at this form needs to read.
  Future<void> _runAi(Future<String> Function(AiRepository ai) action) async {
    if (_aiBusy) {
      return;
    }
    setState(() {
      _aiBusy = true;
      _aiNotice = null;
    });
    String notice;
    try {
      notice = await action(ref.read(aiRepositoryProvider));
    } on AiException catch (failure) {
      notice = failure.message;
    } on ProviderException catch (failure) {
      // A build with no AI boundary refuses as the provider is first read, and
      // Riverpod hands that refusal back wrapped rather than as itself.
      notice = switch (failure.exception) {
        final AiException refusal => refusal.message,
        final Object other => other.toString(),
      };
    }
    if (mounted) {
      setState(() {
        _aiBusy = false;
        _aiNotice = notice;
      });
    }
  }

  /// Re-reads the product's options from the provider.
  ///
  /// The one action in this editor that writes before the curator saves, and
  /// it is deliberate: options are source evidence, not editorial copy, so
  /// there is nothing here for a curator to review and amend — the provider
  /// either lists an option or it does not. Everything else on this form is
  /// left alone, so an unsaved description survives the refresh.
  ///
  /// Reloading afterwards rather than patching form state, because the server
  /// reconciles by the provider's own key and the identifiers it kept are the
  /// ones `price_variant_id` points at.
  Future<void> _refreshVariants() async {
    final repository = ref.read(curatorRepositoryProvider);
    if (repository == null || _busy) return;
    final l10n = context.l10n;
    setState(() {
      _busy = true;
      _variantNotice = null;
    });
    String notice;
    try {
      final result = await repository.refreshVariants(_product.id);
      notice = result.changedAnything
          ? l10n.variantsRefreshed(
              result.added,
              result.removed,
              result.withImage,
            )
          : result.detail ?? l10n.variantsUnchanged;
      if (result.changedAnything) {
        ref.invalidate(ownedProductProvider(_product.id));
      }
    } on AiException catch (failure) {
      notice = failure.message;
    } on AppFailure catch (failure) {
      notice = failure.message;
    }
    if (mounted) {
      setState(() {
        _busy = false;
        _variantNotice = notice;
      });
    }
  }

  /// Asks for a whole editorial draft from the source facts already on screen.
  ///
  /// Only the provider's own evidence travels — the identifier, the address,
  /// the imported title, the imported option labels, and the attributes the
  /// seller published — so the model is rewriting what Lookta already holds
  /// rather than inventing a product.
  ///
  /// It writes both languages and the template's own fields in one pass. The
  /// source arrives in English and the catalogue is written in Arabic, so
  /// drafting Arabic alone meant the English side was later produced by
  /// translating *back* from that draft: two model calls to reach an English
  /// worse than the seller's own words, because the second pass never saw
  /// them. The template fields are answered here for the same reason — the
  /// attributes that answer them are in the payload the import already froze,
  /// and asking a curator to retype what the provider published is the step
  /// that gets skipped.
  ///
  /// Nothing is saved. Every value lands in form state for the curator to read
  /// and correct, and reaches the catalogue only through the save they were
  /// going to make anyway.
  Future<void> _draftFromSource() {
    final l10n = context.l10n;
    final product = _product;
    final fields = widget.data.templateFields;
    return _runAi((ai) async {
      final response = await ai.assist(
        action: 'draft_product',
        productId: product.id,
        input: <String, Object?>{
          'ali_product_id': product.aliProductId,
          'source_url': product.sourceUrl,
          // Decision 30: an import stores the provider's own title in the
          // Arabic column, so this is the source title until it is rewritten.
          'source_title': product.titleAr,
          'options': <String>[
            for (final variant in _variants)
              if (variant.label.trim().isNotEmpty) variant.label.trim(),
          ],
          'source_properties': <Map<String, Object?>>[
            for (final property in widget.data.sourceProperties)
              <String, Object?>{'name': property.name, 'value': property.value},
          ],
          // The template is described rather than named, because the model has
          // to answer with canonical option values and cannot know them
          // otherwise. `label` travels only as a hint to what the field means.
          'template_fields': <Map<String, Object?>>[
            for (final field in fields)
              <String, Object?>{
                'field_key': field.fieldKey,
                'label': field.label,
                'type': field.type.wireName,
                'is_required': field.isRequired,
                'unit': ?field.unit,
                if (field.options.isNotEmpty) 'options': field.options,
              },
          ],
        },
      );
      final result = response.result;
      final title = aiText(result, 'title_ar');
      final description = aiText(result, 'description_ar');
      final highlights = aiTextList(result, 'highlights');
      final pros = aiTextList(result, 'pros');
      final cons = aiTextList(result, 'cons');
      final useCases = aiTextList(result, 'use_cases');
      final tags = resolveSuggestedTags(
        widget.data.tags,
        aiTextList(result, 'tags'),
      );
      final english = _translations['en'];
      final englishCopy = <String, Object?>{
        'title': aiText(result, 'title_en'),
        'description': aiText(result, 'description_en'),
        'editorial_reason': aiTextList(result, 'highlights_en').join('\n'),
        'pros': aiTextList(result, 'pros_en'),
        'cons': aiTextList(result, 'cons_en'),
        'use_cases': aiTextList(result, 'use_cases_en'),
      };
      final specs = resolveSuggestedSpecs(fields, result['specs']);
      final applied =
          title != null ||
          description != null ||
          highlights.isNotEmpty ||
          pros.isNotEmpty ||
          cons.isNotEmpty ||
          useCases.isNotEmpty ||
          tags.ids.isNotEmpty ||
          specs.values.isNotEmpty ||
          englishCopy.values.any(_isWritten);
      if (applied) {
        _title.text = title ?? _title.text;
        _description.text = description ?? _description.text;
        // ponytail: highlights land in the editorial rationale, the only field
        // they fit; give them a column of their own if they ever need listing
        // separately in the catalogue.
        _applyLines(_editorialReason, highlights);
        _applyLines(_pros, pros);
        _applyLines(_cons, cons);
        _applyLines(_useCases, useCases);
        _tagIds.addAll(tags.ids);
        if (english != null) {
          _applyCopy(english.copy, englishCopy);
        }
        _specs.addAll(specs.values);
      }
      return <String>[
        applied ? l10n.aiDraftApplied : l10n.aiNothingReturned,
        if (tags.unknown > 0) l10n.aiTagsDropped(tags.unknown),
        if (specs.unknown > 0) l10n.aiSpecsDropped(specs.unknown),
      ].join(' ');
    });
  }

  /// Rewrites one field in place, leaving the rest of the form alone.
  ///
  /// Offered on the Arabic fields only, which is where the editorial work
  /// happens; the English side is reached by translating this one.
  Future<void> _improveField(TextEditingController controller, String field) {
    final l10n = context.l10n;
    return _runAi((ai) async {
      final current = controller.text.trim();
      if (current.isEmpty) {
        return l10n.aiFieldEmpty;
      }
      final response = await ai.assist(
        action: 'improve_field',
        input: <String, Object?>{
          'field': field,
          'value': current,
          'language': 'ar',
        },
      );
      final value = aiText(response.result, 'value');
      if (value == null) {
        return l10n.aiNothingReturned;
      }
      controller.text = value;
      return l10n.aiFieldRewritten;
    });
  }

  /// Translates one side of the form into the other.
  ///
  /// Arabic is the product's own columns and English is a
  /// `product_translations` row, so this only moves text between two halves of
  /// the same form; the one save the curator makes afterwards carries both.
  Future<void> _translate({required bool intoArabic}) {
    final l10n = context.l10n;
    final english = _translations['en'];
    return _runAi((ai) async {
      if (english == null) {
        return l10n.aiNothingToTranslate;
      }
      final content = _copyContent(intoArabic ? english.copy : _arabicCopy);
      if (content.isEmpty) {
        return l10n.aiNothingToTranslate;
      }
      final response = await ai.translate(
        action: 'translate_fields',
        targetLanguage: intoArabic ? 'ar' : 'en',
        sourceLanguage: intoArabic ? 'en' : 'ar',
        content: content,
      );
      if (response.content.isEmpty) {
        return l10n.aiNothingReturned;
      }
      _applyCopy(intoArabic ? _arabicCopy : english.copy, response.content);
      return l10n.aiTranslationApplied;
    });
  }

  /// Runs one server action, answering with the record it produced.
  ///
  /// Null means it did not run or did not land: every early return here — a
  /// form that does not validate, no repository, a rejected write — is a
  /// reason to stay on the page with the message that explains why, and
  /// submitting is the one action that has to leave.
  ///
  /// The record itself comes back so a caller can act on what the server
  /// actually returned, and [successMessage] is resolved from it rather than
  /// fixed up front: a submission that stopped at its own save has to say so.
  Future<CuratorProduct?> _run(
    Future<CuratorProduct> Function(CuratorRepository repository) action, {
    required String Function(CuratorProduct saved) successMessage,
  }) async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return null;
    }
    final repository = ref.read(curatorRepositoryProvider);
    if (repository == null) {
      return null;
    }
    setState(() {
      _busy = true;
      _serverDetail = null;
    });
    final CuratorProduct saved;
    try {
      saved = await action(repository);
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
      return null;
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(successMessage(saved))));
    }
    ref
      ..invalidate(ownedProductProvider(_product.id))
      ..invalidate(ownedProductsProvider);
    return saved;
  }

  Future<void> _save() => _run(
    (repository) => repository.saveDraft(
      productId: _product.id,
      expectedRevision: _product.editorRevision,
      patch: _patch,
    ),
    successMessage: (_) => context.l10n.draftSaved,
  );

  /// Moves the product to [categoryId], with its specification structure.
  ///
  /// Saves first. Reclassifying bumps the revision, and the editor reseeds
  /// its whole form from the revision the server returns — so anything typed
  /// and not yet saved would be discarded by the very reload that shows the
  /// new template. The save carries the specifications the *current* template
  /// asked for, which is the last moment they are still answerable: the
  /// server drops them as the template moves, and that is the point.
  Future<void> _reclassify(String categoryId) async {
    final confirmed = await confirmAction(
      context,
      title: context.l10n.reclassifyTitle,
      body: context.l10n.reclassifyBody,
      confirmLabel: context.l10n.reclassifyConfirm,
    );
    if (!confirmed || !mounted) return;
    await _run((repository) async {
      final saved = await repository.saveDraft(
        productId: _product.id,
        expectedRevision: _product.editorRevision,
        patch: _patch,
      );
      return repository.reclassifyProduct(
        productId: saved.id,
        expectedRevision: saved.editorRevision,
        categoryId: categoryId,
      );
    }, successMessage: (_) => context.l10n.productReclassified);
  }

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

  /// Saves first, then submits the revision the save produced, then leaves.
  ///
  /// Submitting a stale draft would silently review whatever was last saved,
  /// so the two steps are chained rather than offered as a choice.
  ///
  /// Leaving is part of the action, not a courtesy. A submitted product is no
  /// longer the curator's to edit — the next write is refused by the server —
  /// so staying on the editor offered a page whose Save button had quietly
  /// stopped working. It closes only on success: every refusal keeps the
  /// curator on the draft, beside the message explaining what to fix.
  ///
  /// The save can also move the template underneath the submission, which is
  /// the second thing this guards. A product imported before its category had
  /// a live template carries no template at all; the moment an administrator
  /// activates one, the next save adopts it — and the specifications this
  /// form just sent were computed from a field list that was empty, so the
  /// submission behind it was refused for specifications the editor had never
  /// shown anybody. When the template moves, the save stands and the
  /// submission waits for the reload that shows what is now being asked.
  Future<void> _submit() async {
    var templateMoved = false;
    final result = await _run(
      (repository) async {
        final saved = await repository.saveDraft(
          productId: _product.id,
          expectedRevision: _product.editorRevision,
          patch: _patch,
        );
        templateMoved = saved.templateId != _product.templateId;
        if (templateMoved) {
          return saved;
        }
        return repository.submitProduct(
          productId: saved.id,
          expectedRevision: saved.editorRevision,
        );
      },
      successMessage: (_) => templateMoved
          ? context.l10n.templateChangedOnSave
          : context.l10n.submittedForReview,
    );
    if (result == null || templateMoved || !mounted) return;
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/curator/products');
    }
  }

  @override
  Widget build(BuildContext context) {
    final blockers = _blockers;
    // The dock floats over the form rather than sitting under it, so the two
    // actions that end the editing session stay in reach at any scroll
    // position — the same arrangement the boards give the product page.
    return Stack(
      children: [
        Positioned.fill(
          child: SingleChildScrollView(
            child: LooktaPage(
              maxWidth: 860,
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 140),
              child: _formBody(context),
            ),
          ),
        ),
        if (_editable)
          PositionedDirectional(
            start: 16,
            end: 16,
            bottom: 24,
            child: SafeArea(
              top: false,
              child: _EditorActionDock(
                busy: _busy,
                canSubmit: blockers.isEmpty,
                onSave: _save,
                onSubmit: _confirmThenSubmit,
              ),
            ),
          ),
      ],
    );
  }

  Widget _formBody(BuildContext context) {
    final product = _product;
    final blockers = _blockers;
    final warnings = _warnings;
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LooktaExpressiveTabs<_EditorSection>(
            selected: _activeSection,
            onSelected: _jumpToSection,
            tabs: [
              LooktaTab(
                value: _EditorSection.editorial,
                label: context.l10n.editorialContent,
                icon: Icons.edit_note_rounded,
              ),
              LooktaTab(
                value: _EditorSection.media,
                label: context.l10n.productImages,
                icon: Icons.photo_library_rounded,
              ),
              LooktaTab(
                value: _EditorSection.options,
                label: context.l10n.optionsTitle,
                icon: Icons.tune_rounded,
              ),
              LooktaTab(
                value: _EditorSection.evidence,
                label: context.l10n.sourceEvidence,
                icon: Icons.fact_check_rounded,
              ),
            ],
          ),
          const SizedBox(height: 28),
          if (product.rejectionNote case final note?
              when note.trim().isNotEmpty) ...[
            _Callout(
              accent: Theme.of(context).colorScheme.error,
              title: context.l10n.administratorFeedback,
              body: note,
            ),
            const SizedBox(height: 18),
          ],
          // A notice rather than a replacement: the gallery, options, source
          // evidence and history below still read, which is the whole reason a
          // curator opens a product they may no longer change.
          if (!_editable) ...[
            _Callout(
              accent: Theme.of(context).colorScheme.onSurfaceVariant,
              title: context.l10n.editorLockedTitle,
              body: context.l10n.editorLockedBody,
            ),
            const SizedBox(height: 18),
          ],
          if (_editable) ...[
            SizedBox(key: _editorialSectionKey),
            // Editorial content leads, because it is the only part of this
            // page a curator writes rather than arranges: the images and
            // options arrived with the import, and the source evidence is
            // there to be consulted rather than worked on.
            Text(
              context.l10n.editorialContent,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 16),
            _AiAssist(
              enabled: !_busy && !_aiBusy,
              busy: _aiBusy,
              notice: _aiNotice,
              onDraft: _draftFromSource,
              onTranslateIntoArabic: () => _translate(intoArabic: true),
              onTranslateIntoEnglish: () => _translate(intoArabic: false),
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _title,
              maxLength: 240,
              textDirection: TextDirection.rtl,
              decoration: InputDecoration(
                labelText: context.l10n.titleArLabel,
                suffixIcon: _ImproveButton(
                  onPressed: () => _improveField(_title, 'title'),
                ),
              ),
              validator: (value) => (value ?? '').trim().isEmpty
                  ? context.l10n.titleArRequired
                  : null,
            ),
            const SizedBox(height: 12),
            _ArabicField(
              controller: _description,
              label: context.l10n.descriptionArLabel,
              lines: 6,
              onImprove: () => _improveField(_description, 'description'),
            ),
            const SizedBox(height: 12),
            _ArabicField(
              controller: _editorialReason,
              label: context.l10n.editorialReasonArLabel,
              lines: 4,
              onImprove: () =>
                  _improveField(_editorialReason, 'editorial_reason'),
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
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 28),
            Text(
              context.l10n.specifications,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 12),
            // The category leads the specifications because it *is* them: the
            // template a product answers is whichever one its category has
            // live, so moving the product is what changes the questions below.
            _Classification(
              categoryId: product.categoryId,
              enabled: !_busy,
              onChanged: _reclassify,
            ),
            const SizedBox(height: 6),
            if (widget.data.templateFields.isEmpty)
              Text(
                context.l10n.noTemplateFields,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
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
              onCreate: _canGovernTags ? _createTag : null,
            ),
            const SizedBox(height: 28),
            _Translations(languages: _translations, enabled: !_busy),
          ],
          // Outside the editable branch: a curator who may no longer change a
          // product still opens it to look at these.
          const SizedBox(height: 26),
          KeyedSubtree(
            key: _mediaSectionKey,
            child: _Gallery(
              media: _media,
              editable: _editable && !_busy,
              onMove: (from, to) =>
                  setState(() => _media = movedMedia(_media, from, to)),
              onHero: (key) =>
                  setState(() => _media = promotedHero(_media, key)),
              onToggleHidden: (key) =>
                  setState(() => _media = toggledMediaVisibility(_media, key)),
              onCrop: _cropImage,
              onAdd: (url) => setState(() => _media = addedMedia(_media, url)),
              generatedUrls: _generatedUrls,
              onEditImage:
                  _editable &&
                      !_busy &&
                      !_aiBusy &&
                      ref.read(imageEditRepositoryProvider) != null
                  ? _editImage
                  : null,
            ),
          ),
          const SizedBox(height: 26),
          KeyedSubtree(
            key: _optionsSectionKey,
            child: _Variants(
              variants: _variants,
              editable: _editable && !_busy,
              priceDisplay: _priceDisplay,
              priceVariantId: _priceVariantId,
              onPriceDisplay: (mode) => setState(() {
                _priceDisplay = mode;
                if (mode == PriceDisplayMode.variant &&
                    _priceVariantId == null) {
                  _priceVariantId = _variants
                      .firstWhere(
                        (item) => item.price != null,
                        orElse: () => _variants.first,
                      )
                      .id;
                }
              }),
              onPriceVariant: (id) => setState(() => _priceVariantId = id),
              onMove: (from, to) =>
                  setState(() => _variants = movedVariant(_variants, from, to)),
              onRemove: (id) =>
                  setState(() => _variants = removedVariant(_variants, id)),
              onRefresh: _editable && !_busy ? _refreshVariants : null,
              refreshNotice: _variantNotice,
            ),
          ),
          const SizedBox(height: 26),
          KeyedSubtree(
            key: _evidenceSectionKey,
            child: _SourceEvidence(product: product),
          ),
          const SizedBox(height: 26),
          _RevisionHistory(productId: product.id),
          const SizedBox(height: 24),
          if (_editable) ...[
            if (blockers.isNotEmpty)
              _Callout(
                accent: context.semantics.warning,
                title: context.l10n.submissionBlockedTitle,
                body: blockers
                    .map((why) => submissionBlockerMessage(context, why))
                    .join('\n'),
              )
            // Only once nothing is actually blocking: a warning shown beside a
            // blocker reads as a second obstacle rather than as advice.
            else if (warnings.isNotEmpty)
              _Callout(
                accent: Theme.of(context).colorScheme.onSurfaceVariant,
                title: context.l10n.submissionWarningsTitle,
                body: warnings
                    .map((why) => submissionWarningMessage(context, why))
                    .join('\n'),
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

  void _jumpToSection(_EditorSection section) {
    setState(() => _activeSection = section);
    final key = switch (section) {
      _EditorSection.editorial => _editorialSectionKey,
      _EditorSection.media => _mediaSectionKey,
      _EditorSection.options => _optionsSectionKey,
      _EditorSection.evidence => _evidenceSectionKey,
    };
    final targetContext = key.currentContext;
    if (targetContext == null) return;
    unawaited(
      Scrollable.ensureVisible(
        targetContext,
        alignment: 0.08,
        duration: context.motion.effective(context, context.motion.long),
        curve: context.motion.spatial,
      ),
    );
  }
}

enum _EditorSection { editorial, media, options, evidence }

/// The two actions that end an editing session, floating over the form.
class _EditorActionDock extends StatelessWidget {
  const _EditorActionDock({
    required this.busy,
    required this.canSubmit,
    required this.onSave,
    required this.onSubmit,
  });

  final bool busy;
  final bool canSubmit;
  final VoidCallback onSave;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      key: const ValueKey('product-editor-action-dock'),
      color: scheme.surfaceContainerHigh,
      elevation: 3,
      shadowColor: scheme.shadow,
      surfaceTintColor: Colors.transparent,
      borderRadius: BorderRadius.circular(context.shapes.extraLarge),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Align(
          alignment: Alignment.center,
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 860),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final save = OutlinedButton(
                  onPressed: busy ? null : onSave,
                  child: Text(context.l10n.saveDraftAction),
                );
                final submit = FilledButton(
                  onPressed: busy || !canSubmit ? null : onSubmit,
                  child: Text(context.l10n.submitForReview),
                );
                // Enlarged type turns the row into a stack rather than
                // clipping either label: both actions carry consequences a
                // curator has to be able to read.
                if (constraints.maxWidth < 360 ||
                    MediaQuery.textScalerOf(context).scale(1) >= 1.35) {
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [submit, const SizedBox(height: 8), save],
                  );
                }
                return Row(
                  children: [
                    save,
                    const SizedBox(width: 8),
                    Expanded(child: submit),
                  ],
                );
              },
            ),
          ),
        ),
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
        color: Theme.of(context).colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(context.shapes.medium),
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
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
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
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

/// The assisted actions that write into this form, and what they last did.
///
/// Every one of them is undone by typing over the result: nothing is saved
/// here, so there is no undo stack to keep and no draft to discard.
class _AiAssist extends StatelessWidget {
  const _AiAssist({
    required this.enabled,
    required this.busy,
    required this.notice,
    required this.onDraft,
    required this.onTranslateIntoArabic,
    required this.onTranslateIntoEnglish,
  });

  final bool enabled;
  final bool busy;

  /// What the last action did, why it did nothing, or why it failed.
  final String? notice;

  final VoidCallback onDraft;
  final VoidCallback onTranslateIntoArabic;
  final VoidCallback onTranslateIntoEnglish;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(context.shapes.medium),
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.l10n.aiAssistTitle,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 6),
          Text(
            context.l10n.aiAssistBody,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              FilledButton.tonalIcon(
                onPressed: enabled ? onDraft : null,
                icon: const Icon(Icons.auto_awesome_outlined, size: 18),
                label: Text(context.l10n.aiDraftFromSource),
              ),
              // English first: an import stores the provider's English title in
              // the Arabic column, so this is the direction that fixes it.
              OutlinedButton.icon(
                onPressed: enabled ? onTranslateIntoArabic : null,
                icon: const Icon(Icons.translate_outlined, size: 18),
                label: Text(context.l10n.aiTranslateIntoArabic),
              ),
              OutlinedButton.icon(
                onPressed: enabled ? onTranslateIntoEnglish : null,
                icon: const Icon(Icons.translate_outlined, size: 18),
                label: Text(context.l10n.aiTranslateIntoEnglish),
              ),
            ],
          ),
          if (busy) ...[
            const SizedBox(height: 14),
            LinearProgressIndicator(semanticsLabel: context.l10n.aiWorking),
          ],
          if (notice case final message?) ...[
            const SizedBox(height: 14),
            SelectableText(
              message,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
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
        color: Theme.of(context).colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(context.shapes.medium),
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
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
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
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
    final timestamp = LatinDigits.dateTime24(
      Localizations.localeOf(context).toString(),
      revision.createdAt,
    );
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
    required this.onToggleHidden,
    required this.onCrop,
    required this.onAdd,
    required this.generatedUrls,
    this.onEditImage,
  });

  final List<CuratorMedia> media;
  final bool editable;
  final void Function(int from, int to) onMove;
  final ValueChanged<String> onHero;
  final ValueChanged<String> onToggleHidden;
  final ValueChanged<CuratorMedia> onCrop;
  final ValueChanged<String> onAdd;

  /// Preview addresses for generated images, keyed by storage path.
  final Map<String, String> generatedUrls;

  /// Sends one image for AI editing, or null where no backend is configured.
  final ValueChanged<CuratorMedia>? onEditImage;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(context.shapes.medium),
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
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
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          if (editable && media.length > 1) ...[
            const SizedBox(height: 10),
            Text(
              context.l10n.dragImagesToReorder,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
          const SizedBox(height: 14),
          if (media.isEmpty)
            Text(
              context.l10n.noSourceImages,
              style: Theme.of(context).textTheme.bodyMedium,
            )
          else
            // Dragging replaced a pair of arrow buttons per row. Two buttons
            // that each moved an image one place meant four taps to move the
            // fifth photograph to the front, and they took the width that the
            // remaining controls now share on one line.
            ReorderableListView(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              buildDefaultDragHandles: false,
              onReorderItem: onMove,
              children: [
                for (final (index, item) in media.indexed)
                  _MediaRow(
                    key: ValueKey(item.key),
                    item: item,
                    position: index,
                    total: media.length,
                    editable: editable,
                    previewUrl: item.storagePath == null
                        ? item.sourceUrl
                        : generatedUrls[item.storagePath],
                    onHero: onHero,
                    onToggleHidden: onToggleHidden,
                    onCrop: onCrop,
                    onEditImage: onEditImage,
                    canHide: visibleMedia(media).length > 1,
                  ),
              ],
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

/// Width below which the controls sit under the caption rather than beside it.
///
/// They stay one line either way; only where that line goes changes. Below
/// this measure the caption would be squeezed to a couple of words to keep the
/// icons on the same line as it, which costs more than the extra row does.
const _mediaControlsBreakpoint = 560.0;

class _MediaRow extends StatelessWidget {
  const _MediaRow({
    required this.item,
    required this.position,
    required this.total,
    required this.editable,
    required this.onHero,
    required this.onToggleHidden,
    required this.onCrop,
    required this.previewUrl,
    required this.canHide,
    this.onEditImage,
    super.key,
  });

  final CuratorMedia item;
  final int position;
  final int total;
  final bool editable;

  /// Address this row can render, or null while one is being resolved.
  final String? previewUrl;

  /// Whether hiding this image would still leave the product an image.
  final bool canHide;

  final ValueChanged<String> onHero;
  final ValueChanged<String> onToggleHidden;
  final ValueChanged<CuratorMedia> onCrop;
  final ValueChanged<CuratorMedia>? onEditImage;

  @override
  Widget build(BuildContext context) {
    final framing = item.crop == null
        ? context.l10n.imageFullFrame
        : context.l10n.imageCropped;
    final caption = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          // Stated in words so neither the hero nor a generated image is
          // signalled by position or colour alone.
          [
            if (item.isHero)
              context.l10n.heroImage
            else
              context.l10n.imagePosition(position + 1, total),
            framing,
            if (item.isGenerated) context.l10n.generatedImageLabel,
            if (item.isHidden) context.l10n.hiddenImageLabel,
          ].join(' · '),
          style: Theme.of(context).textTheme.titleSmall,
        ),
        if (item.isGenerated) ...[
          const SizedBox(height: 2),
          Text(
            context.l10n.generatedImageCaution,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
    final controls = editable
        ? _MediaControls(
            item: item,
            canHide: canHide,
            onHero: onHero,
            onToggleHidden: onToggleHidden,
            onCrop: onCrop,
            onEditImage: onEditImage,
          )
        : null;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (editable)
            // The handle is its own control rather than the whole row: the row
            // holds five buttons, and a drag that starts anywhere would make
            // every one of them feel unreliable to press.
            ReorderableDragStartListener(
              index: position,
              child: Padding(
                padding: const EdgeInsets.only(top: 30, right: 4),
                child: Tooltip(
                  message: context.l10n.dragImageHandle,
                  child: Icon(
                    Icons.drag_indicator,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          SizedBox(
            width: 84,
            height: 84,
            // The thumbnail applies the stored crop, so the row shows the
            // framing the catalogue will publish rather than the raw image.
            child: previewUrl == null
                ? const LooktaSkeleton(width: 84, height: 84)
                : LooktaImage.network(
                    previewUrl!,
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
            child: LayoutBuilder(
              builder: (context, constraints) {
                if (controls == null) return caption;
                return constraints.maxWidth >= _mediaControlsBreakpoint
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(child: caption),
                          const SizedBox(width: 8),
                          controls,
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          caption,
                          const SizedBox(height: 4),
                          controls,
                        ],
                      );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// The gallery actions for one image, on one line.
///
/// Compact by design: four buttons at the default 48-point measure took more
/// width than the caption beside them, which is what pushed the ordering
/// arrows onto a second line in the first place. The tap targets stay at 40
/// with the row's own padding around them, and each carries a tooltip, so
/// nothing is identified by its glyph alone.
class _MediaControls extends StatelessWidget {
  const _MediaControls({
    required this.item,
    required this.canHide,
    required this.onHero,
    required this.onToggleHidden,
    required this.onCrop,
    required this.onEditImage,
  });

  final CuratorMedia item;
  final bool canHide;
  final ValueChanged<String> onHero;
  final ValueChanged<String> onToggleHidden;
  final ValueChanged<CuratorMedia> onCrop;
  final ValueChanged<CuratorMedia>? onEditImage;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Filled and amber once this is the hero, outlined otherwise. The
        // label beside it still says "Hero image", so the colour confirms the
        // state rather than being the only thing that carries it.
        _MediaAction(
          icon: item.isHero ? Icons.star_rounded : Icons.star_outline_rounded,
          color: item.isHero ? context.semantics.warning : null,
          tooltip: item.isHero
              ? context.l10n.heroImage
              : context.l10n.makeHeroImage,
          onPressed: item.isHero || item.isHidden
              ? null
              : () => onHero(item.key),
        ),
        _MediaAction(
          icon: Icons.crop_rotate_outlined,
          tooltip: context.l10n.cropImage,
          onPressed: () => onCrop(item),
        ),
        // Offered only on a provider photograph: editing a generated image
        // would compound one model's invention with another's, and the source
        // evidence would be two steps away rather than one.
        if (onEditImage != null && !item.isGenerated)
          _MediaAction(
            icon: Icons.auto_fix_high_outlined,
            tooltip: context.l10n.editImageWithAi,
            onPressed: () => onEditImage!(item),
          ),
        // Hiding rather than deleting, so a misjudged tap costs one more tap
        // rather than the row, its position and its crop. The last visible
        // image cannot be hidden: the product would have no hero to publish.
        _MediaAction(
          icon: item.isHidden
              ? Icons.visibility_off_outlined
              : Icons.visibility_outlined,
          tooltip: item.isHidden
              ? context.l10n.showImage
              : context.l10n.hideImage,
          onPressed: item.isHidden || canHide
              ? () => onToggleHidden(item.key)
              : null,
        ),
      ],
    );
  }
}

/// One compact gallery button.
class _MediaAction extends StatelessWidget {
  const _MediaAction({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.color,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  /// Accent for a button whose state is worth seeing at a glance.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      icon: Icon(icon, size: 22),
      color: color,
      tooltip: tooltip,
      visualDensity: VisualDensity.compact,
      constraints: const BoxConstraints.tightFor(width: 40, height: 40),
      padding: EdgeInsets.zero,
      // A disabled hero star must still read as chosen: the button is
      // unpressable *because* it is already the hero, so dimming it would say
      // the opposite of what is true.
      style: color == null
          ? null
          : IconButton.styleFrom(disabledForegroundColor: color),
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
    required this.priceDisplay,
    required this.priceVariantId,
    required this.onPriceDisplay,
    required this.onPriceVariant,
    required this.onMove,
    required this.onRemove,
    this.onRefresh,
    this.refreshNotice,
  });

  final List<CuratorVariant> variants;
  final bool editable;
  final PriceDisplayMode priceDisplay;
  final String? priceVariantId;
  final ValueChanged<PriceDisplayMode> onPriceDisplay;
  final ValueChanged<String> onPriceVariant;
  final void Function(int from, int to) onMove;
  final ValueChanged<String> onRemove;

  /// Re-reads the options from the provider, when this caller may.
  final Future<void> Function()? onRefresh;

  /// What the last re-read did, or why it did nothing.
  final String? refreshNotice;

  /// Whether the options actually disagree about price.
  ///
  /// The choice is offered only then. A product whose options all cost the
  /// same has a price rather than a rule for picking one, and asking a curator
  /// to choose between three identical answers is a question with no content.
  bool get _pricesDiffer {
    final priced = variants
        .map((item) => item.price?.minorUnits)
        .nonNulls
        .toSet();
    return priced.length > 1;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(context.shapes.medium),
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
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
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 14),
          if (_pricesDiffer) ...[
            _PriceDisplayChoice(
              variants: variants,
              editable: editable,
              selected: priceDisplay,
              variantId: priceVariantId,
              onMode: onPriceDisplay,
              onVariant: onPriceVariant,
            ),
            const SizedBox(height: 18),
          ],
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
          // Offered whether or not options exist. A product imported while the
          // Dropshipping grant was lapsed has none at all and no other way to
          // get them; one whose options arrived without photographs may gain
          // them once the seller publishes some.
          if (onRefresh case final refresh?) ...[
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: () => unawaited(refresh()),
              icon: const Icon(Icons.sync_outlined, size: 18),
              label: Text(context.l10n.refreshVariants),
            ),
            const SizedBox(height: 6),
            Text(
              context.l10n.refreshVariantsHelp,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
          if (refreshNotice case final notice?) ...[
            const SizedBox(height: 10),
            SelectableText(
              notice,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ],
      ),
    );
  }
}

/// How a product with differently-priced options names its price.
///
/// Offered only where the options genuinely disagree, so every product that
/// shows this control has a real decision behind it. The amount is never typed
/// here: the server derives it, and a figure a curator entered by hand would
/// be wrong the first time a seller repriced one option.
class _PriceDisplayChoice extends StatelessWidget {
  const _PriceDisplayChoice({
    required this.variants,
    required this.editable,
    required this.selected,
    required this.variantId,
    required this.onMode,
    required this.onVariant,
  });

  final List<CuratorVariant> variants;
  final bool editable;
  final PriceDisplayMode selected;
  final String? variantId;
  final ValueChanged<PriceDisplayMode> onMode;
  final ValueChanged<String> onVariant;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final priced = variants.where((item) => item.price != null).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.priceDisplayTitle,
          style: Theme.of(context).textTheme.titleSmall,
        ),
        const SizedBox(height: 4),
        Text(
          l10n.priceDisplayBody,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 10),
        SegmentedButton<PriceDisplayMode>(
          selected: {selected},
          onSelectionChanged: editable
              ? (chosen) => onMode(chosen.first)
              : null,
          segments: [
            ButtonSegment(
              value: PriceDisplayMode.range,
              label: Text(l10n.priceDisplayRange),
            ),
            ButtonSegment(
              value: PriceDisplayMode.average,
              label: Text(l10n.priceDisplayAverage),
            ),
            ButtonSegment(
              value: PriceDisplayMode.variant,
              label: Text(l10n.priceDisplayVariant),
            ),
          ],
        ),
        if (selected == PriceDisplayMode.variant) ...[
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            isExpanded: true,
            initialValue: priced.any((item) => item.id == variantId)
                ? variantId
                : null,
            decoration: InputDecoration(labelText: l10n.priceDisplayPinned),
            items: [
              for (final item in priced)
                DropdownMenuItem(
                  value: item.id,
                  child: Text(
                    '${item.label} — '
                    '${item.price!.format(Localizations.localeOf(context).toLanguageTag())} '
                    '${item.price!.currency}',
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
            onChanged: editable
                ? (value) => value == null ? null : onVariant(value)
                : null,
          ),
        ],
      ],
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
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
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

/// Which category the product is filed under, as a change that can be made.
///
/// The list is the one the import form offers, so a product can be moved to
/// anywhere it could have been filed in the first place. Choosing is the whole
/// interaction: [onChanged] confirms and writes, because reclassifying clears
/// the specifications answered against the outgoing template and is not
/// something to leave sitting unsaved in a form.
///
/// While the categories are still loading the current one is shown alone, so
/// the field never renders empty over a product that certainly has a category.
class _Classification extends ConsumerWidget {
  const _Classification({
    required this.categoryId,
    required this.enabled,
    required this.onChanged,
  });

  final String categoryId;
  final bool enabled;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories =
        ref.watch(homeDiscoveryProvider).asData?.value.categories ??
        const <DiscoveryCategory>[];
    final known = categories.any((category) => category.id == categoryId);
    return DropdownButtonFormField<String>(
      isExpanded: true,
      initialValue: known ? categoryId : null,
      decoration: InputDecoration(
        labelText: context.l10n.draftCategoryLabel,
        helperText: context.l10n.reclassifyHelp,
        prefixIcon: const Icon(Icons.category_outlined),
      ),
      items: [
        for (final category in categories)
          DropdownMenuItem(
            value: category.id,
            child: Text(category.name, overflow: TextOverflow.ellipsis),
          ),
      ],
      onChanged: !enabled
          ? null
          : (value) {
              if (value != null && value != categoryId) onChanged(value);
            },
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
    required this.onCreate,
  });

  final List<ProductTag> tags;
  final Set<String> selected;
  final bool enabled;
  final void Function(String tagId, bool isSelected) onToggle;

  /// Adds a tag to the governed vocabulary, or null for a caller who may not.
  final ValueChanged<String>? onCreate;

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
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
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
        // The vocabulary stays governed — a curator still only chooses from
        // it. An administrator governs it, and had to leave the product to do
        // so; this is the same authority they already hold on `/admin/tags`,
        // offered where the gap is noticed.
        if (onCreate case final create?) ...[
          const SizedBox(height: 14),
          _NewTagField(enabled: enabled, onCreate: create),
        ],
      ],
    );
  }
}

/// Names a new catalogue tag without leaving the product.
class _NewTagField extends StatefulWidget {
  const _NewTagField({required this.enabled, required this.onCreate});

  final bool enabled;
  final ValueChanged<String> onCreate;

  @override
  State<_NewTagField> createState() => _NewTagFieldState();
}

class _NewTagFieldState extends State<_NewTagField> {
  final _name = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _name.text.trim();
    if (name.isEmpty) return;
    widget.onCreate(name);
    _name.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: TextField(
            controller: _name,
            enabled: widget.enabled,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _submit(),
            decoration: InputDecoration(
              labelText: context.l10n.newTagLabel,
              helperText: context.l10n.newTagHelp,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: FilledButton.tonalIcon(
            onPressed: widget.enabled ? _submit : null,
            icon: const Icon(Icons.add_rounded),
            label: Text(context.l10n.addTagAction),
          ),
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
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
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

  /// This language's controllers, as the shape a translation works on.
  _CopyFields get copy => (
    title: title,
    description: description,
    editorialReason: editorialReason,
    pros: pros,
    cons: cons,
    useCases: useCases,
  );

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
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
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
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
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
    this.onImprove,
  });

  final TextEditingController controller;
  final String label;
  final int lines;

  /// Offers an assisted rewrite of this one field, when there is one worth
  /// offering.
  final VoidCallback? onImprove;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      minLines: lines,
      maxLines: lines + 4,
      // Editorial content is authored in Arabic regardless of the interface
      // language, so the field keeps its own direction.
      textDirection: TextDirection.rtl,
      decoration: InputDecoration(
        labelText: label,
        alignLabelWithHint: true,
        suffixIcon: onImprove == null
            ? null
            : _ImproveButton(onPressed: onImprove),
      ),
    );
  }
}

/// Rewrites the field it sits in, and says so in words.
class _ImproveButton extends StatelessWidget {
  const _ImproveButton({required this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      icon: const Icon(Icons.auto_fix_high_outlined),
      tooltip: context.l10n.aiImproveField,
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
        borderRadius: BorderRadius.circular(context.shapes.large),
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

/// The six copy fields of one language, whichever half of the form holds them.
///
/// Arabic lives in the product's own columns and English in a translation row,
/// but a translation reads and writes the same six fields either way, so both
/// sides are handed to it in this one shape.
typedef _CopyFields = ({
  TextEditingController title,
  TextEditingController description,
  TextEditingController editorialReason,
  TextEditingController pros,
  TextEditingController cons,
  TextEditingController useCases,
});

/// What one side has written, as the `content` a translation request carries.
///
/// A blank field is left out rather than sent as an empty string, so the reply
/// mirrors only what there was to translate and cannot blank the other side.
Map<String, Object?> _copyContent(_CopyFields fields) {
  final pros = _lines(fields.pros.text);
  final cons = _lines(fields.cons.text);
  final useCases = _lines(fields.useCases.text);
  return <String, Object?>{
    if (fields.title.text.trim().isNotEmpty) 'title': fields.title.text.trim(),
    if (fields.description.text.trim().isNotEmpty)
      'description': fields.description.text.trim(),
    if (fields.editorialReason.text.trim().isNotEmpty)
      'editorial_reason': fields.editorialReason.text.trim(),
    if (pros.isNotEmpty) 'pros': pros,
    if (cons.isNotEmpty) 'cons': cons,
    if (useCases.isNotEmpty) 'use_cases': useCases,
  };
}

/// Writes a translated [content] into the side that asked for it.
///
/// A key the reply did not carry leaves that field exactly as the curator had
/// it, because a missing translation is not an instruction to erase anything.
void _applyCopy(_CopyFields fields, Map<String, Object?> content) {
  fields.title.text = aiText(content, 'title') ?? fields.title.text;
  fields.description.text =
      aiText(content, 'description') ?? fields.description.text;
  fields.editorialReason.text =
      aiText(content, 'editorial_reason') ?? fields.editorialReason.text;
  _applyLines(fields.pros, aiTextList(content, 'pros'));
  _applyLines(fields.cons, aiTextList(content, 'cons'));
  _applyLines(fields.useCases, aiTextList(content, 'use_cases'));
}

/// Whether an assistant actually answered with something for a copy field.
///
/// Used only to decide whether the reply is worth reporting as applied: an
/// absent key and an empty string both mean the model declined the field,
/// which is a legitimate answer and not a result.
bool _isWritten(Object? value) => switch (value) {
  final String text => text.trim().isNotEmpty,
  final List<Object?> items => items.isNotEmpty,
  _ => false,
};

/// Replaces a line-per-entry field, unless there is nothing to put in it.
void _applyLines(TextEditingController controller, List<String> lines) {
  if (lines.isNotEmpty) {
    controller.text = lines.join('\n');
  }
}
