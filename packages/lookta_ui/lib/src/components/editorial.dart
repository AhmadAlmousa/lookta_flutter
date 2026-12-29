import 'package:flutter/widgets.dart';

import '../frame/frame.dart';
import '../icons.dart';
import '../motion/find_flight.dart';
import '../motion/spring_builder.dart';
import '../theme.dart';
import '../tokens/motion.dart';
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

/// Names a section, with an optional sentence and way further in.
class SectionHead extends StatelessWidget {
  /// Creates a section head.
  const SectionHead(
    this.title, {
    this.note,
    this.actionLabel,
    this.onAction,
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

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final margin = Gap.margin(context);
    final heading = Semantics(
      header: true,
      child: Text(title, style: type.headline),
    );
    final action = onAction == null
        ? null
        : TextAction(label: actionLabel ?? '', onTap: onAction!);
    return Padding(
      padding: EdgeInsets.fromLTRB(margin, 0, margin, Gap.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (action == null || context.largeText)
            heading
          else
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Expanded(child: heading),
                action,
              ],
            ),
          if (note case final note?)
            Text(note, style: type.label.tint(context.palette.quiet)),
          if (action != null && context.largeText) action,
        ],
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
                Text(title, style: type.headline),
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
          Text(title, style: type.title),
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
  const Byline({required this.name, required this.role, super.key});

  /// The curator's name.
  final String name;

  /// What they do, or when they did it.
  final String role;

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
              color: palette.ink,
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
                Text(name, style: type.label),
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
    required this.heading,
    required this.reason,
    required this.name,
    required this.basis,
    super.key,
  });

  /// "Why we picked it", in the reader's language.
  final String heading;

  /// The reason, in the curator's words.
  final String reason;

  /// Who is speaking.
  final String name;

  /// Whether this was read in the listing, measured or tested.
  final String basis;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(heading, style: type.label.tint(context.palette.quiet)),
        ),
        const SizedBox(height: Gap.xs),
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
        Byline(name: name, role: basis),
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
                  Text(title, style: type.title),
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
