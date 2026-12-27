import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/lookta_tokens.dart';
import '../../../../core/navigation/external_link.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/lookta_image.dart';
import '../../domain/product_detail.dart';

/// Stacked-card gallery with inspection, position feedback, and video pills.
///
/// Videos are shown as explicit external links rather than an inline player:
/// the media is hosted by AliExpress, and a play button would imply Lookta can
/// stream it.
/// How a [ProductGallery] occupies the space it is given.
enum ProductGalleryShape {
  /// Free-standing card in the reading column, at the gallery's own ratio.
  ///
  /// Position feedback sits below the picture, where a wide two-column layout
  /// has room for it.
  card,

  /// Collapsing banner filling the box a sliver app bar gives it.
  ///
  /// The expressive boards open a phone product page on a banner that scrolls
  /// away under the top bar, so the picture is sized by its container and the
  /// position feedback moves onto the picture itself.
  banner,
}

class ProductGallery extends StatefulWidget {
  /// Creates a gallery for [items].
  const ProductGallery({
    required this.items,
    required this.semanticLabel,
    required this.heroTag,
    this.pagePosition,
    this.shape = ProductGalleryShape.card,
    super.key,
  });

  /// Displayable media in curator order, hero first.
  final List<ProductMedia> items;

  /// Description used for the active image.
  final String semanticLabel;

  /// Shared-element tag matching the originating product card.
  final String heroTag;

  /// Published fractional page while a swipe is in progress.
  ///
  /// A notifier rather than a callback: the backdrop has to follow the finger
  /// rather than the settled page, and routing sixty updates a second through
  /// the page's `setState` would rebuild the whole product on every frame of
  /// every swipe. Only the backdrop listens.
  final ValueNotifier<double>? pagePosition;

  /// How the gallery occupies the space it is given.
  final ProductGalleryShape shape;

  @override
  State<ProductGallery> createState() => _ProductGalleryState();
}

class _ProductGalleryState extends State<ProductGallery> {
  late final PageController _controller = PageController();
  int _index = 0;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_publishPosition);
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_publishPosition)
      ..dispose();
    super.dispose();
  }

  void _publishPosition() {
    final position = widget.pagePosition;
    if (position == null || !_controller.hasClients) return;
    position.value = _controller.page ?? _index.toDouble();
  }

  void _onPageChanged(int index) {
    setState(() => _index = index);
  }

  void _step(int delta) {
    final next = _index + delta;
    if (next < 0 || next >= widget.items.length) {
      return;
    }
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.jumpToPage(next);
      return;
    }
    _controller.animateToPage(
      next,
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final banner = widget.shape == ProductGalleryShape.banner;
    if (widget.items.isEmpty) {
      return _GalleryFallback(
        semanticLabel: widget.semanticLabel,
        heroTag: widget.heroTag,
        banner: banner,
      );
    }

    final l10n = context.l10n;
    final multiple = widget.items.length > 1;
    final pager = Stack(
      children: [
        Positioned.fill(
          child: PageView.builder(
            controller: _controller,
            onPageChanged: _onPageChanged,
            itemCount: widget.items.length,
            itemBuilder: (context, index) {
              final item = widget.items[index];
              final image = _GalleryImage(
                item: item,
                semanticLabel: widget.semanticLabel,
                banner: banner,
              );
              return index == 0
                  ? Hero(tag: widget.heroTag, child: image)
                  : image;
            },
          ),
        ),
        if (multiple)
          Positioned(
            // Clear of the banner's own floating back and share controls.
            top: banner ? 76 : 14,
            right: 14,
            child: _GalleryCounter(
              label: l10n.galleryPosition(_index + 1, widget.items.length),
            ),
          ),
        if (multiple) ...[
          _GalleryStepButton(
            alignment: AlignmentDirectional.centerStart,
            icon: Icons.chevron_left_rounded,
            tooltip: l10n.galleryPrevious,
            onPressed: _index == 0 ? null : () => _step(-1),
          ),
          _GalleryStepButton(
            alignment: AlignmentDirectional.centerEnd,
            icon: Icons.chevron_right_rounded,
            tooltip: l10n.galleryNext,
            onPressed: _index == widget.items.length - 1
                ? null
                : () => _step(1),
          ),
        ],
      ],
    );

    if (!banner) {
      return Column(
        key: const ValueKey('product-gallery'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AspectRatio(aspectRatio: 0.92, child: pager),
          if (multiple) ...[
            const SizedBox(height: 14),
            _GalleryDots(count: widget.items.length, activeIndex: _index),
          ],
          if (widget.items[_index].kind == ProductMediaKind.video) ...[
            const SizedBox(height: 14),
            _ExternalVideoPill(url: widget.items[_index].url),
          ],
        ],
      );
    }

    // The banner is sized by the app bar above it, so position feedback moves
    // onto the picture rather than adding height the bar has not allowed for.
    final video = widget.items[_index].kind == ProductMediaKind.video;
    return Padding(
      key: const ValueKey('product-gallery'),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
        child: Stack(
          fit: StackFit.expand,
          children: [
            pager,
            if (video)
              PositionedDirectional(
                start: 0,
                end: 0,
                bottom: multiple ? 44 : 16,
                child: Center(
                  child: _ExternalVideoPill(url: widget.items[_index].url),
                ),
              ),
            if (multiple)
              PositionedDirectional(
                start: 0,
                end: 0,
                bottom: 16,
                child: _GalleryDots(
                  count: widget.items.length,
                  activeIndex: _index,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _GalleryImage extends StatelessWidget {
  const _GalleryImage({
    required this.item,
    required this.semanticLabel,
    this.banner = false,
  });

  final ProductMedia item;
  final String semanticLabel;

  /// Whether the enclosing gallery already rounds and clips this picture.
  final bool banner;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(banner ? 0 : 36);
    final image = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: banner ? null : context.elevation.level1,
      ),
      child: LooktaImage.network(
        item.url!,
        semanticLabel: semanticLabel,
        fit: BoxFit.cover,
        crop: item.crop,
        borderRadius: radius,
      ),
    );
    if (item.kind == ProductMediaKind.video) {
      return image;
    }
    return Semantics(
      button: true,
      label: context.l10n.galleryInspect,
      child: GestureDetector(onTap: () => _inspect(context), child: image),
    );
  }

  void _inspect(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        // Inspection deliberately ignores the crop: it exists to examine the
        // provider's own photograph, which the crop only reframes for display.
        builder: (context) =>
            _GalleryInspector(url: item.url!, semanticLabel: semanticLabel),
      ),
    );
  }
}

class _GalleryInspector extends StatelessWidget {
  const _GalleryInspector({required this.url, required this.semanticLabel});

  final String url;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        leading: IconButton(
          tooltip: context.l10n.galleryClose,
          icon: const Icon(Icons.close_rounded),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
      ),
      body: Center(
        child: InteractiveViewer(
          maxScale: 4,
          child: LooktaImage.network(
            url,
            semanticLabel: semanticLabel,
            fit: BoxFit.contain,
          ),
        ),
      ),
    );
  }
}

