import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/lookta_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/lookta_state_widgets.dart';
import '../application/admin_providers.dart';
import '../domain/catalog_governance_models.dart';
import 'admin_widgets.dart';

/// The editorial category hierarchy: create, edit, reorder, hide, delete.
class CatalogCategoriesPage extends ConsumerWidget {
  /// Creates the categories surface.
  const CatalogCategoriesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories = ref.watch(adminCategoriesProvider);
    return AdminPage(
      title: context.l10n.navCategories,
      description: context.l10n.categoriesBody,
      onRefresh: () async => ref.invalidate(adminCategoriesProvider),
      action: FilledButton.icon(
        onPressed: () => _edit(context, ref, null, const []),
        icon: const Icon(Icons.add),
        label: Text(context.l10n.addCategory),
      ),
      child: AdminAsync<List<CatalogCategory>>(
        value: categories,
        onRetry: () => ref.invalidate(adminCategoriesProvider),
        builder: (context, value) => value.isEmpty
            ? LooktaEmptyState(
                icon: Icons.category_outlined,
                title: context.l10n.categoriesEmptyTitle,
                body: context.l10n.categoriesEmptyBody,
              )
            : Column(
                children: [
                  for (final entry in categoryOutline(value))
                    Padding(
                      padding: EdgeInsetsDirectional.only(
                        start: entry.depth * 24.0,
                      ),
                      child: _CategoryRow(category: entry.category, all: value),
                    ),
                ],
              ),
      ),
    );
  }
}

class _CategoryRow extends ConsumerWidget {
  const _CategoryRow({required this.category, required this.all});

