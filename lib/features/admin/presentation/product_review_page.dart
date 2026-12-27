import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/lookta_tokens.dart';
import '../../../core/navigation/external_link.dart';
import '../../../core/transport/ai_contract.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/lookta_image.dart';
import '../../../shared/widgets/lookta_page.dart';
import '../../../shared/widgets/lookta_state_widgets.dart';
import '../../curator/domain/curator_models.dart';
import '../../curator/presentation/curator_widgets.dart';
import '../../operations/application/ai_provider.dart';
import '../application/admin_providers.dart';
import '../data/admin_repository.dart';
import '../domain/admin_models.dart';
import 'admin_widgets.dart';

/// Full review of one submission, in the order the specification reads it.
///
/// The order is deliberate: identity and provenance first, then the images,
/// then the words, then the numbers, then the judgement. An administrator who
/// scrolls straight to the buttons has still passed the evidence.
class ProductReviewPage extends ConsumerWidget {
  /// Creates the review surface.
  const ProductReviewPage({required this.productId, super.key});

  /// Product under review.
  final String productId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final review = ref.watch(adminProductProvider(productId));
    return Scaffold(
      appBar: AppBar(
        leading: const WorkspaceBackButton(fallback: '/admin/review'),
        title: Text(context.l10n.productReviewTitle),
      ),
      body: AdminAsync<ProductReviewData>(
        value: review,
        onRetry: () => ref.invalidate(adminProductProvider(productId)),
        builder: (context, value) => _Review(review: value),
      ),
    );
  }
}

class _Review extends ConsumerWidget {
  const _Review({required this.review});

  final ProductReviewData review;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final product = review.product;
    final summary = product.summary;
    final missing = product.missingContent(hasMedia: review.media.isNotEmpty);
    return AdminPage(
      title: summary.titleAr,
      description: context.l10n.reviewRevision(product.editorRevision),
      onRefresh: () async => ref.invalidate(adminProductProvider(summary.id)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Identity(product: product),
          if (review.media.isEmpty)
            AdminCard(
              title: context.l10n.reviewGalleryTitle,
              child: Text(context.l10n.reviewGalleryEmpty),
            )
          else
            _Gallery(media: review.media),
          if (missing.isNotEmpty) _MissingContent(missing: missing),
          _Editorial(product: product),
          _Numbers(product: product),
          if (review.specs.isNotEmpty) _Specifications(specs: review.specs),
          _Rating(product: product),
          _AiCheck(review: review),
          _Decisions(product: product),
        ],
      ),
    );
  }
}

class _Identity extends StatelessWidget {
  const _Identity({required this.product});

  final AdminProductDetail product;

  @override
  Widget build(BuildContext context) {
    final summary = product.summary;
    return AdminCard(
      title: context.l10n.reviewIdentityTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 10,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              StatusPill(status: summary.status),
              Text('${context.l10n.reviewCurator}: ${summary.ownerName}'),
              Text('${context.l10n.reviewCategory}: ${summary.categoryName}'),
            ],
          ),
          const SizedBox(height: 12),
          _Line(
            label: context.l10n.reviewSubmittedAt,
            value: _stamp(summary.submittedAt),
          ),
          _Line(
            label: context.l10n.reviewApprovedAt,
            value: _stamp(product.approvedAt),
          ),
          _Line(
            label: context.l10n.reviewRejectedAt,
            value: _stamp(product.rejectedAt),
          ),
          _Line(label: context.l10n.reviewSlug, value: summary.slug),
          _Line(
            label: context.l10n.reviewSourceProduct,
            value: product.aliProductId,
          ),
          if (product.sourceShopName case final shop?)
            _Line(label: context.l10n.reviewSeller, value: shop),
          const SizedBox(height: 8),
          _SourceLink(url: product.sourceUrl),
          if (product.rejectionNote case final note?) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Theme.of(
                  context,
                ).colorScheme.error.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text('${context.l10n.reviewLastFeedback}: $note'),
            ),
          ],
        ],
      ),
    );
  }

  static String _stamp(DateTime? value) =>
      value == null ? '—' : value.toString().split('.').first;
}

