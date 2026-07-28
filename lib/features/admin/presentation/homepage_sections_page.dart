import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/lookta_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/lookta_state_widgets.dart';
import '../application/admin_providers.dart';
import '../domain/catalog_governance_models.dart';
import 'admin_widgets.dart';

/// What the public Home is composed of, in order.
class HomepageSectionsPage extends ConsumerWidget {
  /// Creates the homepage-composition surface.
  const HomepageSectionsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sections = ref.watch(adminHomepageSectionsProvider);
    return AdminPage(
      title: context.l10n.navHomepageSections,
      description: context.l10n.homepageSectionsBody,
      onRefresh: () async => ref.invalidate(adminHomepageSectionsProvider),
      action: FilledButton.icon(
        onPressed: () => _edit(context, ref, null),
        icon: const Icon(Icons.add),
        label: Text(context.l10n.addSection),
      ),
      child: AdminAsync<List<HomepageSection>>(
        value: sections,
        onRetry: () => ref.invalidate(adminHomepageSectionsProvider),
        builder: (context, value) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (value.where((section) => section.isActive).isEmpty)
              AdminCard(
                title: context.l10n.homepageFallbackTitle,
                // The public read composes active sections in order and falls
                // back to trending when there are none. Saying so here stops
                // an empty list reading as a broken Home.
                child: Text(context.l10n.homepageFallbackBody),
              ),
            if (value.isEmpty)
              LooktaEmptyState(
                icon: Icons.dashboard_customize_outlined,
                title: context.l10n.homepageEmptyTitle,
                body: context.l10n.homepageEmptyBody,
              )
            else
              for (final section in value) _SectionRow(section: section),
          ],
        ),
      ),
    );
  }
}

class _SectionRow extends ConsumerWidget {
  const _SectionRow({required this.section});

  final HomepageSection section;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        title: Text(section.defaultTitle),
        subtitle: Text(
          [
            section.sectionType,
            context.l10n.sortOrderShort(section.sortOrder),
            context.l10n.sectionProductLimit(section.productLimit),
            if (!section.isActive) context.l10n.hidden,
            if (!section.isComplete) context.l10n.sectionIncomplete,
          ].join(' · '),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              tooltip: section.isActive ? context.l10n.hide : context.l10n.show,
              icon: Icon(
                section.isActive
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
              ),
              // A section missing its referenced category or collection is not
              // offered for activation: the public read would compose nothing.
              onPressed: !section.isActive && !section.isComplete
                  ? null
                  : () => _toggle(context, ref),
            ),
            IconButton(
              tooltip: context.l10n.edit,
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => _edit(context, ref, section),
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

  Future<void> _toggle(BuildContext context, WidgetRef ref) async {
    final repository = ref.read(adminRepositoryProvider);
    if (repository == null) return;
    await runAdminAction(
      context,
      ref,
      () => repository.updateHomepageSection(section.id, <String, Object?>{
        'is_active': !section.isActive,
      }),
      refresh: () => ref
        ..invalidate(adminHomepageSectionsProvider)
        ..invalidate(adminOverviewProvider),
    );
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final repository = ref.read(adminRepositoryProvider);
    if (repository == null) return;
    final confirmed = await confirmAction(
      context,
      title: context.l10n.deleteSection,
      body: context.l10n.deleteSectionConfirm,
      confirmLabel: context.l10n.delete,
      isDestructive: true,
    );
    if (!confirmed || !context.mounted) return;
    await runAdminAction(
      context,
      ref,
      () => repository.deleteHomepageSection(section.id),
      refresh: () => ref
        ..invalidate(adminHomepageSectionsProvider)
        ..invalidate(adminOverviewProvider),
    );
  }
}

Future<void> _edit(
  BuildContext context,
  WidgetRef ref,
  HomepageSection? section,
) async {
  final repository = ref.read(adminRepositoryProvider);
  if (repository == null) return;
  final categories = await ref.read(adminCategoriesProvider.future);
  final collections = await ref.read(adminCollectionsProvider.future);
  if (!context.mounted) return;
  final values = await showDialog<Map<String, Object?>>(
    context: context,
    builder: (context) => _SectionDialog(
      section: section,
      categories: categories,
      collections: collections,
    ),
  );
  if (values == null || !context.mounted) return;
  await runAdminAction(
    context,
    ref,
    () => section == null
        ? repository.createHomepageSection(values)
        : repository.updateHomepageSection(section.id, values),
    refresh: () => ref
      ..invalidate(adminHomepageSectionsProvider)
      ..invalidate(adminOverviewProvider),
  );
}

class _SectionDialog extends StatefulWidget {
  const _SectionDialog({
    required this.section,
    required this.categories,
    required this.collections,
  });

