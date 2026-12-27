import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../../../shared/widgets/lookta_state_widgets.dart';
import '../application/admin_providers.dart';
import '../domain/catalog_governance_models.dart';
import 'admin_widgets.dart';

/// Specification templates, one live per category.
///
/// A curator never picks a template: `create_product_draft` adopts the
/// category's live one and `save_product_draft` re-adopts it on every save.
/// Which template is live is therefore an administrator decision made here.
class CatalogTemplatesPage extends ConsumerWidget {
  /// Creates the templates surface.
  const CatalogTemplatesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final templates = ref.watch(adminTemplatesProvider);
    final categories = ref.watch(adminCategoriesProvider);
    return AdminPage(
      title: context.l10n.navTemplates,
      description: context.l10n.templatesBody,
      onRefresh: () async => ref
        ..invalidate(adminTemplatesProvider)
        ..invalidate(adminCategoriesProvider),
      action: FilledButton.icon(
        onPressed: () => _create(context, ref, categories.asData?.value ?? []),
        icon: const Icon(Icons.add),
        label: Text(context.l10n.addTemplate),
      ),
      child: AdminAsync<List<CatalogTemplate>>(
        value: templates,
        onRetry: () => ref.invalidate(adminTemplatesProvider),
        builder: (context, value) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _CoverageWarning(
              templates: value,
              categories: categories.asData?.value ?? const [],
            ),
            if (value.isEmpty)
              LooktaEmptyState(
                icon: Icons.view_quilt_outlined,
                title: context.l10n.templatesEmptyTitle,
                body: context.l10n.templatesEmptyBody,
              )
            else
              for (final template in value) _TemplateRow(template: template),
          ],
        ),
      ),
    );
  }
}

class _CoverageWarning extends StatelessWidget {
  const _CoverageWarning({required this.templates, required this.categories});

  final List<CatalogTemplate> templates;
  final List<CatalogCategory> categories;

  @override
  Widget build(BuildContext context) {
    if (categories.isEmpty) return const SizedBox.shrink();
    final covered = {
      for (final template in templates)
        if (template.isLive) template.categoryId,
    };
    final uncovered = categories
        .where((category) => !covered.contains(category.id))
        .toList(growable: false);
    if (uncovered.isEmpty) return const SizedBox.shrink();
    // A draft in an uncovered category can be created but never submitted:
    // `submit_product` checks required specifications against the template the
    // product adopted, and there is none to adopt.
    return AdminCard(
      title: context.l10n.templateCoverageTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.l10n.templateCoverageBody,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final category in uncovered)
                Chip(label: Text(category.defaultName)),
            ],
          ),
        ],
      ),
    );
  }
}

class _TemplateRow extends ConsumerWidget {
  const _TemplateRow({required this.template});

  final CatalogTemplate template;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        title: Text(template.defaultName),
        subtitle: Text(
          [
            template.categoryName,
            context.l10n.templateVersion(template.version),
            context.l10n.templateFieldCount(template.fieldCount),
            if (template.isLive)
              context.l10n.templateLive
            else if (template.archivedAt != null)
              context.l10n.templateArchived
            else
              context.l10n.templateInactive,
          ].where((part) => part.isNotEmpty).join(' · '),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!template.isLive)
              IconButton(
                tooltip: context.l10n.templateActivate,
                icon: const Icon(Icons.play_circle_outline),
                onPressed: () => _activate(context, ref),
              ),
            if (template.isLive)
              IconButton(
                tooltip: context.l10n.templateArchive,
                icon: const Icon(Icons.archive_outlined),
                onPressed: () => _archive(context, ref),
              ),
            IconButton(
              tooltip: context.l10n.templateFields,
              icon: const Icon(Icons.list_alt_outlined),
              onPressed: () => context.push('/admin/templates/${template.id}'),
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

  Future<void> _activate(BuildContext context, WidgetRef ref) async {
    final repository = ref.read(adminRepositoryProvider);
    if (repository == null) return;
    final confirmed = await confirmAction(
      context,
      title: context.l10n.templateActivate,
      body: context.l10n.templateActivateConfirm,
      confirmLabel: context.l10n.templateActivate,
    );
    if (!confirmed || !context.mounted) return;
    await runAdminAction(
      context,
      ref,
      () => repository.activateTemplate(
        templateId: template.id,
        categoryId: template.categoryId,
      ),
      refresh: () => ref
        ..invalidate(adminTemplatesProvider)
        ..invalidate(adminOverviewProvider),
    );
  }

  Future<void> _archive(BuildContext context, WidgetRef ref) async {
    final repository = ref.read(adminRepositoryProvider);
    if (repository == null) return;
    final confirmed = await confirmAction(
      context,
      title: context.l10n.templateArchive,
      body: context.l10n.templateArchiveConfirm,
      confirmLabel: context.l10n.templateArchive,
      isDestructive: true,
    );
    if (!confirmed || !context.mounted) return;
    await runAdminAction(
      context,
      ref,
      () => repository.archiveTemplate(template.id),
      refresh: () => ref
        ..invalidate(adminTemplatesProvider)
        ..invalidate(adminOverviewProvider),
    );
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final repository = ref.read(adminRepositoryProvider);
    if (repository == null) return;
    final confirmed = await confirmAction(
      context,
      title: context.l10n.deleteTemplate,
      body: context.l10n.deleteTemplateConfirm,
      confirmLabel: context.l10n.delete,
      isDestructive: true,
    );
    if (!confirmed || !context.mounted) return;
    await runAdminAction(
      context,
      ref,
      () => repository.deleteTemplate(template.id),
      refresh: () => ref.invalidate(adminTemplatesProvider),
    );
  }
}

Future<void> _create(
  BuildContext context,
  WidgetRef ref,
  List<CatalogCategory> categories,
) async {
  final repository = ref.read(adminRepositoryProvider);
  if (repository == null || categories.isEmpty) return;
  final name = TextEditingController();
  var categoryId = categories.first.id;
  final created = await showDialog<bool>(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, setState) => AlertDialog(
        title: Text(context.l10n.addTemplate),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: name,
              decoration: InputDecoration(labelText: context.l10n.fieldName),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              isExpanded: true,
              initialValue: categoryId,
              decoration: InputDecoration(
                labelText: context.l10n.fieldCategory,
              ),
              items: [
                for (final category in categories)
                  DropdownMenuItem(
                    value: category.id,
                    child: Text(category.defaultName),
                  ),
              ],
              onChanged: (value) =>
                  setState(() => categoryId = value ?? categoryId),
            ),
          ],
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
    ),
  );
  if (created != true || !context.mounted) {
    name.dispose();
    return;
  }
  await runAdminAction(
    context,
    ref,
    () => repository.createTemplate(
      categoryId: categoryId,
      name: name.text.trim(),
    ),
    refresh: () => ref.invalidate(adminTemplatesProvider),
  );
  name.dispose();
}
