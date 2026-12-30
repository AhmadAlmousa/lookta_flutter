import 'package:flutter/widgets.dart';

import '../frame/frame.dart';
import '../icons.dart';
import '../motion/find_flight.dart';
import '../motion/spring_builder.dart';
import '../theme.dart';
import '../tokens/motion.dart';
import '../tokens/palette.dart';
import '../tokens/space.dart';
import '../tokens/type.dart';
import 'find_image.dart';
import 'pressable.dart';

/// A thin rule between items.
class Hairline extends StatelessWidget {
  /// Creates a rule.
  const Hairline({super.key});

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: context.palette.hairline,
    child: const SizedBox(height: 1, width: double.infinity),
  );
}

/// One section of a page, on its own ground.
///
/// A rule and the name hanging from it open the section. Neighbours also take
/// turns being [toned], so the change of paper shows where one stops.
class SliverSection extends StatelessWidget {
  /// Creates a section from slivers.
  const SliverSection({
    required this.slivers,
    this.head,
    this.toned = false,
    super.key,
  });

  /// Names the section.
  final SectionHead? head;

  /// Whether to sit on the deeper paper.
  final bool toned;

  /// What is in it. Horizontal margins are up to each sliver.
  final List<Widget> slivers;

  @override
  Widget build(BuildContext context) => DecoratedSliver(
    decoration: BoxDecoration(color: toned ? context.palette.band : null),
    sliver: SliverPadding(
      padding: EdgeInsets.only(
        top: head == null ? Gap.xxl : 0,
        bottom: Gap.xxl,
      ),
      sliver: SliverMainAxisGroup(
        slivers: [
          if (head case final head?) SliverToBoxAdapter(child: head),
          ...slivers,
        ],
      ),
    ),
  );
}

/// Opens a section: its name on a solid tab, hanging from a rule.
///
/// Both take the section's [spot] ink. Nothing else in the app is a solid
/// block of text on the page, so a
/// heading can't be taken for content. It belongs at the very top of a
/// [SliverSection].
class SectionHead extends StatelessWidget {
  /// Creates a section head.
  const SectionHead(
    this.title, {
    this.note,
    this.actionLabel,
    this.onAction,
    this.spot,
    this.margin,
    super.key,
  });

  /// The section's name.
  final String title;

  /// Why these things are together.
  final String? note;

  /// Names the action.
  final String? actionLabel;

  /// Goes further in.
  final VoidCallback? onAction;

  /// The ink of its subject.
  final SpotInk? spot;

  /// Space at both sides. The page margin unless the parent has added one.
  final double? margin;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final margin = this.margin ?? Gap.margin(context);
    final palette = context.palette;
    final ink = palette.spot(spot);
    final heading = Semantics(
      header: true,
      child: ColoredBox(
        color: ink,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(Gap.sm, Gap.xs, Gap.sm, Gap.xs),
          child: Text(title, style: type.title.tint(palette.paper)),
        ),
      ),
    );
    final action = onAction == null
        ? null
        : TextAction(label: actionLabel ?? '', onTap: onAction!);
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: ink, width: 2)),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(margin, 0, margin, Gap.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (action == null || context.largeText)
              heading
            else
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(child: heading),
                  const SizedBox(width: Gap.md),
                  action,
                ],
              ),
            if (note case final note?)
              Padding(
                padding: const EdgeInsets.only(top: Gap.sm),
                child: Text(note, style: type.label.tint(palette.quiet)),
              ),
            if (action != null && context.largeText) action,
          ],
        ),
      ),
    );
  }
}

/// Underlined text that acts.
class TextAction extends StatelessWidget {
  /// Creates a text action.
  const TextAction({required this.label, required this.onTap, super.key});

  /// What happens.
  final String label;

  /// Does it.
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Pressable(
    onTap: onTap,
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: Gap.touch, minWidth: 48),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        widthFactor: 1,
        heightFactor: 1,
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: context.palette.ink)),
          ),
          child: Text(label, style: context.type.label),
        ),
      ),
    ),
  );
}

