import 'package:flutter/widgets.dart';

import '../theme.dart';
import '../tokens/space.dart';
import '../tokens/type.dart';

/// A page or section with nothing in it yet, and what to do about that.
class EmptyPage extends StatelessWidget {
  /// Creates an empty state.
  const EmptyPage({
    required this.title,
    required this.message,
    this.action,
    super.key,
  });

  /// What is missing.
  final String title;

  /// How to fill it.
  final String message;

  /// The way there.
  final Widget? action;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.symmetric(
      horizontal: Gap.margin(context),
      vertical: Gap.section,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: context.type.headline),
        const SizedBox(height: Gap.xs),
        Text(message, style: context.type.body.tint(context.palette.quiet)),
        if (action case final action?) ...[
          const SizedBox(height: Gap.lg),
          action,
        ],
      ],
    ),
  );
}

/// Something did not load. Says what still works, and offers another try.
class TroublePage extends StatelessWidget {
  /// Creates a failure state.
  const TroublePage({
    required this.title,
    required this.message,
    required this.action,
    super.key,
  });

  /// What went wrong, without blame or codes.
  final String title;

  /// What the reader can still do.
  final String message;

  /// Tries again.
  final Widget action;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: EmptyPage(title: title, message: message, action: action),
  );
}

/// Says how old an edition is, when that matters.
class StaleNote extends StatelessWidget {
  /// Creates a note.
  const StaleNote(this.text, {super.key});

  /// The note, with its date.
  final String text;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: EdgeInsets.symmetric(
      horizontal: Gap.margin(context),
      vertical: Gap.sm,
    ),
    decoration: BoxDecoration(
      border: Border.symmetric(
        horizontal: BorderSide(color: context.palette.hairline),
      ),
    ),
    child: Text(text, style: context.type.caption.tint(context.palette.quiet)),
  );
}

/// Holds a photograph's place while a page is still on its way.
class LoadingPlate extends StatelessWidget {
  /// Creates a plate.
  const LoadingPlate({this.aspectRatio = 4 / 5, super.key});

  /// Width over height.
  final double aspectRatio;

  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: aspectRatio,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: context.palette.hairline,
        borderRadius: const BorderRadius.all(Corner.photo),
      ),
    ),
  );
}
