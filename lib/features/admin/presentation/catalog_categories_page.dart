import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/domain/app_failure.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/lookta_emoji_picker.dart';
import '../../../shared/widgets/lookta_state_widgets.dart';
import '../../curator/presentation/curator_widgets.dart';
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
        // The empty literal this used to pass here was the parent dropdown
        // bug an operator would actually see: every new category offered no
        // parent to choose, no matter how many already existed.
        onPressed: () =>
            _edit(context, ref, null, categories.asData?.value ?? const []),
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
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.l10n.dragToReorderHint,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _CategorySiblings(
                    parentId: null,
                    depth: 0,
                    groups: categoryGroups(value),
                    all: value,
                  ),
                ],
              ),
      ),
    );
  }
}

/// One set of category siblings, reorderable among themselves.
///
/// Recursive rather than one flat list: dragging a category can only ever
/// change the `sort_order` of its own siblings, so each parent's children are
/// their own [ReorderableListView] nested under that parent's row.
class _CategorySiblings extends ConsumerWidget {
  const _CategorySiblings({
    required this.parentId,
    required this.depth,
    required this.groups,
    required this.all,
  });

  final String? parentId;
  final int depth;
  final Map<String?, List<CatalogCategory>> groups;
  final List<CatalogCategory> all;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final siblings = groups[parentId] ?? const <CatalogCategory>[];
    if (siblings.isEmpty) return const SizedBox.shrink();
    return ReorderableListView(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      buildDefaultDragHandles: false,
      onReorderItem: (oldIndex, newIndex) =>
          _reorder(context, ref, siblings, oldIndex, newIndex),
      children: [
        for (var i = 0; i < siblings.length; i++)
          Padding(
            key: ValueKey(siblings[i].id),
            padding: EdgeInsetsDirectional.only(start: depth * 24.0),
            child: Column(
              children: [
                _CategoryRow(category: siblings[i], all: all, dragIndex: i),
                _CategorySiblings(
                  parentId: siblings[i].id,
                  depth: depth + 1,
                  groups: groups,
                  all: all,
                ),
              ],
            ),
          ),
      ],
    );
  }

  Future<void> _reorder(
    BuildContext context,
    WidgetRef ref,
    List<CatalogCategory> siblings,
    int oldIndex,
    int newIndex,
  ) async {
    final repository = ref.read(adminRepositoryProvider);
    if (repository == null) return;
    final sortOrders = reorderedSortOrders(
      siblings,
      oldIndex,
      newIndex,
      (category) => category.id,
    );
    await runAdminAction(
      context,
      ref,
      () => repository.reorderCategories(sortOrders),
      refresh: () => ref.invalidate(adminCategoriesProvider),
    );
  }
}

class _CategoryRow extends ConsumerWidget {
  const _CategoryRow({
    required this.category,
    required this.all,
    required this.dragIndex,
  });

  final CatalogCategory category;
  final List<CatalogCategory> all;

  /// This row's position among its own siblings, for the drag handle.
  final int dragIndex;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: ReorderableDragStartListener(
          index: dragIndex,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.drag_indicator,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: 8),
              Text(
                category.emoji ?? '•',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ],
          ),
        ),
        title: Text(category.defaultName),
        subtitle: Text(
          [
            category.slug,
            ?category.translations['en'],
            if (!category.isVisible) context.l10n.hidden,
          ].join(' · '),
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

  /// Deletes the category, or explains precisely why it cannot be deleted.
  ///
  /// The dependents are counted *before* asking rather than after refusing.
  /// Products, templates, subcategories, and homepage sections all reference a
  /// category with `on delete restrict`, so the delete used to be offered,
  /// accepted, and then answered with one sentence saying it could not be
  /// completed — which named neither what was in the way nor what to do about
  /// it. Counting first turns the same refusal into a list of work.
  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final repository = ref.read(adminRepositoryProvider);
    if (repository == null) return;
    final CategoryDependents dependents;
    try {
      dependents = await repository.fetchCategoryDependents(category.id);
    } on AppFailure catch (failure) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(curatorFailureMessage(context, failure))),
      );
      return;
    }
    if (!context.mounted) return;
    if (dependents.isBlocking) {
      await showDialog<void>(
        context: context,
        builder: (context) => _CategoryInUseDialog(dependents: dependents),
      );
      return;
    }
    final confirmed = await confirmAction(
      context,
      title: context.l10n.deleteCategory,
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

/// Names everything standing between a category and its deletion.
class _CategoryInUseDialog extends StatelessWidget {
  const _CategoryInUseDialog({required this.dependents});

  final CategoryDependents dependents;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final reasons = <String>[
      if (dependents.products > 0)
        l10n.categoryInUseProducts(dependents.products),
      if (dependents.templates > 0)
        l10n.categoryInUseTemplates(dependents.templates),
      if (dependents.subcategories > 0)
        l10n.categoryInUseSubcategories(dependents.subcategories),
      if (dependents.homepageSections > 0)
        l10n.categoryInUseSections(dependents.homepageSections),
    ];
    return AlertDialog(
      title: Text(l10n.categoryInUseTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.categoryInUseBody),
            const SizedBox(height: 14),
            for (final reason in reasons)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.link_rounded,
                      size: 18,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 10),
                    Expanded(child: Text(reason)),
                  ],
                ),
              ),
            const SizedBox(height: 4),
            // Offered because it is almost always what was actually wanted:
            // taking a category off the catalogue does not require unpicking
            // everything filed under it.
            Text(
              l10n.categoryHideInstead,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
      actions: [
        FilledButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.close),
        ),
      ],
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
  await runAdminAction(context, ref, () async {
    final categoryId = category == null
        ? await repository.createCategory(
            name: result.name,
            slug: result.slug,
            parentId: result.parentId,
            emoji: result.emoji,
            sortOrder: nextSortOrder([
              for (final sibling in all)
                if (sibling.parentId == result.parentId) sibling.sortOrder,
            ]),
          )
        : category.id;
    if (category != null) {
      await repository.updateCategory(category.id, <String, Object?>{
        'default_name': result.name,
        'slug': result.slug,
        'parent_id': result.parentId,
        'emoji': result.emoji,
      });
    }
    await repository.saveCategoryTranslation(categoryId, result.nameEnglish);
  }, refresh: () => ref.invalidate(adminCategoriesProvider));
}