class _GalleryFallback extends StatelessWidget {
  const _GalleryFallback({
    required this.semanticLabel,
    required this.heroTag,
    this.banner = false,
  });

  final String semanticLabel;
  final String heroTag;

  /// Whether the placeholder fills a banner rather than standing as a card.
  final bool banner;

  @override
  Widget build(BuildContext context) {
    final radius = banner
        ? const BorderRadius.vertical(bottom: Radius.circular(28))
        : BorderRadius.circular(36);
    final picture = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: banner ? null : context.elevation.level1,
      ),
      child: LooktaImage.asset(
        'assets/images/lookta_folio_hero.png',
        semanticLabel: semanticLabel,
        fit: BoxFit.cover,
        borderRadius: radius,
      ),
    );
    return Hero(
      tag: heroTag,
      child: banner
          ? Padding(
              key: const ValueKey('product-gallery'),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: picture,
            )
          : AspectRatio(
              key: const ValueKey('product-gallery'),
              aspectRatio: 0.92,
              child: picture,
            ),
    );
  }
}

class _GalleryCounter extends StatelessWidget {
  const _GalleryCounter({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Theme.of(
          context,
        ).colorScheme.surfaceContainerLow.withValues(alpha: 0.86),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Text(label, style: Theme.of(context).textTheme.labelMedium),
      ),
    );
  }
}

class _GalleryStepButton extends StatelessWidget {
  const _GalleryStepButton({
    required this.alignment,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final AlignmentDirectional alignment;
  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: alignment,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: IconButton.filledTonal(
          tooltip: tooltip,
          onPressed: onPressed,
          icon: Icon(icon),
        ),
      ),
    );
  }
}

class _GalleryDots extends StatelessWidget {
  const _GalleryDots({required this.count, required this.activeIndex});

  final int count;
  final int activeIndex;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(count, (index) {
          final isActive = index == activeIndex;
          return Container(
            width: isActive ? 20 : 7,
            height: 7,
            margin: const EdgeInsets.symmetric(horizontal: 3),
            decoration: BoxDecoration(
              color: isActive
                  ? Theme.of(context).colorScheme.primary
                  : Theme.of(context).colorScheme.outlineVariant,
              borderRadius: BorderRadius.circular(999),
            ),
          );
        }),
      ),
    );
  }
}

class _ExternalVideoPill extends StatelessWidget {
  const _ExternalVideoPill({required this.url});

  final String? url;

  @override
  Widget build(BuildContext context) {
    final target = url == null ? null : Uri.tryParse(url!);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        OutlinedButton.icon(
          onPressed: target == null ? null : () => openExternally(target),
          icon: const Icon(Icons.play_circle_outline_rounded),
          label: Text(context.l10n.externalVideo),
        ),
        const SizedBox(height: 6),
        Text(
          context.l10n.externalVideoNote,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
