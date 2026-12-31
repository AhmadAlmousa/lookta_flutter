import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lookta_ui/lookta_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../../catalog/application/catalog_providers.dart';
import '../../catalog/domain/catalog_item.dart';
import '../../catalog/presentation/widgets/product_card.dart';

/// The way into Surprise Me: the page turned to its night side.
class SurpriseDoor extends ConsumerWidget {
  /// Creates the door.
  const SurpriseDoor({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final finds =
        ref.watch(approvedCatalogProvider).asData?.value ??
        const <CatalogItem>[];
    if (finds.isEmpty) return const SizedBox.shrink();
    final night = LooktaUiTheme.of(
      Theme.of(context).brightness == Brightness.dark
          ? Brightness.light
          : Brightness.dark,
      Localizations.localeOf(context).languageCode,
    );
    return Theme(
      data: night,
      child: Builder(
        builder: (context) => Pressable(
          onTap: () => context.push('/surprise'),
          child: ColoredBox(
            color: context.palette.paper,
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: Gap.margin(context),
                vertical: Gap.xl,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ExcludeSemantics(
                    child: _Fan(finds.take(5).toList(growable: false)),
                  ),
                  const SizedBox(height: Gap.lg),
                  Text(context.l10n.surpriseMe, style: context.type.headline),
                  const SizedBox(height: Gap.xxs),
                  Text(
                    context.l10n.surpriseMeBody,
                    style: context.type.body.tint(context.palette.quiet),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Up to five photographs in a row, the middle one framed.
class _Fan extends StatelessWidget {
  const _Fan(this.finds);

  final List<CatalogItem> finds;

  @override
  Widget build(BuildContext context) {
    final middle = finds.length ~/ 2;
    return SizedBox(
      height: 132,
      child: LayoutBuilder(
        builder: (context, constraints) {
          const width = 92.0;
          final room = constraints.maxWidth.clamp(0.0, 620.0) - width;
          final step = finds.length < 2 ? 0.0 : room / (finds.length - 1);
          return Stack(
            children: [
              // The framed one goes on last, so nothing covers its corners.
              for (final index in [
                for (var at = 0; at < finds.length; at++)
                  if (at != middle) at,
                middle,
              ])
                PositionedDirectional(
                  start: step * index,
                  top: index.isEven ? 0 : 16,
                  width: width,
                  height: 116,
                  child: Frame(
                    inset: index == middle ? -6 : 0,
                    color: index == middle ? null : const Color(0x00000000),
                    stroke: 2.5,
                    child: ClipRRect(
                      borderRadius: const BorderRadius.all(Corner.photo),
                      child: CatalogItemPhoto(finds[index]),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
