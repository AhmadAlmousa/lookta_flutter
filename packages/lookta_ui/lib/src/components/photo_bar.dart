import 'package:material_ui/material_ui.dart';

import '../icons.dart';
import '../theme.dart';
import '../tokens/space.dart';
import '../tokens/type.dart';
import 'buttons.dart';
import 'vellum.dart';

/// Page controls that float over the opening photograph, then become a bar.
///
/// Over the photograph the controls sit on discs of vellum. Once it has scrolled
/// away the vellum closes up into a bar and carries the page's [title], so they
/// never sit on top of words.
class PhotoBar extends StatefulWidget {
  /// Creates the controls over [child], a page that scrolls vertically.
  const PhotoBar({
    required this.title,
    required this.photoHeight,
    required this.backLabel,
    required this.child,
    this.trailing,
    super.key,
  });

  /// The page's name, shown once the photograph is gone.
  final String title;

  /// How tall the opening photograph is.
  final double photoHeight;

  /// Spoken name of the way back.
  final String backLabel;

  /// A second control, at the far end.
  final Widget? trailing;

  /// The scrolling page.
  final Widget child;

  @override
  State<PhotoBar> createState() => _PhotoBarState();
}

class _PhotoBarState extends State<PhotoBar> {
  final _solid = ValueNotifier<double>(0);

  @override
  void dispose() {
    _solid.dispose();
    super.dispose();
  }

  bool _follow(ScrollNotification scroll) {
    if (scroll.metrics.axis != Axis.vertical || scroll.depth > 0) return false;
    final bar = MediaQuery.paddingOf(context).top + 56;
    final left = widget.photoHeight - bar - scroll.metrics.pixels;
    _solid.value = (1 - left / 24).clamp(0, 1);
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final top = MediaQuery.paddingOf(context).top;
    return Stack(
      fit: StackFit.expand,
      children: [
        NotificationListener<ScrollNotification>(
          onNotification: _follow,
          child: widget.child,
        ),
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: top + 56,
          child: VellumBehind(
            notifier: _solid,
            child: ValueListenableBuilder(
              valueListenable: _solid,
              builder: (context, solid, row) => Vellum(
                laid: solid,
                border: Border(
                  bottom: BorderSide(
                    color: palette.hairline.withValues(alpha: solid),
                  ),
                ),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(Gap.xs, top, Gap.xs, 0),
                  child: Row(
                    children: [
                      IconAction(
                        plate: true,
                        glyph: LooktaGlyph.back,
                        label: widget.backLabel,
                        onTap: () => Navigator.of(context).maybePop(),
                      ),
                      Expanded(
                        child: ExcludeSemantics(
                          child: Opacity(
                            opacity: solid,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: Gap.xs,
                              ),
                              child: Text(
                                widget.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.center,
                                style: context.type.label.tint(palette.ink),
                              ),
                            ),
                          ),
                        ),
                      ),
                      widget.trailing ?? const SizedBox(width: Gap.touch),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