class _Gallery extends StatelessWidget {
  const _Gallery({required this.media});

  final List<CuratorMedia> media;

  @override
  Widget build(BuildContext context) {
    return AdminCard(
      title: context.l10n.reviewGalleryTitle,
      child: SizedBox(
        height: 168,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: media.length,
          separatorBuilder: (_, _) => const SizedBox(width: 12),
          itemBuilder: (context, index) {
            final image = media[index];
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 140,
                  height: 140,
                  child: image.sourceUrl == null
                      ? const ColoredBox(color: Colors.black12)
                      : LooktaImage.network(
                          image.sourceUrl!,
                          semanticLabel: context.l10n.reviewGalleryImage(
                            index + 1,
                          ),
                          borderRadius: BorderRadius.circular(14),
                          crop: image.crop,
                        ),
                ),
                const SizedBox(height: 4),
                Text(
                  image.isHero ? context.l10n.reviewHeroImage : '${index + 1}',
                  style: Theme.of(context).textTheme.labelSmall,
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _MissingContent extends StatelessWidget {
  const _MissingContent({required this.missing});

  final List<String> missing;

  @override
  Widget build(BuildContext context) {
    return AdminCard(
      title: context.l10n.reviewMissingTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.l10n.reviewMissingBody,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final item in missing)
                Chip(
                  avatar: Icon(
                    Icons.report_gmailerrorred_outlined,
                    size: 18,
                    color: context.semantics.warning,
                  ),
                  label: Text(_label(context, item)),
                ),
            ],
          ),
        ],
      ),
    );
  }

  static String _label(BuildContext context, String key) => switch (key) {
    'description' => context.l10n.missingDescription,
    'editorial_reason' => context.l10n.missingEditorialReason,
    'media' => context.l10n.missingMedia,
    'pros' => context.l10n.missingPros,
    'cons' => context.l10n.missingCons,
    'use_cases' => context.l10n.missingUseCases,
    'price' => context.l10n.missingPrice,
    'positive_feedback' => context.l10n.missingPositiveFeedback,
    'orders_30d' => context.l10n.missingOrders,
    _ => context.l10n.missingCuratorRating,
  };
}

class _Editorial extends StatelessWidget {
  const _Editorial({required this.product});

  final AdminProductDetail product;

  @override
  Widget build(BuildContext context) {
    return AdminCard(
      title: context.l10n.reviewEditorialTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (product.descriptionAr.isNotEmpty) ...[
            SelectableText(product.descriptionAr),
            const SizedBox(height: 12),
          ],
          if (product.editorialReasonAr.isNotEmpty) ...[
            Text(
              context.l10n.reviewRationale,
              style: Theme.of(context).textTheme.labelLarge,
            ),
            SelectableText(product.editorialReasonAr),
            const SizedBox(height: 12),
          ],
          _Bullets(title: context.l10n.reviewPros, items: product.pros),
          _Bullets(title: context.l10n.reviewCons, items: product.cons),
          _Bullets(title: context.l10n.reviewUseCases, items: product.useCases),
        ],
      ),
    );
  }
}

class _Bullets extends StatelessWidget {
  const _Bullets({required this.title, required this.items});

  final String title;
  final List<String> items;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.labelLarge),
          for (final item in items) Text('• $item'),
        ],
      ),
    );
  }
}

class _Numbers extends StatelessWidget {
  const _Numbers({required this.product});

  final AdminProductDetail product;

  @override
  Widget build(BuildContext context) {
    final summary = product.summary;
    // Kept as three separate, separately labelled figures. Positive feedback is
    // not a review score and 30-day orders are not sales the shopper made.
    return AdminCard(
      title: context.l10n.reviewSignalsTitle,
      child: Wrap(
        spacing: 28,
        runSpacing: 12,
        children: [
          _Signal(
            label: context.l10n.reviewPrice,
            value: summary.priceAmount == null
                ? '—'
                : '${summary.priceAmount} ${summary.priceCurrency ?? ''}',
          ),
          _Signal(
            label: context.l10n.signalPositiveFeedback,
            value: product.positiveFeedbackPercent == null
                ? '—'
                : '${product.positiveFeedbackPercent}%',
          ),
          _Signal(
            label: context.l10n.signalOrders30d,
            value: '${product.orders30d ?? '—'}',
          ),
        ],
      ),
    );
  }
}

