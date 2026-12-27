import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/lookta_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/lookta_page.dart';
import '../../../shared/widgets/lookta_state_widgets.dart';
import '../application/admin_providers.dart';
import '../domain/admin_models.dart';
import '../domain/catalog_governance_models.dart';
import 'admin_widgets.dart';

/// Editorial collections: create, hide, edit membership, delete.
class CatalogCollectionsPage extends ConsumerWidget {
  /// Creates the collections surface.
  const CatalogCollectionsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final collections = ref.watch(adminCollectionsProvider);
    return AdminPage(
      title: context.l10n.navCollections,
      description: context.l10n.collectionsBody,
      onRefresh: () async => ref.invalidate(adminCollectionsProvider),
      action: FilledButton.icon(
        onPressed: () => _create(context, ref),
        icon: const Icon(Icons.add),
        label: Text(context.l10n.addCollection),
      ),
      child: AdminAsync<List<CatalogCollection>>(
        value: collections,
        onRetry: () => ref.invalidate(adminCollectionsProvider),
        builder: (context, value) => value.isEmpty
            ? LooktaEmptyState(
                icon: Icons.collections_outlined,
                title: context.l10n.collectionsEmptyTitle,
                body: context.l10n.collectionsEmptyBody,
              )
            : Column(
                children: [
                  for (final collection in value)
                    _CollectionRow(collection: collection),
                ],
              ),
      ),
    );
  }
}

class _CollectionRow extends ConsumerWidget {
  const _CollectionRow({required this.collection});

  final CatalogCollection collection;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        title: Text(collection.defaultTitle),
        subtitle: Text(
          '${collection.slug} · '
          '${context.l10n.collectionMemberCount(collection.memberCount)}'
          '${collection.isActive ? '' : ' · ${context.l10n.hidden}'}',
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              tooltip: collection.isActive
                  ? context.l10n.hide
                  : context.l10n.show,
              icon: Icon(
                collection.isActive
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
              ),
              onPressed: () => _toggle(context, ref),
            ),
            IconButton(
              tooltip: context.l10n.edit,
              icon: const Icon(Icons.edit_outlined),
              onPressed: () =>
                  context.push('/admin/collections/${collection.id}'),
            ),
            IconButton(
              tooltip: context.l10n.delete,
              icon: Icon(
                Icons.delete_outline,
                color: Theme.of(context).colorScheme.error,
              ),
              onPressed: () => _delete(context, ref),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _toggle(BuildContext context, WidgetRef ref) async {
    final repository = ref.read(adminRepositoryProvider);
    if (repository == null) return;
    await runAdminAction(
      context,
      ref,
      () => repository.updateCollection(collection.id, <String, Object?>{
        'is_active': !collection.isActive,
      }),
      refresh: () => ref.invalidate(adminCollectionsProvider),
    );
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final repository = ref.read(adminRepositoryProvider);
    if (repository == null) return;
    final confirmed = await confirmAction(
      context,
      title: context.l10n.deleteCollection,
      body: context.l10n.deleteCollectionConfirm(collection.memberCount),
      confirmLabel: context.l10n.delete,
      isDestructive: true,
    );
    if (!confirmed || !context.mounted) return;
    await runAdminAction(
      context,
      ref,
      () => repository.deleteCollection(collection.id),
      refresh: () => ref.invalidate(adminCollectionsProvider),
    );
  }
}

Future<void> _create(BuildContext context, WidgetRef ref) async {
  final repository = ref.read(adminRepositoryProvider);
  if (repository == null) return;
  final title = TextEditingController();
  final saved = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(context.l10n.addCollection),
      content: TextField(
        controller: title,
        decoration: InputDecoration(labelText: context.l10n.fieldTitle),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(context.l10n.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(context.l10n.save),
        ),
      ],
    ),
  );
  if (saved == true && context.mounted) {
    await runAdminAction(
      context,
      ref,
      () => repository.createCollection(
        title: title.text.trim(),
        slug: slugify(title.text),
      ),
      refresh: () => ref.invalidate(adminCollectionsProvider),
    );
  }
  title.dispose();
}

/// One collection's identity and membership.
class CollectionEditorPage extends ConsumerStatefulWidget {
  /// Creates the collection editor.
  const CollectionEditorPage({required this.collectionId, super.key});