  final HomepageSection? section;
  final List<CatalogCategory> categories;
  final List<CatalogCollection> collections;

  @override
  State<_SectionDialog> createState() => _SectionDialogState();
}

class _SectionDialogState extends State<_SectionDialog> {
  late final _title = TextEditingController(
    text: widget.section?.defaultTitle ?? '',
  );
  late final _limit = TextEditingController(
    text: '${widget.section?.productLimit ?? 8}',
  );
  late final _sortOrder = TextEditingController(
    text: '${widget.section?.sortOrder ?? 0}',
  );
  late String _type = widget.section?.sectionType ?? 'product_grid';
  late String? _categoryId = widget.section?.categoryId;
  late String? _collectionId = widget.section?.collectionId;

  @override
  void dispose() {
    _title.dispose();
    _limit.dispose();
    _sortOrder.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        widget.section == null
            ? context.l10n.addSection
            : context.l10n.editSection,
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _title,
              decoration: InputDecoration(labelText: context.l10n.fieldTitle),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              isExpanded: true,
              initialValue: HomepageSection.types.contains(_type)
                  ? _type
                  : 'product_grid',
              decoration: InputDecoration(labelText: context.l10n.fieldType),
              items: [
                for (final type in HomepageSection.types)
                  DropdownMenuItem(value: type, child: Text(type)),
              ],
              onChanged: (value) => setState(() => _type = value ?? _type),
            ),
            if (HomepageSection.needsCategory(_type))
              DropdownButtonFormField<String>(
                isExpanded: true,
                initialValue: _categoryId,
                decoration: InputDecoration(
                  labelText: context.l10n.fieldCategory,
                ),
                items: [
                  for (final category in widget.categories)
                    DropdownMenuItem(
                      value: category.id,
                      child: Text(category.defaultName),
                    ),
                ],
                onChanged: (value) => setState(() => _categoryId = value),
              ),
            if (HomepageSection.needsCollection(_type))
              DropdownButtonFormField<String>(
                isExpanded: true,
                initialValue: _collectionId,
                decoration: InputDecoration(
                  labelText: context.l10n.fieldCollection,
                ),
                items: [
                  for (final collection in widget.collections)
                    DropdownMenuItem(
                      value: collection.id,
                      child: Text(collection.defaultTitle),
                    ),
                ],
                onChanged: (value) => setState(() => _collectionId = value),
              ),
            TextField(
              controller: _limit,
              decoration: InputDecoration(
                labelText: context.l10n.fieldProductLimit,
                helperText: context.l10n.fieldProductLimitHelp,
              ),
              keyboardType: TextInputType.number,
            ),
            TextField(
              controller: _sortOrder,
              decoration: InputDecoration(
                labelText: context.l10n.fieldSortOrder,
              ),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(context.l10n.cancel),
        ),
        FilledButton(onPressed: _submit, child: Text(context.l10n.save)),
      ],
    );
  }

  void _submit() {
    final limit = int.tryParse(_limit.text.trim()) ?? 8;
    Navigator.of(context).pop(<String, Object?>{
      'section_type': _type,
      'default_title': _title.text.trim(),
      'category_id': HomepageSection.needsCategory(_type) ? _categoryId : null,
      'collection_id': HomepageSection.needsCollection(_type)
          ? _collectionId
          : null,
      // The column allows 1 to 24; clamping here turns a typo into the nearest
      // legal value instead of an opaque check-constraint refusal.
      'product_limit': limit.clamp(1, 24),
      'sort_order': int.tryParse(_sortOrder.text.trim()) ?? 0,
    });
  }
}
