import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../../../shared/widgets/lookta_state_widgets.dart';
import '../application/admin_providers.dart';
import '../domain/catalog_governance_models.dart';
import 'admin_widgets.dart';

/// The shared tag vocabulary a curator assigns from but cannot add to.
class CatalogTagsPage extends ConsumerWidget {
  /// Creates the tags surface.
  const CatalogTagsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tags = ref.watch(adminTagsProvider);
    return AdminPage(
      title: context.l10n.navTags,
      description: context.l10n.tagsBody,
      onRefresh: () async => ref.invalidate(adminTagsProvider),
      action: FilledButton.icon(
        onPressed: () => _edit(context, ref, null),
        icon: const Icon(Icons.add),
        label: Text(context.l10n.addTag),
      ),
      child: AdminAsync<List<CatalogTag>>(
        value: tags,
        onRetry: () => ref.invalidate(adminTagsProvider),
        builder: (context, value) => value.isEmpty
            ? LooktaEmptyState(
                icon: Icons.sell_outlined,
                title: context.l10n.tagsEmptyTitle,
                body: context.l10n.tagsEmptyBody,
              )
            : Column(children: [for (final tag in value) _TagRow(tag: tag)]),
      ),
    );
  }
}

class _TagRow extends ConsumerWidget {
  const _TagRow({required this.tag});

  final CatalogTag tag;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        title: Text(tag.defaultName),
        subtitle: Text(
          '${tag.slug} · ${context.l10n.tagProductCount(tag.productCount)}',
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              tooltip: context.l10n.edit,
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => _edit(context, ref, tag),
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

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final repository = ref.read(adminRepositoryProvider);
    if (repository == null) return;
    final confirmed = await confirmAction(
      context,
      title: context.l10n.deleteTag,
      // `product_tags` cascades, so deleting a tag silently unassigns it
      // everywhere. The count in the confirmation is what makes that visible.
      body: context.l10n.deleteTagConfirm(tag.productCount),
      confirmLabel: context.l10n.delete,
      isDestructive: true,
    );
    if (!confirmed || !context.mounted) return;
    await runAdminAction(
      context,
      ref,
      () => repository.deleteTag(tag.id),
      refresh: () => ref.invalidate(adminTagsProvider),
    );
  }
}

Future<void> _edit(BuildContext context, WidgetRef ref, CatalogTag? tag) async {
  final repository = ref.read(adminRepositoryProvider);
  if (repository == null) return;
  final result = await showDialog<({String name, String slug})>(
    context: context,
    builder: (context) => _TagDialog(tag: tag),
  );
  if (result == null || !context.mounted) return;
  await runAdminAction(
    context,
    ref,
    () => tag == null
        ? repository.createTag(name: result.name, slug: result.slug)
        : repository.updateTag(tag.id, <String, Object?>{
            'default_name': result.name,
            'slug': result.slug,
          }),
    refresh: () => ref.invalidate(adminTagsProvider),
  );
}

class _TagDialog extends StatefulWidget {
  const _TagDialog({required this.tag});

  final CatalogTag? tag;

  @override
  State<_TagDialog> createState() => _TagDialogState();
}

class _TagDialogState extends State<_TagDialog> {
  late final _name = TextEditingController(text: widget.tag?.defaultName ?? '');
  late final _slug = TextEditingController(text: widget.tag?.slug ?? '');
  late bool _slugEdited = widget.tag != null;

  @override
  void dispose() {
    _name.dispose();
    _slug.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        widget.tag == null ? context.l10n.addTag : context.l10n.editTag,
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _name,
            decoration: InputDecoration(labelText: context.l10n.fieldName),
            onChanged: (value) {
              if (!_slugEdited) _slug.text = slugify(value);
            },
          ),
          TextField(
            controller: _slug,
            decoration: InputDecoration(
              labelText: context.l10n.fieldSlug,
              // A slug is a public filter value, so changing it changes a URL
              // somebody may already have shared.
              helperText: context.l10n.slugHelp,
            ),
            onChanged: (_) => _slugEdited = true,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(context.l10n.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop((
            name: _name.text.trim(),
            slug: slugify(_slug.text.trim().isEmpty ? _name.text : _slug.text),
          )),
          child: Text(context.l10n.save),
        ),
      ],
    );
  }
}
