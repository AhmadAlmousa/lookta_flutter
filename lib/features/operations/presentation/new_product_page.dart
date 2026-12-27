import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/domain/app_failure.dart';
import '../../../core/incoming_share/incoming_share_coordinator.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/lookta_content_widgets.dart';
import '../../../shared/widgets/lookta_page.dart';
import '../../../shared/widgets/lookta_state_widgets.dart';
import '../../catalog/application/discovery_providers.dart';
import '../../catalog/domain/discovery_models.dart';
import '../../curator/application/curator_providers.dart';
import '../../curator/domain/curator_models.dart';
import '../../curator/presentation/curator_widgets.dart';
import '../application/ali_ingest_provider.dart';

/// First curator ingest step for a shared or pasted AliExpress URL.
class NewProductPage extends ConsumerStatefulWidget {
  /// Creates the source-ingest page.
  const NewProductPage({this.initialUrl, super.key});

  /// Optional safe URL supplied by the platform share sheet.
  final String? initialUrl;

  @override
  ConsumerState<NewProductPage> createState() => _NewProductPageState();
}

class _NewProductPageState extends ConsumerState<NewProductPage> {
  late final TextEditingController _urlController;
  String? _submittedUrl;
  String? _localError;

  @override
  void initState() {
    super.initState();
    _urlController = TextEditingController(text: widget.initialUrl);
    if (IncomingShareCoordinator.extractAliExpressUri(widget.initialUrl) !=
        null) {
      _submittedUrl = widget.initialUrl;
    }
  }

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  void _submit() {
    final uri = IncomingShareCoordinator.extractAliExpressUri(
      _urlController.text,
    );
    setState(() {
      _localError = uri == null ? context.l10n.aliUrlInvalid : null;
      _submittedUrl = uri?.toString();
    });
  }

  @override
  Widget build(BuildContext context) {
    final preview = _submittedUrl == null
        ? null
        : ref.watch(aliIngestProvider(_submittedUrl!));
    return Scaffold(
      appBar: AppBar(
        leading: const WorkspaceBackButton(fallback: '/curator'),
        title: Text(context.l10n.newProduct),
      ),
      body: SingleChildScrollView(
        child: LooktaPage(
          maxWidth: 760,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.l10n.sourceInputTitle,
                style: Theme.of(context).textTheme.headlineLarge,
              ),
              const SizedBox(height: 12),
              Text(
                context.l10n.sourceInputBody,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 28),
              TextField(
                controller: _urlController,
                keyboardType: TextInputType.url,
                textInputAction: TextInputAction.done,
                autocorrect: false,
                enableSuggestions: false,
                decoration: InputDecoration(
                  labelText: context.l10n.aliExpressUrl,
                  hintText: 'https://www.aliexpress.com/item/…',
                  errorText: _localError,
                  prefixIcon: const Icon(Icons.link),
                ),
                onSubmitted: (_) => _submit(),
              ),
              const SizedBox(height: 18),
              FilledButton.icon(
                onPressed: _submit,
                icon: const Icon(Icons.travel_explore),
                label: Text(context.l10n.fetchSource),
              ),
              const SizedBox(height: 30),
              if (preview case AsyncData(:final value)) ...[
                _PreviewCard(preview: value),
                const SizedBox(height: 22),
                _DraftForm(preview: value),
              ] else if (preview case AsyncError(:final error))
                LooktaInlineError(
                  message: error is AliIngestException
                      ? error.message
                      : context.l10n.sourceFetchFailed,
                  onRetry: () {
                    ref.invalidate(aliIngestProvider(_submittedUrl!));
                  },
                )
              else if (preview case AsyncLoading())
                const LooktaSkeleton(expand: true, height: 220),
            ],
          ),
        ),
      ),
    );
  }
}

/// Turns a validated source preview into a durable draft.
///
/// The category is the only decision the curator must make here: everything
/// else in the draft comes from the server-validated source facts, and the
/// editorial content is written afterwards in the editor.
class _DraftForm extends ConsumerStatefulWidget {
  const _DraftForm({required this.preview});

  final AliIngestPreview preview;

  @override
  ConsumerState<_DraftForm> createState() => _DraftFormState();
}

class _DraftFormState extends ConsumerState<_DraftForm> {
  String? _categoryId;
  var _busy = false;
  String? _serverDetail;

