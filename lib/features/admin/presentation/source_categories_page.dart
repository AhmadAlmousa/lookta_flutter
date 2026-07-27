import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/lookta_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/lookta_state_widgets.dart';
import '../application/admin_providers.dart';
import '../domain/catalog_governance_models.dart';
import 'admin_widgets.dart';

/// Maps AliExpress source taxonomy to Lookta's editorial categories.
///
/// A mapping only ever *suggests* a destination during import. It never
/// retroactively changes the editorial category a curator already chose, which
/// is why nothing here touches `products`.
class SourceCategoriesPage extends ConsumerWidget {
  /// Creates the source-mapping surface.
  const SourceCategoriesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mappings = ref.watch(adminSourceCategoriesProvider);
    final categories = ref.watch(adminCategoriesProvider);
    return AdminPage(
      title: context.l10n.navSourceMapping,
      description: context.l10n.sourceMappingBody,
      onRefresh: () async => ref.invalidate(adminSourceCategoriesProvider),
      child: AdminAsync<List<SourceCategoryMapping>>(
        value: mappings,
        onRetry: () => ref.invalidate(adminSourceCategoriesProvider),
        builder: (context, value) => value.isEmpty
            ? LooktaEmptyState(
                icon: Icons.alt_route_outlined,
                title: context.l10n.sourceMappingEmptyTitle,
                // Rows appear as the importer observes them, so an empty list
                // means nothing has been imported yet rather than a fault.
                body: context.l10n.sourceMappingEmptyBody,
              )
            : Column(
                children: [
                  for (final mapping in value)
                    _MappingRow(
                      mapping: mapping,
                      categories: categories.asData?.value ?? const [],
                    ),
                ],
              ),
      ),
    );
  }
}

class _MappingRow extends ConsumerWidget {
  const _MappingRow({required this.mapping, required this.categories});

  final SourceCategoryMapping mapping;
  final List<CatalogCategory> categories;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(mapping.sourceName),
                  Text(
                    '${mapping.sourceCategoryId} · '
                    '${context.l10n.lastSeen(_day(mapping.lastSeenAt))}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: context.lookta.mutedInk,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            SizedBox(
              width: 220,
              child: DropdownButtonFormField<String>(
                initialValue: mapping.categoryId,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: mapping.isMapped
                      ? context.l10n.mappedTo
                      : context.l10n.unmapped,
                ),
                items: [
                  DropdownMenuItem(child: Text(context.l10n.unmapped)),
                  for (final category in categories)
                    DropdownMenuItem(
                      value: category.id,
                      child: Text(category.defaultName),
                    ),
                ],
                onChanged: (value) => _map(context, ref, value),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _map(
    BuildContext context,
    WidgetRef ref,
    String? categoryId,
  ) async {
    final repository = ref.read(adminRepositoryProvider);
    if (repository == null) return;
    await runAdminAction(
      context,
      ref,
      () =>
          repository.mapSourceCategory(id: mapping.id, categoryId: categoryId),
      refresh: () => ref
        ..invalidate(adminSourceCategoriesProvider)
        ..invalidate(adminOverviewProvider),
    );
  }

  static String _day(DateTime value) =>
      value.toIso8601String().split('T').first;
}
