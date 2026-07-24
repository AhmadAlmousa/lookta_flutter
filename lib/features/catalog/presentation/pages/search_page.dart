import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/lookta_tokens.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/lookta_page.dart';
import '../../../../shared/widgets/lookta_state_widgets.dart';
import '../../application/catalog_providers.dart';
import '../../domain/catalog_item.dart';
import '../widgets/product_card.dart';

/// Dedicated approved-catalog search route.
class SearchPage extends ConsumerStatefulWidget {
  /// Creates the search page.
  const SearchPage({super.key});

  @override
  ConsumerState<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends ConsumerState<SearchPage> {
  final _controller = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final catalog = ref.watch(approvedCatalogProvider);
    final languageCode = Localizations.localeOf(context).languageCode;
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.search)),
      body: SingleChildScrollView(
        child: LooktaPage(
          maxWidth: 860,
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 60),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.l10n.searchTitle,
                style: Theme.of(context).textTheme.headlineLarge,
              ),
              const SizedBox(height: 8),
              Text(
                context.l10n.searchBody,
                style: Theme.of(
                  context,
                ).textTheme.bodyLarge?.copyWith(color: context.lookta.mutedInk),
              ),
              const SizedBox(height: 20),
              TextField(
                key: const ValueKey('catalog-search-field'),
                controller: _controller,
                autofocus: true,
                textInputAction: TextInputAction.search,
                onChanged: (value) => setState(() => _query = value.trim()),
                decoration: InputDecoration(
                  hintText: context.l10n.searchHint,
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _query.isEmpty
                      ? null
                      : IconButton(
                          tooltip: MaterialLocalizations.of(
                            context,
                          ).deleteButtonTooltip,
                          onPressed: () {
                            _controller.clear();
                            setState(() => _query = '');
                          },
                          icon: const Icon(Icons.close_rounded),
                        ),
                ),
              ),
              const SizedBox(height: 24),
              catalog.when(
                data: (products) {
                  final matches = _matches(products, _query, languageCode);
                  if (matches.isEmpty) {
                    return LooktaEmptyState(
                      icon: Icons.search_off_rounded,
                      title: context.l10n.searchNoResultsTitle,
                      body: context.l10n.searchEmpty,
                    );
                  }
                  return ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: matches.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 16),
                    itemBuilder: (context, index) =>
                        ProductCard(product: matches[index], compact: true),
                  );
                },
                error: (error, stackTrace) => LooktaInlineError(
                  message: context.l10n.catalogLoadFailed,
                  onRetry: () => ref.invalidate(approvedCatalogProvider),
                ),
                loading: () => const _SearchSkeleton(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<CatalogItem> _matches(
    List<CatalogItem> products,
    String query,
    String languageCode,
  ) {
    if (query.isEmpty) {
      return products;
    }
    final normalized = query.toLowerCase();
    return products
        .where((product) {
          final searchable = [
            product.title(languageCode),
            product.note(languageCode),
            product.category(languageCode),
            product.titleAr,
            product.titleEn,
          ].join(' ').toLowerCase();
          return searchable.contains(normalized);
        })
        .toList(growable: false);
  }
}

class _SearchSkeleton extends StatelessWidget {
  const _SearchSkeleton();

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        LooktaSkeleton(expand: true, height: 132),
        SizedBox(height: 16),
        LooktaSkeleton(expand: true, height: 132),
        SizedBox(height: 16),
        LooktaSkeleton(expand: true, height: 132),
      ],
    );
  }
}