  /// The draft this import collided with, when the curator already owns one.
  ///
  /// Held so the refusal can offer the way out rather than only describe it:
  /// re-importing a product is nearly always someone returning to work they
  /// started, and the useful answer is the draft itself.
  String? _existingProductId;

  Future<void> _create() async {
    final repository = ref.read(curatorRepositoryProvider);
    final categoryId = _categoryId;
    if (repository == null || categoryId == null) {
      return;
    }
    final preview = widget.preview;
    setState(() {
      _busy = true;
      _serverDetail = null;
      _existingProductId = null;
    });
    try {
      final draft = await repository.createDraft(
        slug: draftSlug(
          sourceTitle: preview.sourceTitle,
          aliProductId: preview.productId,
        ),
        categoryId: categoryId,
        // The provider title is a placeholder the curator rewrites in Arabic;
        // the column still requires something, so an untitled source gets a
        // labelled stand-in rather than a fabricated name.
        titleAr: preview.sourceTitle?.trim().isNotEmpty ?? false
            ? preview.sourceTitle!.trim()
            : context.l10n.draftSourceTitleFallback,
        aliProductId: preview.productId,
        sourceUrl: preview.canonicalUrl,
        media: preview.media,
        variants: preview.variants,
        sourcePayload: preview.sourcePayload,
        priceAmount: preview.priceAmount,
        priceCurrency: preview.priceCurrency,
        positiveFeedbackPercent: preview.positiveFeedbackPercent,
        orders30d: preview.orders30d,
        marketplaceRating: preview.marketplaceRating,
        marketplaceReviewCount: preview.marketplaceReviewCount,
      );
      ref.invalidate(ownedProductsProvider);
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.draftCreated)));
      // Replaces rather than stacks: the draft exists now, so going back to
      // the form that created it would only offer to create it again.
      context.pushReplacement('/curator/edit/${draft.id}');
    } on AppFailure catch (failure) {
      if (mounted) {
        setState(() {
          _serverDetail = failure.message;
          _existingProductId = alreadyImportedProductId(failure);
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(curatorFailureMessage(context, failure))),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final categories =
        ref.watch(homeDiscoveryProvider).asData?.value.categories ??
        const <DiscoveryCategory>[];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DropdownButtonFormField<String>(
          initialValue: _categoryId,
          isExpanded: true,
          decoration: InputDecoration(
            labelText: context.l10n.draftCategoryLabel,
            helperText: context.l10n.draftCategoryRequired,
          ),
          items: [
            for (final category in categories)
              DropdownMenuItem(
                value: category.id,
                child: Text(category.name, overflow: TextOverflow.ellipsis),
              ),
          ],
          onChanged: _busy
              ? null
              : (value) => setState(() => _categoryId = value),
        ),
        const SizedBox(height: 12),
        LooktaOperationalText(
          context.l10n.draftSlugPreview(
            draftSlug(
              sourceTitle: widget.preview.sourceTitle,
              aliProductId: widget.preview.productId,
            ),
          ),
        ),
        const SizedBox(height: 18),
        FilledButton.icon(
          onPressed: _busy || _categoryId == null ? null : _create,
          icon: const Icon(Icons.note_add_outlined),
          label: Text(context.l10n.createDraftAction),
        ),
        if (_serverDetail case final detail?) ...[
          const SizedBox(height: 16),
          LooktaOperationalText(detail),
        ],
        if (_existingProductId case final productId?) ...[
          const SizedBox(height: 12),
          OutlinedButton.icon(
            // Replaces rather than stacks, for the same reason a successful
            // creation does: the form behind this one only offers to make the
            // draft that already exists.
            onPressed: () =>
                context.pushReplacement('/curator/edit/$productId'),
            icon: const Icon(Icons.edit_note_outlined),
            label: Text(context.l10n.openExistingDraft),
          ),
        ],
      ],
    );
  }
}

class _PreviewCard extends StatelessWidget {
  const _PreviewCard({required this.preview});

  final AliIngestPreview preview;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.verified_outlined),
                const SizedBox(width: 10),
                Text(
                  context.l10n.sourcePreview,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ],
            ),
            const SizedBox(height: 18),
            SelectableText(
              preview.sourceTitle ?? context.l10n.sourceTitleMissing,
            ),
            const SizedBox(height: 12),
            LooktaOperationalText(
              context.l10n.sourceProductId(preview.productId),
            ),
            Text(context.l10n.sourceMediaCount(preview.mediaCount)),
            const SizedBox(height: 18),
            Text(
              context.l10n.humanReviewRequired,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
