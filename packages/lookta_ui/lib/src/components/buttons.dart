import 'package:flutter/widgets.dart';

import '../icons.dart';
import '../theme.dart';
import '../tokens/space.dart';
import 'pressable.dart';
import 'vellum.dart';

/// A filled button.
///
/// Ink by default. [InkButton.action] is tangerine, and a screen gets one.
class InkButton extends StatelessWidget {
  /// Creates an ink button.
  const InkButton({
    required this.label,
    required this.onTap,
    this.glyph,
    super.key,
  }) : _action = false;

  /// Creates the one tangerine button on a screen.
  const InkButton.action({
    required this.label,
    required this.onTap,
    this.glyph,
    super.key,
  }) : _action = true;

  /// What happens, as a verb.
  final String label;

  /// Does it.
  final VoidCallback? onTap;

  /// Drawing after the label.
  final LooktaGlyph? glyph;

  final bool _action;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final color = _action ? palette.onAction : palette.paper;
    return Opacity(
      opacity: onTap == null ? 0.4 : 1,
      child: Pressable(
        onTap: onTap,
        pressedScale: 0.97,
        child: Container(
          constraints: const BoxConstraints(minHeight: 52),
          padding: const EdgeInsets.symmetric(
            horizontal: Gap.lg,
            vertical: Gap.sm,
          ),
          decoration: BoxDecoration(
            color: _action ? palette.action : palette.ink,
            borderRadius: const BorderRadius.all(Corner.control),
          ),
          child: _ButtonContent(label: label, glyph: glyph, color: color),
        ),
      ),
    );
  }
}

/// An outlined button for the quieter choice.
class QuietButton extends StatelessWidget {
  /// Creates an outlined button.
  const QuietButton({
    required this.label,
    required this.onTap,
    this.glyph,
    super.key,
  });

  /// What happens, as a verb.
  final String label;

  /// Does it.
  final VoidCallback? onTap;

  /// Drawing after the label.
  final LooktaGlyph? glyph;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Pressable(
      onTap: onTap,
      pressedScale: 0.97,
      child: Container(
        constraints: const BoxConstraints(minHeight: Gap.touch),
        padding: const EdgeInsets.symmetric(
          horizontal: Gap.md,
          vertical: Gap.sm,
        ),
        decoration: BoxDecoration(
          border: Border.all(color: palette.edge),
          borderRadius: const BorderRadius.all(Corner.control),
        ),
        child: _ButtonContent(label: label, glyph: glyph, color: palette.ink),
      ),
    );
  }
}

class _ButtonContent extends StatelessWidget {
  const _ButtonContent({
    required this.label,
    required this.glyph,
    required this.color,
  });

  final String label;
  final LooktaGlyph? glyph;
  final Color color;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    mainAxisSize: MainAxisSize.min,
    children: [
      Flexible(
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: context.type.label.copyWith(fontSize: 15, color: color),
        ),
      ),
      if (glyph case final glyph?) ...[
        const SizedBox(width: Gap.xs),
        LooktaIcon(glyph, size: 20, color: color),
      ],
    ],
  );
}

/// A square icon control with a spoken name.
class IconAction extends StatelessWidget {
  /// Creates an icon control.
  const IconAction({
    required this.glyph,
    required this.label,
    required this.onTap,
    this.plate = false,
    super.key,
  });

  /// The drawing.
  final LooktaGlyph glyph;

  /// Spoken name.
  final String label;

  /// What it does.
  final VoidCallback? onTap;

  /// Whether to sit on a disc of vellum, for use over a photograph.
  final bool plate;

  @override
  Widget build(BuildContext context) {
    final icon = LooktaIcon(
      glyph,
      size: 22,
      color: context.palette.ink.withValues(alpha: onTap == null ? 0.35 : 1),
    );
    return Pressable(
      label: label,
      onTap: onTap,
      pressedScale: 0.9,
      child: SizedBox.square(
        dimension: Gap.touch,
        child: Center(
          child: plate
              ? Vellum(
                  laid: 1 - VellumBehind.of(context),
                  radius: const Radius.circular(20),
                  child: SizedBox.square(
                    dimension: 40,
                    child: Center(child: icon),
                  ),
                )
              : icon,
        ),
      ),
    );
  }
}
