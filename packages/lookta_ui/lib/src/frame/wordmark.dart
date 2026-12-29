import 'package:flutter/widgets.dart';

import '../theme.dart';
import '../tokens/space.dart';
import 'frame.dart';

/// Lookta's wordmark: a framed ل beside the name.
class LooktaWordmark extends StatelessWidget {
  /// Creates the wordmark, with [name] in the reader's language.
  const LooktaWordmark({required this.name, this.markOnly = false, super.key});

  /// The spoken and written name.
  final String name;

  /// Whether to show only the framed letter.
  final bool markOnly;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    return Semantics(
      header: true,
      label: name,
      child: ExcludeSemantics(
        // A logo keeps its size when the reader enlarges text.
        child: MediaQuery.withNoTextScaling(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Frame(
                arm: 7,
                stroke: 2.5,
                child: SizedBox.square(
                  dimension: 32,
                  child: Center(
                    child: Text(
                      'ل',
                      style: type.title.copyWith(
                        fontWeight: const FontWeight(750),
                        height: 1,
                      ),
                    ),
                  ),
                ),
              ),
              if (!markOnly) ...[
                const SizedBox(width: Gap.sm),
                Text(
                  name,
                  style: type.title.copyWith(
                    fontSize: 22,
                    height: 1.4,
                    fontWeight: const FontWeight(750),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