  final CatalogCategory category;
  final List<CatalogCategory> all;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Text(
          category.emoji ?? '•',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        title: Text(category.defaultName),
        subtitle: Text(
          '${category.slug} · ${context.l10n.sortOrderShort(category.sortOrder)}'
          '${category.isVisible ? '' : ' · ${context.l10n.hidden}'}',
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              tooltip: category.isVisible
                  ? context.l10n.hide
                  : context.l10n.show,
              icon: Icon(
                category.isVisible
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
              ),
              onPressed: () => _toggleVisible(context, ref),
            ),
            IconButton(
              tooltip: context.l10n.edit,
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => _edit(context, ref, category, all),
            ),
            IconButton(
              tooltip: context.l10n.delete,
              icon: Icon(Icons.delete_outline, color: context.lookta.danger),
              onPressed: () => _delete(context, ref),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _toggleVisible(BuildContext context, WidgetRef ref) async {
    final repository = ref.read(adminRepositoryProvider);
    if (repository == null) return;
    await runAdminAction(
      context,
      ref,
      () => repository.updateCategory(category.id, <String, Object?>{
        'is_visible': !category.isVisible,
      }),
      refresh: () => ref.invalidate(adminCategoriesProvider),
    );
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final repository = ref.read(adminRepositoryProvider);
    if (repository == null) return;
    final confirmed = await confirmAction(
      context,
      title: context.l10n.deleteCategory,
      // The category is referenced with `on delete restrict` by products,
      // templates, and child categories, so the server refuses while anything
      // depends on it. This only warns before asking.
      body: context.l10n.deleteCategoryConfirm,
      confirmLabel: context.l10n.delete,
      isDestructive: true,
    );
    if (!confirmed || !context.mounted) return;
    await runAdminAction(
      context,
      ref,
      () => repository.deleteCategory(category.id),
      refresh: () => ref.invalidate(adminCategoriesProvider),
    );
  }
}

Future<void> _edit(
  BuildContext context,
  WidgetRef ref,
  CatalogCategory? category,
  List<CatalogCategory> all,
) async {
  final repository = ref.read(adminRepositoryProvider);
  if (repository == null) return;
  final result = await showDialog<_CategoryDraft>(
    context: context,
    builder: (context) => _CategoryDialog(category: category, all: all),
  );
  if (result == null || !context.mounted) return;
  await runAdminAction(
    context,
    ref,
    () => category == null
        ? repository.createCategory(
            name: result.name,
            slug: result.slug,
            parentId: result.parentId,
            emoji: result.emoji,
            sortOrder: result.sortOrder,
          )
        : repository.updateCategory(category.id, <String, Object?>{
            'default_name': result.name,
            'slug': result.slug,
            'parent_id': result.parentId,
            'emoji': result.emoji,
            'sort_order': result.sortOrder,
          }),
    refresh: () => ref.invalidate(adminCategoriesProvider),
  );
}

class _CategoryDraft {
  const _CategoryDraft({
    required this.name,
    required this.slug,
    required this.sortOrder,
    this.parentId,
    this.emoji,
  });

  final String name;
  final String slug;
  final int sortOrder;
  final String? parentId;
  final String? emoji;
}

class _CategoryDialog extends StatefulWidget {
  const _CategoryDialog({required this.category, required this.all});

  final CatalogCategory? category;
  final List<CatalogCategory> all;

  @override
  State<_CategoryDialog> createState() => _CategoryDialogState();
}

class _CategoryDialogState extends State<_CategoryDialog> {
  late final _name = TextEditingController(
    text: widget.category?.defaultName ?? '',
  );
  late final _slug = TextEditingController(text: widget.category?.slug ?? '');
  late final _emoji = TextEditingController(text: widget.category?.emoji ?? '');
  late final _sortOrder = TextEditingController(
    text: '${widget.category?.sortOrder ?? 0}',
  );
  late String? _parentId = widget.category?.parentId;

  /// Whether the operator has taken the slug over from the generated one.
  late bool _slugEdited = widget.category != null;

  @override
  void dispose() {
    _name.dispose();
    _slug.dispose();
    _emoji.dispose();
    _sortOrder.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // A parent that would create a cycle is not offered, because the schema's
    // only guard is `parent_id <> id` and a deeper loop would be accepted.
    final parents = widget.all.where(
      (candidate) =>
          candidate.id != widget.category?.id &&
          (widget.category == null ||
              !wouldCycle(widget.all, widget.category!.id, candidate.id)),
    );
    return AlertDialog(
      title: Text(
        widget.category == null
            ? context.l10n.addCategory
            : context.l10n.editCategory,
      ),
      content: SingleChildScrollView(
        child: Column(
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
              decoration: InputDecoration(labelText: context.l10n.fieldSlug),
              onChanged: (_) => _slugEdited = true,
            ),
            TextField(
              controller: _emoji,
              decoration: InputDecoration(labelText: context.l10n.fieldEmoji),
            ),
            TextField(
              controller: _sortOrder,
              decoration: InputDecoration(
                labelText: context.l10n.fieldSortOrder,
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String?>(
              isExpanded: true,
              initialValue: _parentId,
              decoration: InputDecoration(labelText: context.l10n.fieldParent),
              items: [
                DropdownMenuItem(child: Text(context.l10n.noParent)),
                for (final candidate in parents)
                  DropdownMenuItem(
                    value: candidate.id,
                    child: Text(candidate.defaultName),
                  ),
              ],
              onChanged: (value) => setState(() => _parentId = value),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(context.l10n.cancel),
        ),
        FilledButton(
          onPressed: _name.text.trim().isEmpty ? null : _submit,
          child: Text(context.l10n.save),
        ),
      ],
    );
  }

  void _submit() {
    Navigator.of(context).pop(
      _CategoryDraft(
        name: _name.text.trim(),
        slug: slugify(_slug.text.trim().isEmpty ? _name.text : _slug.text),
        emoji: _emoji.text.trim().isEmpty ? null : _emoji.text.trim(),
        sortOrder: int.tryParse(_sortOrder.text.trim()) ?? 0,
        parentId: _parentId,
      ),
    );
  }
}
