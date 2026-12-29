import 'package:material_ui/material_ui.dart';

import '../icons.dart';
import '../theme.dart';
import '../tokens/space.dart';
import '../tokens/type.dart';
import 'buttons.dart';

/// The search box, large enough to be a destination of its own.
class SearchField extends StatelessWidget {
  /// Creates a search box.
  const SearchField({
    required this.controller,
    required this.hint,
    required this.clearLabel,
    this.focusNode,
    super.key,
  });

  /// Holds the query.
  final TextEditingController controller;

  /// What can be searched for.
  final String hint;

  /// Spoken name of the clear control.
  final String clearLabel;

  /// Focus, so a screen can open the keyboard.
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final type = context.type;
    OutlineInputBorder border(Color color, double width) => OutlineInputBorder(
      borderRadius: const BorderRadius.all(Corner.control),
      borderSide: BorderSide(color: color, width: width),
    );
    return ValueListenableBuilder(
      valueListenable: controller,
      builder: (context, value, _) => TextField(
        controller: controller,
        focusNode: focusNode,
        style: type.body,
        textInputAction: TextInputAction.search,
        onTapOutside: (_) => FocusScope.of(context).unfocus(),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: type.body.tint(palette.quiet),
          filled: true,
          fillColor: palette.raised,
          contentPadding: const EdgeInsets.symmetric(vertical: Gap.sm),
          prefixIcon: Center(
            widthFactor: 1,
            child: LooktaIcon(
              LooktaGlyph.explore,
              size: 22,
              color: palette.ink,
            ),
          ),
          prefixIconConstraints: const BoxConstraints(
            minWidth: Gap.touch,
            minHeight: Gap.touch,
          ),
          suffixIcon: value.text.isEmpty
              ? null
              : IconAction(
                  glyph: LooktaGlyph.close,
                  label: clearLabel,
                  onTap: controller.clear,
                ),
          enabledBorder: border(palette.edge, 1),
          focusedBorder: border(palette.ink, 2),
        ),
      ),
    );
  }
}