class _Signal extends StatelessWidget {
  const _Signal({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(value, style: Theme.of(context).textTheme.titleLarge),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _Specifications extends StatelessWidget {
  const _Specifications({required this.specs});

  final List<ReviewedSpec> specs;

  @override
  Widget build(BuildContext context) {
    return AdminCard(
      title: context.l10n.reviewSpecificationsTitle,
      child: Column(
        children: [
          for (final spec in specs)
            _Line(
              label: spec.isCritical ? '${spec.label} *' : spec.label,
              value: spec.unit == null
                  ? spec.value
                  : '${spec.value} ${spec.unit}',
            ),
        ],
      ),
    );
  }
}

class _Rating extends ConsumerStatefulWidget {
  const _Rating({required this.product});

  final AdminProductDetail product;

  @override
  ConsumerState<_Rating> createState() => _RatingState();
}

class _RatingState extends ConsumerState<_Rating> {
  late final _rationale = TextEditingController(
    text: widget.product.adminRatingReason ?? '',
  );
  late double? _rating = widget.product.summary.adminRatingOverride;
  var _busy = false;

  @override
  void dispose() {
    _rationale.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final summary = widget.product.summary;
    return AdminCard(
      title: context.l10n.reviewRatingTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.l10n.reviewCuratorRating(
              summary.curatorRating?.toString() ?? '—',
            ),
          ),
          if (summary.adminRatingOverride != null)
            Text(
              context.l10n.reviewOverriddenBadge,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: context.semantics.warning,
              ),
            ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Slider(
                  value: _rating ?? 0,
                  max: 5,
                  divisions: 10,
                  label: (_rating ?? 0).toStringAsFixed(1),
                  onChanged: _busy
                      ? null
                      : (value) => setState(() => _rating = value),
                ),
              ),
              SizedBox(
                width: 48,
                child: Text(
                  _rating == null ? '—' : _rating!.toStringAsFixed(1),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ],
          ),
          TextField(
            controller: _rationale,
            decoration: InputDecoration(
              labelText: context.l10n.reviewRationaleLabel,
              helperText: context.l10n.reviewRationaleHelp,
            ),
            maxLines: 2,
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            children: [
              FilledButton(
                onPressed: _busy ? null : () => _save(_rating),
                child: Text(context.l10n.reviewSaveOverride),
              ),
              if (summary.adminRatingOverride != null)
                OutlinedButton(
                  onPressed: _busy ? null : () => _save(null),
                  child: Text(context.l10n.reviewClearOverride),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _save(double? rating) async {
    final repository = ref.read(adminRepositoryProvider);
    if (repository == null) return;
    setState(() => _busy = true);
    final productId = widget.product.summary.id;
    await runAdminAction(
      context,
      ref,
      () => repository.overrideRating(
        productId: productId,
        rating: rating,
        rationale: _rationale.text,
      ),
      refresh: () => ref
        ..invalidate(adminProductProvider(productId))
        ..invalidate(adminOverviewProvider),
      successMessage: context.l10n.reviewOverrideSaved,
    );
    if (mounted) setState(() => _busy = false);
  }
}

/// The assistant's advisory read of this submission.
///
/// Opt-in on purpose: a review an administrator can settle unaided should not
/// spend a model call to open. Nothing here gates anything — `review_product`
/// stays the only thing that moves a submission, and the decision controls
/// below are built without ever consulting this card's state.
class _AiCheck extends ConsumerStatefulWidget {
  const _AiCheck({required this.review});

  final ProductReviewData review;

  @override
  ConsumerState<_AiCheck> createState() => _AiCheckState();
}

class _AiCheckState extends ConsumerState<_AiCheck> {
  Map<String, Object?>? _result;
  String? _error;
  var _busy = false;

  @override
  Widget build(BuildContext context) {
    final result = _result;
    final findings = result == null
        ? const <Map<String, Object?>>[]
        : aiObjectList(result, 'findings');
    final summary = result == null ? null : aiText(result, 'summary');
    return AdminCard(
      title: context.l10n.aiReviewTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.l10n.aiAdvisory,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              OutlinedButton.icon(
                onPressed: _busy ? null : _run,
                icon: const Icon(Icons.auto_awesome_outlined),
                label: Text(
                  result == null && _error == null
                      ? context.l10n.aiReviewRun
                      : context.l10n.aiReviewRerun,
                ),
              ),
              if (_busy) ...[
                const SizedBox(width: 16),
                const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ],
            ],
          ),
          if (_error case final message?) ...[
            const SizedBox(height: 12),
            LooktaInlineError(message: message, contentRemainsAvailable: true),
          ],
          if (result != null) ...[
            const SizedBox(height: 12),
            if (result['block'] == true) const _BlockNotice(),
            if (summary != null) SelectableText(summary),
            for (final finding in findings)
              _Finding(
                severity: aiText(finding, 'severity') ?? 'info',
                message: aiText(finding, 'message'),
              ),
            if (summary == null && findings.isEmpty)
              Text(context.l10n.aiReviewNothing),
          ],
        ],
      ),
    );
  }

  Future<void> _run() async {
    // Riverpod rewraps whatever a provider throws, so the demo build's refusal
    // cannot be caught as the `AiException` it started as.
    final AiRepository assistant;
    try {
      assistant = ref.read(aiRepositoryProvider);
    } catch (_) {
      setState(() => _error = context.l10n.aiUnavailable);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final response = await assistant.assist(
        action: 'assist_review',
        productId: widget.review.product.summary.id,
        input: _facts,
      );
      if (mounted) setState(() => _result = response.result);
    } on AiException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// The submission as this page already read it, as facts rather than prose.
  Map<String, Object?> get _facts {
    final review = widget.review;
    final product = review.product;
    final summary = product.summary;
    return <String, Object?>{
      'title_ar': summary.titleAr,
      'category': summary.categoryName,
      'description_ar': product.descriptionAr,
      'editorial_reason_ar': product.editorialReasonAr,
      'pros': product.pros,
      'cons': product.cons,
      'use_cases': product.useCases,
      'price_amount': summary.priceAmount,
      'price_currency': summary.priceCurrency,
      'positive_feedback_percent': product.positiveFeedbackPercent,
      'orders_30d': product.orders30d,
      'image_count': review.media.length,
      'specifications': <String, String>{
        for (final spec in review.specs) spec.label: spec.value,
      },
      'missing': product.missingContent(hasMedia: review.media.isNotEmpty),
    };
  }
}

/// Says loudly that the assistant advised against approving, and that it is
/// still only advice.
class _BlockNotice extends StatelessWidget {
  const _BlockNotice();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.error.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.l10n.aiReviewBlockTitle,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: Theme.of(context).colorScheme.error,
            ),
          ),
          Text(context.l10n.aiReviewBlockBody),
        ],
      ),
    );
  }
}

