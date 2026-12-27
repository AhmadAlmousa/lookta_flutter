import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/lookta_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/lookta_state_widgets.dart';
import '../../curator/domain/curator_models.dart';
import '../../curator/presentation/curator_widgets.dart';
import '../application/admin_providers.dart';
import '../data/admin_repository.dart';
import '../domain/admin_models.dart';
import 'admin_widgets.dart';

/// Every catalogue product, with filters and confirmed bulk moderation.
class AdminProductsPage extends ConsumerStatefulWidget {
  /// Creates the products list.
  const AdminProductsPage({this.initialStatus, super.key});

  /// Status the list opens filtered by, when a dashboard tile linked here.
  final ProductWorkflowStatus? initialStatus;

  @override
  ConsumerState<AdminProductsPage> createState() => _AdminProductsPageState();
}

class _AdminProductsPageState extends ConsumerState<AdminProductsPage> {
  late ProductWorkflowStatus? _status = widget.initialStatus;
  final _searchController = TextEditingController();
  final _noteController = TextEditingController();
  final _selected = <String>{};
  var _query = '';
  var _busy = false;
  List<BulkOutcome> _report = const [];

  @override
  void dispose() {
    _searchController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final products = ref.watch(adminProductsProvider(_status));
    return AdminPage(
      title: context.l10n.adminProductsTitle,
      description: context.l10n.adminProductsBody,
      onRefresh: () async => ref.invalidate(adminProductsProvider(_status)),
      child: AdminAsync<List<AdminProduct>>(
        value: products,
        onRetry: () => ref.invalidate(adminProductsProvider(_status)),
        builder: (context, value) => _body(context, value),
      ),
    );
  }

  Widget _body(BuildContext context, List<AdminProduct> products) {
    final needle = _query.trim().toLowerCase();
    final visible = products
        .where(
          (product) =>
              needle.isEmpty ||
              product.titleAr.toLowerCase().contains(needle) ||
              product.ownerName.toLowerCase().contains(needle) ||
              product.slug.contains(needle),
        )
        .toList(growable: false);
    final chosen = visible
        .where((product) => _selected.contains(product.id))
        .toList(growable: false);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: _searchController,
          decoration: InputDecoration(
            labelText: context.l10n.adminProductsSearch,
            prefixIcon: const Icon(Icons.search),
          ),
          onChanged: (value) => setState(() => _query = value),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ChoiceChip(
              selected: _status == null,
              onSelected: (_) => _setStatus(null),
              label: Text(context.l10n.statusAll),
            ),
            for (final candidate in ProductWorkflowStatus.values)
              if (candidate != ProductWorkflowStatus.unknown)
                ChoiceChip(
                  selected: _status == candidate,
                  onSelected: (_) => _setStatus(candidate),
                  label: Text(statusLabel(context, candidate)),
                ),
          ],
        ),
        const SizedBox(height: 20),
        if (chosen.isNotEmpty)
          _BulkBar(
            count: chosen.length,
            busy: _busy,
            noteController: _noteController,
            onApprove: () => _runBulk(chosen, _BulkAction.approve),
            onReject: () => _runBulk(chosen, _BulkAction.reject),
            onUnpublish: () => _runBulk(chosen, _BulkAction.unpublish),
            onDelete: () => _runBulk(chosen, _BulkAction.delete),
            onClear: () => setState(_selected.clear),
          ),
        BulkReport(outcomes: _report),
        if (visible.isEmpty)
          LooktaEmptyState(
            icon: Icons.inventory_2_outlined,
            title: context.l10n.adminProductsEmptyTitle,
            body: context.l10n.adminProductsEmptyBody,
          )
        else
          for (final product in visible)
            _ProductRow(
              product: product,
              selected: _selected.contains(product.id),
              onSelected: (value) => setState(() {
                if (value) {
                  _selected.add(product.id);
                } else {
                  _selected.remove(product.id);
                }
              }),
              onPinned: (value) => _setPinned(product, pinned: value),
            ),
      ],
    );
  }

  void _setStatus(ProductWorkflowStatus? status) => setState(() {
    _status = status;
    // Selection is scoped to what is on screen: keeping hidden rows selected
    // would make a bulk action touch products the operator cannot see.
    _selected.clear();
    _report = const [];
  });

  Future<void> _setPinned(AdminProduct product, {required bool pinned}) async {
    final repository = ref.read(adminRepositoryProvider);
    if (repository == null) return;
    await runAdminAction(
      context,
      ref,
      () => repository.setPinned(productId: product.id, pinned: pinned),
      refresh: () => ref.invalidate(adminProductsProvider(_status)),
    );
  }

  Future<void> _runBulk(List<AdminProduct> products, _BulkAction action) async {
    // Validated before the backend is looked up, so the refusal is the same
    // with or without a configured session.
    final note = _noteController.text.trim();
    if (action == _BulkAction.reject && note.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.reviewNoteRequired)));
      return;
    }
    final repository = ref.read(adminRepositoryProvider);
    if (repository == null) return;
    final capped = products.take(AdminRepository.bulkLimit).toList();
    final confirmed = await confirmAction(
      context,
      title: _label(context, action),
      body: context.l10n.bulkConfirmBody(capped.length),
      confirmLabel: _label(context, action),
      isDestructive: action != _BulkAction.approve,
    );
    if (!confirmed || !mounted) return;

    setState(() {
      _busy = true;
      _report = const [];
    });
    final outcomes = await repository.applyBulk(capped, (product) {
      return switch (action) {
        _BulkAction.approve => repository.reviewProduct(
          productId: product.id,
          approve: true,
        ),
        _BulkAction.reject =>
          product.status == ProductWorkflowStatus.pending
              ? repository.reviewProduct(
                  productId: product.id,
                  approve: false,
                  rejectionNote: note,
                )
              : repository.setPublication(
                  productId: product.id,
                  status: ProductWorkflowStatus.rejected,
                  note: note,
                ),
        _BulkAction.unpublish => repository.setPublication(
          productId: product.id,
          status: ProductWorkflowStatus.unpublished,
        ),
        _BulkAction.delete => repository.deleteProduct(product.id),
      };
    });
    if (!mounted) return;
    setState(() {
      _busy = false;
      _report = outcomes;
      _selected.clear();
    });
    ref
      ..invalidate(adminProductsProvider(_status))
      ..invalidate(adminOverviewProvider)
      ..invalidate(reviewQueueProvider);
  }

  static String _label(BuildContext context, _BulkAction action) =>
      switch (action) {
        _BulkAction.approve => context.l10n.reviewApprove,
        _BulkAction.reject => context.l10n.reviewReject,
        _BulkAction.unpublish => context.l10n.reviewUnpublish,
        _BulkAction.delete => context.l10n.reviewDelete,
      };
}