class _CategoryDraft {
  const _CategoryDraft({
    required this.name,
    required this.slug,
    this.parentId,
    this.emoji,
    this.nameEnglish,
  });

  final String name;
  final String slug;
  final String? parentId;
  final String? emoji;
  final String? nameEnglish;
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
  late final _nameEnglish = TextEditingController(
    text: widget.category?.translations['en'] ?? '',
  );
  late final _slug = TextEditingController(text: widget.category?.slug ?? '');
  late String? _emoji = widget.category?.emoji;
  late String? _parentId = widget.category?.parentId;

  /// Whether the slug has been typed into rather than derived from the name.
  ///
  /// Once an administrator edits it, the name no longer overwrites it: the
  /// slug is the public address and taking it back would be surprising.
  var _slugEdited = false;

  bool get _isNew => widget.category == null;

  /// Slugs already taken, so a generated one does not collide before saving.
  Set<String> get _takenSlugs => {
    for (final candidate in widget.all)
      if (candidate.id != widget.category?.id) candidate.slug,
  };

  @override
  void dispose() {
    _name.dispose();
    _nameEnglish.dispose();
    _slug.dispose();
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
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _name,
              decoration: InputDecoration(labelText: context.l10n.fieldName),
              onChanged: (value) {
                // The Save button below only rebuilds when this widget does.
                setState(() {
                  if (_isNew && !_slugEdited) _slug.text = _suggestedSlug();
                });
              },
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _nameEnglish,
              decoration: InputDecoration(
                labelText: context.l10n.categoryNameEnglish,
                // The address a new category will get, shown rather than
                // offered. It is derived from this field, so it belongs under
                // it: an administrator can still see the collision that
                // `uniqueSlug` resolved without being asked to author one.
                helperText: _isNew
                    ? context.l10n.draftSlugPreview(_suggestedSlug())
                    : null,
              ),
              // The English name is the address: a romanized Arabic name makes
              // a far worse public URL than the English one already being
              // typed beside it.
              onChanged: (_) => setState(() {
                if (_isNew && !_slugEdited) _slug.text = _suggestedSlug();
              }),
            ),
            // Only offered once the category exists. A new category has no
            // shared URL to preserve, so the address is derived and the
            // question is not worth asking; an existing one does, and changing
            // it is a deliberate act that needs the field.
            if (!_isNew) ...[
              const SizedBox(height: 12),
              TextField(
                controller: _slug,
                decoration: InputDecoration(
                  labelText: context.l10n.fieldSlug,
                  helperText: context.l10n.slugHelp,
                  errorText: _takenSlugs.contains(_slug.text.trim())
                      ? context.l10n.slugTaken
                      : null,
                ),
                onChanged: (_) => setState(() => _slugEdited = true),
              ),
            ],
            const Divider(height: 28),
            EmojiField(
              value: _emoji,
              label: context.l10n.fieldEmoji,
              helperText: context.l10n.fieldEmojiHelp,
              onChanged: (value) => setState(() => _emoji = value),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String?>(
              isExpanded: true,
              initialValue: _parentId,
              decoration: InputDecoration(labelText: context.l10n.fieldParent),
              items: [
                DropdownMenuItem(
                  value: null,
                  child: Text(context.l10n.noParent),
                ),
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
          onPressed:
              _name.text.trim().isEmpty ||
                  _takenSlugs.contains(_slug.text.trim())
              ? null
              : _submit,
          child: Text(context.l10n.save),
        ),
      ],
    );
  }

  /// The address a name would get, made unique against its siblings.
  ///
  /// The English name is the source, because it is the one written in the
  /// alphabet a URL is made of. The primary name is only a fallback for a
  /// category that has no English name yet, and `slugify` romanizes it rather
  /// than dropping it so two Arabic names do not collapse onto one address.
  /// `uniqueSlug` then settles the case where two names still reduce to the
  /// same thing, which is what the unique index used to refuse after the fact.
  String _suggestedSlug() {
    final english = _nameEnglish.text.trim();
    final source = english.isEmpty ? _name.text : english;
    return uniqueSlug(slugify(source), _takenSlugs);
  }

  void _submit() {
    final typed = _slug.text.trim();
    final slug = typed.isEmpty ? _suggestedSlug() : slugify(typed);
    Navigator.of(context).pop(
      _CategoryDraft(
        name: _name.text.trim(),
        nameEnglish: _nameEnglish.text.trim(),
        slug: slug,
        emoji: _emoji?.trim().isEmpty ?? true ? null : _emoji!.trim(),
        parentId: _parentId,
      ),
    );
  }
}
