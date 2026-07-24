import 'package:flutter/material.dart';

import '../../app/theme/lookta_tokens.dart';
import '../../l10n/l10n.dart';

/// Compact bilingual Lookta wordmark.
class LooktaWordmark extends StatelessWidget {
  /// Creates the wordmark.
  const LooktaWordmark({this.compact = false, super.key});

  /// Whether to use the navigation-sized form.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      label: context.l10n.appName,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: compact ? 30 : 38,
            height: compact ? 30 : 38,
            decoration: BoxDecoration(
              color: context.lookta.ink,
              borderRadius: BorderRadius.circular(compact ? 10 : 13),
            ),
            alignment: Alignment.center,
            child: Text(
              'ل',
              style: TextStyle(
                color: context.lookta.paper,
                fontSize: compact ? 17 : 22,
                height: 1,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Text(
            context.l10n.appName,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
              letterSpacing: -0.6,
            ),
          ),
        ],
      ),
    );
  }
}
