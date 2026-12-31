import 'package:flutter/widgets.dart';

import '../icons.dart';
import '../motion/haptics.dart';
import '../motion/spring_builder.dart';
import '../theme.dart';
import '../tokens/motion.dart';
import '../tokens/space.dart';
import 'pressable.dart';

/// One option that can be switched on beside others.
class ChoiceTile extends StatelessWidget {
  /// Creates an option.
  const ChoiceTile({
    required this.label,
    required this.selected,
    required this.onTap,
    super.key,
  });

  /// The option.
  final String label;

  /// Whether it is on.
  final bool selected;

  /// Switches it.
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Pressable(
      selected: selected,
      pressedScale: 0.95,
      onTap: () {
        LooktaHaptics.chosen();
        onTap();
      },
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: Gap.touch),
        // As wide as its words, so options sit side by side in a wrap.
        child: Center(
          widthFactor: 1,
          heightFactor: 1,
          child: AnimatedContainer(
            duration: LooktaFades.swap,
            curve: LooktaFades.curve,
            padding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: Gap.xs,
            ),
            decoration: BoxDecoration(
              color: selected ? palette.ink : palette.ink.withValues(alpha: 0),
              border: Border.all(color: selected ? palette.ink : palette.edge),
              borderRadius: const BorderRadius.all(Corner.control),
            ),
            child: Text(
              label,
              style: context.type.label.copyWith(
                color: selected ? palette.paper : palette.ink,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Options in one row that scrolls sideways when it has to.
class ChoiceRow<T> extends StatelessWidget {
  /// Creates a row.
  const ChoiceRow({
    required this.options,
    required this.labelOf,
    required this.isSelected,
    required this.onTap,
    this.leading,
    super.key,
  });

  /// The options, in reading order.
  final List<T> options;

  /// Names an option.
  final String Function(T option) labelOf;

  /// Whether an option is on.
  final bool Function(T option) isSelected;

  /// Called with the tapped option.
  final ValueChanged<T> onTap;

  /// A control before the first option.
  final Widget? leading;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    padding: EdgeInsets.symmetric(horizontal: Gap.margin(context)),
    child: IntrinsicHeight(
      child: Row(
        children: [
          if (leading case final leading?) ...[
            leading,
            const SizedBox(width: Gap.xs),
          ],
          for (final option in options)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: Gap.xs),
              child: ChoiceTile(
                label: labelOf(option),
                selected: isSelected(option),
                onTap: () => onTap(option),
              ),
            ),
        ],
      ),
    ),
  );
}

/// A few exclusive options, with an underline that slides between them.
class TabChoice<T> extends StatelessWidget {
  /// Creates the choice.
  const TabChoice({
    required this.options,
    required this.value,
    required this.labelOf,
    required this.onChanged,
    super.key,
  });

  /// The options, in reading order.
  final List<T> options;

  /// The chosen one.
  final T value;

  /// Names an option.
  final String Function(T option) labelOf;

