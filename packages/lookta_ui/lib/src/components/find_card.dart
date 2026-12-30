import 'package:flutter/widgets.dart';

import '../frame/catch_frame.dart';
import '../frame/frame_save.dart';
import '../motion/find_flight.dart';
import '../theme.dart';
import '../tokens/palette.dart';
import '../tokens/space.dart';
import '../tokens/type.dart';
import 'find_image.dart';
import 'find_price.dart';
import 'pressable.dart';

/// What a card needs to know about a find.
@immutable
class FindSummary {
  /// Creates a summary in the reader's language and currency.
  const FindSummary({
    required this.title,
    required this.photo,
    required this.price,
    required this.saved,
    required this.saveLabel,
    required this.onSave,
    required this.onOpen,
    this.line,
    this.tag,
    this.onHold,
    this.spot,
  });

  /// The find's name.
  final String title;

  /// One sentence about it.
  final String? line;

  /// The cover photograph.
  final FindPhoto photo;

  /// The price, or null when it is too old to show.
  final LooktaPrice? price;

  /// Whether the reader has saved it.
  final bool saved;

  /// Spoken label of the save control.
  final String saveLabel;

  /// Saves or lets go.
  final ValueChanged<bool> onSave;

  /// Opens the find's page.
  final VoidCallback onOpen;

  /// Shortcut on a long press.
  final VoidCallback? onHold;

  /// Links the photograph to the one on the find's page.
  final String? tag;

  /// The ink of its subject, which its price is written in.
  final SpotInk? spot;

  String get _spoken => price == null ? title : '$title, ${price!.spoken}';
}

/// A find as a photograph with its words on the paper beneath.
class FindCard extends StatelessWidget {
  /// Creates a card.
  const FindCard(
    this.find, {
    this.aspectRatio = 4 / 5,
    this.bleed = false,
    this.showLine = false,
    super.key,
  });

  /// What to show.
  final FindSummary find;

  /// Width over height of the photograph.
  final double aspectRatio;

  /// Whether the photograph runs to the edge of the page. The words are inset
  /// by the page margin when it does.
  final bool bleed;

  /// Whether to include the find's sentence.
  final bool showLine;

  @override
  Widget build(BuildContext context) {
    final photo = AspectRatio(
      aspectRatio: aspectRatio,
      child: FindFlight(tag: find.tag, child: FindImage(find.photo)),
    );
    return Pressable(
      label: find._spoken,
      onTap: find.onOpen,
      onLongPress: find.onHold,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          CatchFrame(
            caught: find.saved,
            child: bleed
                ? photo
                : ClipRRect(
                    borderRadius: const BorderRadius.all(Corner.photo),
                    child: photo,
                  ),
          ),
          Padding(
            padding: EdgeInsetsDirectional.only(
              start: bleed ? Gap.margin(context) : 0,
              end: bleed ? Gap.margin(context) - Gap.sm : 0,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: Gap.sm),
                    child: ExcludeSemantics(
                      child: _Words(find: find, line: showLine),
                    ),
                  ),
                ),
                // Pulled out so the frame's edge, not its touch area, lines up
                // with the photograph.
                Transform.translate(
                  offset: Offset(
                    Directionality.of(context) == TextDirection.rtl ? -12 : 12,
                    0,
                  ),
                  child: FrameSave(
                    saved: find.saved,
                    label: find.saveLabel,
                    onChanged: find.onSave,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: Gap.xs),
        ],
      ),
    );
  }
}

class _Words extends StatelessWidget {
  const _Words({required this.find, required this.line});

  final FindSummary find;
  final bool line;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          find.title,
          maxLines: context.largeText ? 4 : 2,
          overflow: TextOverflow.ellipsis,
          style: line ? type.title : type.label,
        ),
        if (find.line case final sentence? when line) ...[
          const SizedBox(height: Gap.xxs),
          Text(sentence, style: type.body.tint(context.palette.quiet)),
        ],
        const SizedBox(height: Gap.xxs),
        FindPrice(
          find.price,
          style: type.label.copyWith(
            color: context.palette.spot(find.spot),
            fontWeight: const FontWeight(600),
          ),
        ),
      ],
    );
  }
}

/// A find as one line of a list.
class FindRow extends StatelessWidget {
  /// Creates a row.
  const FindRow(this.find, {this.fact, this.below, super.key});

  /// What to show.
  final FindSummary find;

  /// A short fact in place of the price, such as an order count.
  final Widget? fact;

  /// Something that belongs under the row's words, such as a private note.
  final Widget? below;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    return Pressable(
      label: find._spoken,
      onTap: find.onOpen,
      onLongPress: find.onHold,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: Gap.sm),
        child: Row(
          children: [
            SizedBox(
              width: 76,
              height: 92,
              child: CatchFrame(
                caught: find.saved,
                child: ClipRRect(
                  borderRadius: const BorderRadius.all(Corner.photo),
                  child: FindFlight(
                    tag: find.tag,
                    child: FindImage(find.photo),
                  ),
                ),
              ),
            ),
            const SizedBox(width: Gap.md),
            Expanded(
              child: ExcludeSemantics(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(find.title, style: type.label.copyWith(fontSize: 16)),
                    const SizedBox(height: Gap.xxs),
                    fact ??
                        FindPrice(
                          find.price,
                          style: type.label.copyWith(
                            color: context.palette.spot(find.spot),
                            fontWeight: const FontWeight(600),
                          ),
                        ),
                    ?below,
                  ],
                ),
              ),
            ),
            FrameSave(
              saved: find.saved,
              label: find.saveLabel,
              onChanged: find.onSave,
            ),
          ],
        ),
      ),
    );
  }
}