class _Finding extends StatelessWidget {
  const _Finding({required this.severity, required this.message});

  final String severity;
  final String? message;

  @override
  Widget build(BuildContext context) {
    final text = message;
    if (text == null) return const SizedBox.shrink();
    final (icon, colour, label) = switch (severity) {
      'error' => (
        Icons.error_outline,
        Theme.of(context).colorScheme.error,
        context.l10n.aiSeverityError,
      ),
      'warning' => (
        Icons.warning_amber_rounded,
        context.semantics.warning,
        context.l10n.aiSeverityWarning,
      ),
      _ => (
        Icons.info_outline,
        Theme.of(context).colorScheme.onSurfaceVariant,
        context.l10n.aiSeverityInfo,
      ),
    };
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: colour),
          const SizedBox(width: 8),
          Expanded(child: Text('$label — $text')),
        ],
      ),
    );
  }
}

class _Decisions extends ConsumerStatefulWidget {
  const _Decisions({required this.product});

  final AdminProductDetail product;

  @override
  ConsumerState<_Decisions> createState() => _DecisionsState();
}

class _DecisionsState extends ConsumerState<_Decisions> {
  final _note = TextEditingController();
  var _busy = false;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final summary = widget.product.summary;
    final isPending = summary.status == ProductWorkflowStatus.pending;
    final isApproved = summary.status == ProductWorkflowStatus.approved;
    final isUnpublished = summary.status == ProductWorkflowStatus.unpublished;
    return AdminCard(
      title: context.l10n.reviewDecisionsTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _note,
            decoration: InputDecoration(
              labelText: context.l10n.reviewNoteLabel,
              helperText: context.l10n.reviewNoteHelp,
            ),
            maxLines: 3,
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              if (isPending)
                FilledButton.icon(
                  onPressed: _busy ? null : _approve,
                  icon: const Icon(Icons.check_rounded),
                  label: Text(context.l10n.reviewApprove),
                ),
              if (isPending || isApproved || isUnpublished)
                OutlinedButton.icon(
                  onPressed: _busy ? null : _reject,
                  icon: const Icon(Icons.undo_rounded),
                  label: Text(context.l10n.reviewReject),
                ),
              if (isApproved)
                OutlinedButton.icon(
                  onPressed: _busy ? null : _unpublish,
                  icon: const Icon(Icons.visibility_off_outlined),
                  label: Text(context.l10n.reviewUnpublish),
                ),
              if (isUnpublished)
                FilledButton.icon(
                  onPressed: _busy ? null : _republish,
                  icon: const Icon(Icons.publish_outlined),
                  label: Text(context.l10n.reviewRepublish),
                ),
              // An administrator satisfies `private.can_edit_product` for any
              // product, so direct correction is the curator editor itself
              // rather than a second, divergent form.
              TextButton.icon(
                onPressed: () => context.push('/curator/edit/${summary.id}'),
                icon: const Icon(Icons.edit_outlined),
                label: Text(context.l10n.reviewEditDirectly),
              ),
              TextButton.icon(
                onPressed: _busy ? null : _delete,
                icon: Icon(
                  Icons.delete_outline,
                  color: Theme.of(context).colorScheme.error,
                ),
                label: Text(context.l10n.reviewDelete),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _approve() => _run(
    (repository) => repository.reviewProduct(
      productId: widget.product.summary.id,
      approve: true,
    ),
    confirmTitle: context.l10n.reviewApprove,
    confirmBody: context.l10n.reviewApproveConfirm,
    confirmLabel: context.l10n.reviewApprove,
  );

  Future<void> _reject() {
    if (_note.text.trim().isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.reviewNoteRequired)));
      return Future.value();
    }
    final summary = widget.product.summary;
    // A pending submission is decided by `review_product`; anything already
    // published goes back through `set_product_publication`, so the two paths
    // never disagree about what is in the queue.
    return _run(
      (repository) => summary.status == ProductWorkflowStatus.pending
          ? repository.reviewProduct(
              productId: summary.id,
              approve: false,
              rejectionNote: _note.text,
            )
          : repository.setPublication(
              productId: summary.id,
              status: ProductWorkflowStatus.rejected,
              note: _note.text,
            ),
      confirmTitle: context.l10n.reviewReject,
      confirmBody: context.l10n.reviewRejectConfirm,
      confirmLabel: context.l10n.reviewReject,
      destructive: true,
    );
  }

  Future<void> _unpublish() => _run(
    (repository) => repository.setPublication(
      productId: widget.product.summary.id,
      status: ProductWorkflowStatus.unpublished,
    ),
    confirmTitle: context.l10n.reviewUnpublish,
    confirmBody: context.l10n.reviewUnpublishConfirm,
    confirmLabel: context.l10n.reviewUnpublish,
    destructive: true,
  );

  Future<void> _republish() => _run(
    (repository) => repository.setPublication(
      productId: widget.product.summary.id,
      status: ProductWorkflowStatus.approved,
    ),
    confirmTitle: context.l10n.reviewRepublish,
    confirmBody: context.l10n.reviewRepublishConfirm,
    confirmLabel: context.l10n.reviewRepublish,
  );

  Future<void> _delete() => _run(
    (repository) => repository.deleteProduct(widget.product.summary.id),
    confirmTitle: context.l10n.reviewDelete,
    confirmBody: context.l10n.reviewDeleteConfirm,
    confirmLabel: context.l10n.reviewDelete,
    destructive: true,
    leaveOnSuccess: true,
  );

  Future<void> _run(
    Future<void> Function(AdminRepository repository) action, {
    required String confirmTitle,
    required String confirmBody,
    required String confirmLabel,
    bool destructive = false,
    bool leaveOnSuccess = false,
  }) async {
    final repository = ref.read(adminRepositoryProvider);
    if (repository == null) return;
    final confirmed = await confirmAction(
      context,
      title: confirmTitle,
      body: confirmBody,
      confirmLabel: confirmLabel,
      isDestructive: destructive,
    );
    if (!confirmed || !mounted) return;
    setState(() => _busy = true);
    final productId = widget.product.summary.id;
    final succeeded = await runAdminAction(
      context,
      ref,
      () => action(repository),
      refresh: () => ref
        ..invalidate(adminProductProvider(productId))
        ..invalidate(adminOverviewProvider)
        ..invalidate(reviewQueueProvider)
        ..invalidate(adminProductsProvider(null)),
      successMessage: context.l10n.reviewDecisionRecorded,
    );
    if (!mounted) return;
    setState(() => _busy = false);
    // Only a delete asks to leave, and by then this page has nothing left to
    // render. Popping returns to whichever list opened it — both were just
    // invalidated above — and the products list is the fallback for a review
    // reached by deep link, which has nothing beneath it to pop to.
    if (succeeded && leaveOnSuccess) {
      if (context.canPop()) {
        context.pop();
      } else {
        context.go('/admin/products');
      }
    }
  }
}