/// Opens a story: a wide photograph, then its title on paper.
class StoryOpener extends StatelessWidget {
  /// Creates an opener.
  const StoryOpener({
    required this.photo,
    required this.title,
    required this.standfirst,
    required this.meta,
    required this.onTap,
    this.tag,
    this.aspectRatio = 1,
    this.spot,
    super.key,
  });

  /// The opening photograph.
  final FindPhoto photo;

  /// The story's title.
  final String title;

  /// One or two sentences.
  final String standfirst;

  /// Length and number of finds.
  final String meta;

  /// Opens the story.
  final VoidCallback onTap;

  /// Links the photograph to the story page.
  final String? tag;

  /// Width over height of the photograph.
  final double aspectRatio;

  /// The ink of its subject.
  final SpotInk? spot;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final margin = Gap.margin(context);
    return Pressable(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: aspectRatio,
            child: FindFlight(tag: tag, child: FindImage(photo)),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(margin, Gap.md, margin, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: type.headline.tint(context.palette.spot(spot)),
                ),
                const SizedBox(height: Gap.xs),
                Text(standfirst, style: type.body),
                const SizedBox(height: Gap.xs),
                Text(meta, style: type.caption.tint(context.palette.quiet)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A collection as one large shot and two small ones.
class CollectionTile extends StatelessWidget {
  /// Creates a tile.
  const CollectionTile({
    required this.photos,
    required this.title,
    required this.count,
    required this.onTap,
    this.spot,
    super.key,
  });

  /// One to three photographs, most telling first.
  final List<FindPhoto> photos;

  /// The collection's name.
  final String title;

  /// How much is inside.
  final String count;

  /// Opens it.
  final VoidCallback onTap;

  /// The ink of its subject.
  final SpotInk? spot;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    return Pressable(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          AspectRatio(aspectRatio: 6 / 5, child: _Mosaic(photos)),
          const SizedBox(height: Gap.sm),
          Text(title, style: type.title.tint(context.palette.spot(spot))),
          Text(count, style: type.caption.tint(context.palette.quiet)),
        ],
      ),
    );
  }
}

class _Mosaic extends StatelessWidget {
  const _Mosaic(this.photos);

  final List<FindPhoto> photos;