  /// Called with a new choice.
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    // Equal slots would break enlarged words in half.
    if (context.largeText && options.length > 2) {
      return Wrap(
        spacing: Gap.xs,
        runSpacing: Gap.xs,
        children: [
          for (final option in options)
            ChoiceTile(
              label: labelOf(option),
              selected: option == value,
              onTap: () => onChanged(option),
            ),
        ],
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final slot = constraints.maxWidth / options.length;
        return Stack(
          children: [
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: ColoredBox(
                color: palette.hairline,
                child: const SizedBox(height: 1),
              ),
            ),
            Row(
              children: [
                for (final option in options)
                  Expanded(
                    child: Pressable(
                      selected: option == value,
                      onTap: () {
                        if (option != value) LooktaHaptics.chosen();
                        onChanged(option);
                      },
                      child: Container(
                        constraints: const BoxConstraints(minHeight: Gap.touch),
                        alignment: Alignment.center,
                        padding: const EdgeInsets.symmetric(
                          vertical: Gap.xs,
                          horizontal: Gap.xxs,
                        ),
                        child: Text(
                          labelOf(option),
                          textAlign: TextAlign.center,
                          style: context.type.label.copyWith(
                            color: option == value
                                ? palette.ink
                                : palette.quiet,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            SpringBuilder(
              value: options.indexOf(value).toDouble(),
              spring: LooktaSprings.select,
              builder: (context, at, child) => PositionedDirectional(
                start: slot * at,
                bottom: 0,
                width: slot,
                height: 2,
                child: child!,
              ),
              child: ColoredBox(color: palette.ink),
            ),
          ],
        );
      },
    );
  }
}

/// A setting that is on or off.
class ToggleRow extends StatelessWidget {
  /// Creates a setting.
  const ToggleRow({
    required this.label,
    required this.value,
    required this.onChanged,
    this.note,
    super.key,
  });

  /// The setting.
  final String label;

  /// What it does, in a sentence.
  final String? note;

  /// Whether it is on.
  final bool value;

  /// Called with the new state.
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Pressable(
      toggled: value,
      onTap: () {
        LooktaHaptics.chosen();
        onChanged(!value);
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: Gap.md),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: context.type.body),
                  if (note case final note?)
                    Text(
                      note,
                      style: context.type.caption.copyWith(
                        color: palette.quiet,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: Gap.md),
            SpringBuilder(
              value: value ? 1 : 0,
              spring: LooktaSprings.select,
              builder: (context, t, _) => CustomPaint(
                size: const Size(44, 26),
                painter: _SwitchPainter(
                  t: Directionality.of(context) == TextDirection.rtl
                      ? 1 - t
                      : t,
                  on: t.clamp(0, 1),
                  ink: palette.ink,
                  edge: palette.edge,
                  paper: palette.paper,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SwitchPainter extends CustomPainter {
  const _SwitchPainter({
    required this.t,
    required this.on,
    required this.ink,
    required this.edge,
    required this.paper,
  });

  final double t;
  final double on;
  final Color ink;
  final Color edge;
  final Color paper;

  @override
  void paint(Canvas canvas, Size size) {
    final track = RRect.fromRectAndRadius(Offset.zero & size, Corner.control);
    canvas
      ..drawRRect(track, Paint()..color = Color.lerp(paper, ink, on)!)
      ..drawRRect(
        track.deflate(0.75),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = Color.lerp(edge, ink, on)!,
      )
      ..drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(5 + 18 * t, 5, 16, 16),
          Corner.photo,
        ),
        Paint()..color = Color.lerp(edge, paper, on)!,
      );
  }

  @override
  bool shouldRepaint(_SwitchPainter oldDelegate) =>
      oldDelegate.t != t || oldDelegate.ink != ink;
}

/// A setting that opens somewhere else and shows its current value.
class SettingRow extends StatelessWidget {
  /// Creates a setting.
  const SettingRow({
    required this.label,
    required this.onTap,
    this.value,
    super.key,
  });

  /// The setting.
  final String label;

  /// Its current value.
  final String? value;

  /// Opens it.
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final quiet = context.palette.quiet;
    final name = Text(label, style: context.type.body);
    final value = this.value;
    final style = context.type.label.copyWith(color: quiet);
    return Pressable(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Row(
          children: [
            if (value == null)
              Expanded(child: name)
            else if (context.largeText)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: Gap.xs),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      name,
                      Text(value, style: style),
                    ],
                  ),
                ),
              )
            else ...[
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(child: name),
                    const SizedBox(width: Gap.md),
                    Flexible(
                      child: Text(
                        value,
                        textAlign: TextAlign.end,
                        style: style,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(width: Gap.xs),
            LooktaIcon(LooktaGlyph.forward, size: 18, color: quiet),
          ],
        ),
      ),
    );
  }
}

/// A dual-handle range with a label for each end.
class RangeChoice extends StatelessWidget {
  /// Creates a range over 0 to [max].
  const RangeChoice({
    required this.start,
    required this.end,
    required this.max,
    required this.startLabel,
    required this.endLabel,
    required this.onChanged,
    super.key,
  });

  /// Lower bound.
  final double start;

  /// Upper bound.
  final double end;

  /// The far end of the scale.
  final double max;

  /// Spoken name of the lower handle.
  final String startLabel;

  /// Spoken name of the upper handle.
  final String endLabel;

  /// Called while either handle moves.
  final void Function(double start, double end) onChanged;

  static const _handle = 24.0;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth - _handle;
        final step = max / 20;
        Widget handle(double value, String label, ValueChanged<double> move) =>
            PositionedDirectional(
              start: width * value / max - (Gap.touch - _handle) / 2,
              child: Semantics(
                slider: true,
                label: label,
                value: value.round().toString(),
                increasedValue: (value + step).round().toString(),
                decreasedValue: (value - step).round().toString(),
                onIncrease: () => move(value + step),
                onDecrease: () => move(value - step),
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onHorizontalDragUpdate: (details) {
                    final sign = Directionality.of(context) == TextDirection.rtl
                        ? -1
                        : 1;
                    move(value + details.delta.dx * sign * max / width);
                  },
                  child: SizedBox.square(
                    dimension: Gap.touch,
                    child: Center(
                      child: Container(
                        width: _handle,
                        height: _handle,
                        decoration: BoxDecoration(
                          color: palette.raised,
                          border: Border.all(color: palette.ink, width: 2),
                          borderRadius: const BorderRadius.all(Corner.photo),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
        return SizedBox(
          height: Gap.touch,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: AlignmentDirectional.centerStart,
            children: [
              Container(height: 2, color: palette.hairline),
              PositionedDirectional(
                start: width * start / max + _handle / 2,
                width: width * (end - start) / max,
                child: Container(height: 2, color: palette.ink),
              ),
              handle(
                start,
                startLabel,
                (value) => onChanged(value.clamp(0, end - step), end),
              ),
              handle(
                end,
                endLabel,
                (value) => onChanged(start, value.clamp(start + step, max)),
              ),
            ],
          ),
        );
      },
    );
  }
}
