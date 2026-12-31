import 'package:lookta_ui/lookta_ui.dart';
import 'package:material_ui/material_ui.dart';

/// A labelled text box.
class PaperField extends StatelessWidget {
  /// Creates a text box.
  const PaperField({
    required this.controller,
    required this.label,
    this.autofocus = false,
    this.onSubmitted,
    this.onChanged,
    this.keyboardType,
    this.maxLength,
    this.textCapitalization = TextCapitalization.sentences,
    super.key,
  });

  /// Holds the text.
  final TextEditingController controller;

  /// What to write.
  final String label;

  /// Whether to open the keyboard at once.
  final bool autofocus;

  /// Called when the reader finishes.
  final ValueChanged<String>? onSubmitted;

  /// Called on every change.
  final ValueChanged<String>? onChanged;

  /// Which keyboard to show.
  final TextInputType? keyboardType;

  /// The most characters it takes.
  final int? maxLength;

  /// What the keyboard capitalises.
  final TextCapitalization textCapitalization;

  @override
  Widget build(BuildContext context) => TextField(
    controller: controller,
    autofocus: autofocus,
    onSubmitted: onSubmitted,
    onChanged: onChanged,
    keyboardType: keyboardType,
    maxLength: maxLength,
    style: context.type.body,
    textCapitalization: textCapitalization,
    decoration: InputDecoration(
      labelText: label,
      counterText: '',
      labelStyle: context.type.label.tint(context.palette.quiet),
      contentPadding: const EdgeInsets.all(Gap.md),
      enabledBorder: OutlineInputBorder(
        borderRadius: const BorderRadius.all(Corner.control),
        borderSide: BorderSide(color: context.palette.edge),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: const BorderRadius.all(Corner.control),
        borderSide: BorderSide(color: context.palette.ink, width: 2),
      ),
    ),
  );
}