  @override
  Widget build(BuildContext context) {
    if (photos.isEmpty) {
      return DecoratedBox(
        decoration: BoxDecoration(
          border: Border.all(color: context.palette.edge),
          borderRadius: const BorderRadius.all(Corner.photo),
        ),
        child: Center(
          child: LooktaIcon(
            LooktaGlyph.board,
            size: 28,
            color: context.palette.quiet,
          ),
        ),
      );
    }
    return ClipRRect(
      borderRadius: const BorderRadius.all(Corner.photo),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(flex: 2, child: FindImage(photos.first)),
          if (photos.length > 1) ...[
            const SizedBox(width: Gap.xxs),
            Expanded(
              child: Column(
                children: [
                  Expanded(child: SizedBox.expand(child: FindImage(photos[1]))),
                  if (photos.length > 2) ...[
                    const SizedBox(height: Gap.xxs),
                    Expanded(
                      child: SizedBox.expand(child: FindImage(photos[2])),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Who wrote or chose something.
class Byline extends StatelessWidget {
  /// Creates a byline.
  const Byline({required this.name, required this.role, this.spot, super.key});

  /// The curator's name.
  final String name;

  /// What they do, or when they did it.
  final String role;

  /// The ink of its subject.
  final SpotInk? spot;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final palette = context.palette;
    return MergeSemantics(
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: palette.spot(spot),
            ),
            child: ExcludeSemantics(
              child: Text(
                name.characters.first,
                textScaler: TextScaler.noScaling,
                style: type.label.copyWith(color: palette.paper, height: 1.2),
              ),
            ),
          ),
          const SizedBox(width: Gap.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: type.label.tint(palette.spot(spot))),
                Text(role, style: type.caption.tint(palette.quiet)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The curator's reason, signed, with what it rests on.
class WhyWePickedIt extends StatelessWidget {
  /// Creates the reason.
  const WhyWePickedIt({
    required this.reason,
    required this.name,
    required this.basis,
    this.spot,
    super.key,
  });

  /// The reason, in the curator's words.
  final String reason;

  /// Who is speaking.
  final String name;

  /// Whether this was read in the listing, measured or tested.
  final String basis;

  /// The ink of its subject.
  final SpotInk? spot;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          reason,
          style: type.headline.copyWith(
            fontWeight: const FontWeight(450),
            fontSize: 22,
            height: Directionality.of(context) == TextDirection.rtl
                ? 1.65
                : 1.42,
          ),
        ),
        const SizedBox(height: Gap.md),
        Byline(name: name, role: basis, spot: spot),
      ],
    );
  }
}

/// A short way on at the end of a story.
class Trail extends StatelessWidget {
  /// Creates a trail.
  const Trail({
    required this.title,
    required this.count,
    required this.photos,
    required this.onTap,
    this.spot,
    super.key,
  });

  /// Where it leads.
  final String title;

  /// How short it is.
  final String count;

  /// A glimpse of what is on it.
  final List<FindPhoto> photos;

  /// Follows it.
  final VoidCallback onTap;

  /// The ink of its subject.
  final SpotInk? spot;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    return Pressable(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: Gap.md),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: type.title.tint(context.palette.spot(spot)),
                  ),
                  Text(count, style: type.caption.tint(context.palette.quiet)),
                ],
              ),
            ),
            const SizedBox(width: Gap.sm),
            for (final photo in photos.take(context.largeText ? 1 : 3))
              Padding(
                padding: const EdgeInsetsDirectional.only(start: Gap.xxs),
                child: ClipRRect(
                  borderRadius: const BorderRadius.all(Corner.photo),
                  child: SizedBox(
                    width: 44,
                    height: 56,
                    child: FindImage(photo),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// The end of an issue. It says so, and says when the next one comes.
///
/// The frame closes as the page scrolls into view, like a shutter.
class LastPage extends StatefulWidget {
  /// Creates the last page.
  const LastPage({
    required this.title,
    required this.next,
    required this.actions,
    super.key,
  });

  /// "That's the issue", in the reader's language.
  final String title;

  /// When the next issue arrives.
  final String next;

  /// Ways on, quietest last.
  final List<Widget> actions;

  @override
  State<LastPage> createState() => _LastPageState();
}

class _LastPageState extends State<LastPage> {
  ScrollPosition? _position;
  bool _seen = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _position?.removeListener(_look);
    _position = Scrollable.maybeOf(context)?.position?..addListener(_look);
    WidgetsBinding.instance.addPostFrameCallback((_) => _look());
  }

  void _look() {
    if (_seen || !mounted) return;
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return;
    final top = box.localToGlobal(Offset.zero).dy;
    if (top < MediaQuery.heightOf(context) * 0.6) setState(() => _seen = true);
  }

  @override
  void dispose() {
    _position?.removeListener(_look);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final margin = Gap.margin(context);
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: margin),
      child: Column(
        children: [
          SpringBuilder(
            value: _seen ? 1 : 0,
            spring: LooktaSprings.travel,
            builder: (context, t, child) => CustomPaint(
              foregroundPainter: FramePainter(
                color: context.palette.mark,
                inset: 28 * t,
                stroke: 3,
              ),
              child: child,
            ),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                horizontal: Gap.xxl,
                vertical: Gap.chapter,
              ),
              child: Column(
                children: [
                  Text(
                    widget.title,
                    textAlign: TextAlign.center,
                    style: type.headline,
                  ),
                  const SizedBox(height: Gap.xs),
                  Text(
                    widget.next,
                    textAlign: TextAlign.center,
                    style: type.body.tint(context.palette.quiet),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: Gap.md),
          for (final action in widget.actions)
            Padding(
              padding: const EdgeInsets.only(top: Gap.sm),
              child: SizedBox(width: double.infinity, child: action),
            ),
        ],
      ),
    );
  }
}

/// Says plainly that a link earns a commission.
class Disclosure extends StatelessWidget {
  /// Creates a disclosure.
  const Disclosure(this.text, {super.key});

  /// The disclosure.
  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    textAlign: TextAlign.center,
    style: context.type.caption.tint(context.palette.quiet),
  );
}