  /// Collection being edited.
  final String collectionId;

  @override
  ConsumerState<CollectionEditorPage> createState() =>
      _CollectionEditorPageState();
}

class _CollectionEditorPageState extends ConsumerState<CollectionEditorPage> {
  final _search = TextEditingController();
  List<AdminProduct> _results = const [];
  var _searching = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final collections = ref.watch(adminCollectionsProvider);
    final members = ref.watch(
      adminCollectionMembersProvider(widget.collectionId),
    );
    final collection = collections.asData?.value
        .where((candidate) => candidate.id == widget.collectionId)
        .firstOrNull;
    return Scaffold(
      appBar: AppBar(
        leading: const WorkspaceBackButton(fallback: '/admin/collections'),
        title: Text(context.l10n.navCollections),
      ),
      body: AdminPage(
        title: collection?.defaultTitle ?? context.l10n.navCollections,
        description: collection?.slug,
        onRefresh: () async =>
            ref.invalidate(adminCollectionMembersProvider(widget.collectionId)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AdminCard(
              title: context.l10n.collectionMembersTitle,
              child: AdminAsync<List<CollectionMember>>(
                value: members,
                onRetry: () => ref.invalidate(
                  adminCollectionMembersProvider(widget.collectionId),
                ),
                builder: (context, value) => value.isEmpty
                    ? Text(context.l10n.collectionNoMembers)
                    : Column(
                        children: [
                          for (final member in value)
                            ListTile(
                              contentPadding: EdgeInsets.zero,
                              title: Text(member.title),
                              // Public collection reads exclude non-approved
                              // products even when membership remains, so a
                              // withdrawn member is named rather than hidden.
                              subtitle: member.isPubliclyVisible
                                  ? null
                                  : Text(
                                      context.l10n.collectionMemberHidden(
                                        member.status,
                                      ),
                                      style: TextStyle(
                                        color: context.semantics.warning,
                                      ),
                                    ),
                              trailing: IconButton(
                                icon: const Icon(Icons.remove_circle_outline),
                                tooltip: context.l10n.remove,
                                onPressed: () => _remove(member.productId),
                              ),
                            ),
                        ],
                      ),
              ),
            ),
            AdminCard(
              title: context.l10n.collectionAddTitle,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: _search,
                    decoration: InputDecoration(
                      labelText: context.l10n.collectionSearchApproved,
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.arrow_forward),
                        onPressed: _runSearch,
                      ),
                    ),
                    onSubmitted: (_) => _runSearch(),
                  ),
                  if (_searching)
                    const Padding(
                      padding: EdgeInsets.only(top: 12),
                      child: LooktaSkeleton(height: 60),
                    ),
                  for (final product in _results)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(product.titleAr),
                      subtitle: Text(product.ownerName),
                      trailing: IconButton(
                        icon: const Icon(Icons.add_circle_outline),
                        tooltip: context.l10n.add,
                        onPressed: () =>
                            _add(product.id, members.asData?.value.length ?? 0),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _runSearch() async {
    final repository = ref.read(adminRepositoryProvider);
    if (repository == null) return;
    setState(() => _searching = true);
    final found = await repository.searchApprovedProducts(_search.text);
    if (!mounted) return;
    setState(() {
      _results = found;
      _searching = false;
    });
  }

  Future<void> _add(String productId, int position) async {
    final repository = ref.read(adminRepositoryProvider);
    if (repository == null) return;
    await runAdminAction(
      context,
      ref,
      () => repository.addCollectionMember(
        collectionId: widget.collectionId,
        productId: productId,
        sortOrder: position,
      ),
      refresh: () => ref
        ..invalidate(adminCollectionMembersProvider(widget.collectionId))
        ..invalidate(adminCollectionsProvider),
    );
  }

  Future<void> _remove(String productId) async {
    final repository = ref.read(adminRepositoryProvider);
    if (repository == null) return;
    await runAdminAction(
      context,
      ref,
      () => repository.removeCollectionMember(
        collectionId: widget.collectionId,
        productId: productId,
      ),
      refresh: () => ref
        ..invalidate(adminCollectionMembersProvider(widget.collectionId))
        ..invalidate(adminCollectionsProvider),
    );
  }
}