enum _BulkAction { approve, reject, unpublish, delete }

class _BulkBar extends StatelessWidget {
  const _BulkBar({
    required this.count,
    required this.busy,
    required this.noteController,
    required this.onApprove,
    required this.onReject,
    required this.onUnpublish,
    required this.onDelete,
    required this.onClear,
  });

  final int count;
  final bool busy;
  final TextEditingController noteController;
  final VoidCallback onApprove;
  final VoidCallback onReject;
  final VoidCallback onUnpublish;
  final VoidCallback onDelete;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return AdminCard(
      title: context.l10n.bulkSelected(count),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (count > AdminRepository.bulkLimit)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Text(
                context.l10n.bulkCapped(AdminRepository.bulkLimit),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: context.semantics.warning,
                ),
              ),
            ),
          TextField(
            controller: noteController,
            decoration: InputDecoration(
              labelText: context.l10n.reviewNoteLabel,
              helperText: context.l10n.bulkNoteHelp,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              FilledButton(
                onPressed: busy ? null : onApprove,
                child: Text(context.l10n.reviewApprove),
              ),
              OutlinedButton(
                onPressed: busy ? null : onReject,
                child: Text(context.l10n.reviewReject),
              ),
              OutlinedButton(
                onPressed: busy ? null : onUnpublish,
                child: Text(context.l10n.reviewUnpublish),
              ),
              TextButton(
                onPressed: busy ? null : onDelete,
                child: Text(context.l10n.reviewDelete),
              ),
              TextButton(
                onPressed: busy ? null : onClear,
                child: Text(context.l10n.bulkClear),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ProductRow extends StatelessWidget {
  const _ProductRow({
    required this.product,
    required this.selected,
    required this.onSelected,
    required this.onPinned,
  });

  final AdminProduct product;
  final bool selected;
  final ValueChanged<bool> onSelected;
  final ValueChanged<bool> onPinned;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: Checkbox(
          value: selected,
          onChanged: (value) => onSelected(value ?? false),
        ),
        title: Text(product.titleAr),
        subtitle: Wrap(
          spacing: 8,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            StatusPill(status: product.status),
            Text(product.ownerName),
            Text(product.categoryName),
            if (product.adminRatingOverride != null)
              Text(
                context.l10n.reviewOverriddenBadge,
                style: TextStyle(color: context.semantics.warning),
              ),
            if (product.hasDrift)
              Text(
                context.l10n.driftBadge,
                style: TextStyle(color: context.semantics.warning),
              ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              tooltip: product.isPinned
                  ? context.l10n.unpinProduct
                  : context.l10n.pinProduct,
              icon: Icon(
                product.isPinned ? Icons.push_pin : Icons.push_pin_outlined,
              ),
              onPressed: () => onPinned(!product.isPinned),
            ),
            IconButton(
              tooltip: context.l10n.productReviewTitle,
              icon: const Icon(Icons.chevron_right),
              onPressed: () => context.push('/admin/review/${product.id}'),
            ),
          ],
        ),
      ),
    );
  }
}