/// The product's source address, openable and still readable in full.
///
/// A reviewer's first question about an import is what the seller's page
/// actually says, and the answer used to be a `SelectableText` they had to
/// copy and paste into a browser by hand. The address stays visible rather
/// than collapsing into the word "source": half of reviewing a link is seeing
/// where it points before following it.
///
/// This is the *source* URL, not an outbound affiliate destination — no click
/// is attributed and no commission is involved, so it opens directly instead
/// of going through `affiliate-link`.
class _SourceLink extends StatelessWidget {
  const _SourceLink({required this.url});

  final String url;

  @override
  Widget build(BuildContext context) {
    final isUsable = url.startsWith('https://');
    final target = isUsable ? Uri.tryParse(url) : null;
    final label = url.isEmpty ? context.l10n.reviewNoSource : url;
    final body = Row(
      children: [
        Icon(
          isUsable ? Icons.link : Icons.link_off,
          size: 18,
          color: isUsable
              ? context.semantics.success
              : Theme.of(context).colorScheme.error,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: target == null
                  ? null
                  : Theme.of(context).colorScheme.primary,
              decoration: target == null ? null : TextDecoration.underline,
            ),
          ),
        ),
        if (target != null)
          Icon(
            Icons.open_in_new_rounded,
            size: 16,
            color: Theme.of(context).colorScheme.primary,
          ),
      ],
    );
    // An unusable address is still shown, just not offered: wrapping it in a
    // dead `InkWell` would promise a tap that does nothing.
    if (target == null) return body;
    return Semantics(
      link: true,
      child: InkWell(
        onTap: () => openExternally(target),
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: body,
        ),
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 170,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          // Operational identifiers are selectable so they can be pasted into
          // a query or a provider console without retyping.
          Expanded(
            child: SelectableText(
              value,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}
