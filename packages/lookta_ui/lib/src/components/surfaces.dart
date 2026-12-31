import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';

import '../motion/haptics.dart';
import '../theme.dart';
import '../tokens/motion.dart';
import '../tokens/space.dart';

/// Opens a sheet of paper over the page, which drops out of focus behind it.
Future<T?> showPaperSheet<T>(
  BuildContext context, {
  required String title,
  required WidgetBuilder builder,
}) {
  LooktaHaptics.chosen();
  final navigator = Navigator.of(context);
  final words = MaterialLocalizations.of(context);
  return navigator.push(
    _SheetRoute<T>(
      capturedThemes: InheritedTheme.capture(
        from: context,
        to: navigator.context,
      ),
      barrierLabel: words.scrimLabel,
      barrierOnTapHint: words.scrimOnTapHint(words.bottomSheetLabel),
      modalBarrierColor: Theme.of(context).bottomSheetTheme.modalBarrierColor,
      isScrollControlled: true,
      useSafeArea: true,
      sheetAnimationStyle: context.reduceMotion
          ? const AnimationStyle(
              duration: LooktaFades.swap,
              reverseDuration: LooktaFades.swap,
            )
          : const AnimationStyle(
              duration: Duration(milliseconds: 330),
              reverseDuration: Duration(milliseconds: 220),
              curve: LooktaFades.curve,
            ),
      builder: (context) => PaperSheet(title: title, child: builder(context)),
    ),
  );
}

/// A bottom sheet that takes the page out of focus as it rises.
class _SheetRoute<T> extends ModalBottomSheetRoute<T> {
  _SheetRoute({
    required super.builder,
    required super.isScrollControlled,
    super.capturedThemes,
    super.barrierLabel,
    super.barrierOnTapHint,
    super.modalBarrierColor,
    super.useSafeArea,
    super.sheetAnimationStyle,
    // The sheet draws its own.
  }) : super(showDragHandle: false);

  static const _blur = 8.0;

  @override
  Widget buildModalBarrier() => AnimatedBuilder(
    animation: animation!,
    builder: (context, barrier) {
      final sigma = _blur * animation!.value;
      return BackdropFilter(
        enabled: sigma > 0,
        filter: ImageFilter.blur(
          sigmaX: sigma,
          sigmaY: sigma,
          tileMode: TileMode.mirror,
        ),
        child: barrier,
      );
    },
    child: super.buildModalBarrier(),
  );
}

/// The inside of a sheet: a grip, a title and content that can scroll.
class PaperSheet extends StatelessWidget {
  /// Creates sheet content.
  const PaperSheet({required this.title, required this.child, super.key});

  /// What the sheet is for.
  final String title;

  /// Its content.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final margin = Gap.margin(context);
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          margin,
          Gap.sm,
          margin,
          Gap.lg + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(
              child: Container(
                width: 32,
                height: 3,
                color: context.palette.edge,
              ),
            ),
            const SizedBox(height: Gap.md),
            Semantics(
              header: true,
              child: Text(title, style: context.type.headline),
            ),
            const SizedBox(height: Gap.sm),
            child,
          ],
        ),
      ),
    );
  }
}

/// Says what just happened, and offers to take it back.
void showNotice(
  BuildContext context,
  String message, {
  String? undoLabel,
  VoidCallback? onUndo,
}) {
  final messenger = ScaffoldMessenger.of(context)..clearSnackBars();
  messenger.showSnackBar(
    SnackBar(
      content: Text(message),
      persist: false,
      duration: const Duration(seconds: 4),
      action: undoLabel == null || onUndo == null
          ? null
          : SnackBarAction(
              label: undoLabel,
              onPressed: () {
                LooktaHaptics.caught();
                onUndo();
              },
            ),
    ),
  );
}
