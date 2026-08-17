import 'package:flutter/material.dart';

import '../../app/theme/lookta_tokens.dart';
import '../../l10n/l10n.dart';

/// How prominently a [LooktaSection] states its heading.
enum LooktaSectionDensity {
  /// Page-level heading for a section that stands on its own.
  editorial,

  /// Rail-level heading for one band inside a scrolling feed.
  ///
  /// The expressive boards title a feed band with a `titleMedium` label beside
  /// its action rather than with a page heading, so several bands can follow
  /// each other without each one reading as a new screen.
  rail,
}

/// Reusable editorial section with an optional action.
class LooktaSection extends StatelessWidget {
  /// Creates a titled page section.
  const LooktaSection({
    required this.title,
    required this.child,
    this.body,
    this.actionLabel,
    this.onAction,
    this.density = LooktaSectionDensity.editorial,
    super.key,
  });

  /// Section heading.
  final String title;

  /// Optional supporting copy.
  final String? body;

  /// Optional action label.
  final String? actionLabel;

  /// Optional action callback.
  final VoidCallback? onAction;

  /// How prominently the heading is stated.
  final LooktaSectionDensity density;

  /// Section content.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final rail = density == LooktaSectionDensity.rail;
    return Semantics(
      container: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        title,
                        style: rail
                            ? textTheme.titleMedium
                            : textTheme.headlineSmall,
                      ),
                    ),
                    if (body case final body?) ...[
                      const SizedBox(height: 6),
                      Text(
                        body,
                        style: textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (actionLabel case final label?)
                TextButton(onPressed: onAction, child: Text(label)),
            ],
          ),
          SizedBox(height: rail ? 12 : 18),
          child,
        ],
      ),
    );
  }
}

/// Actionable empty state that explains the absence of content.
class LooktaEmptyState extends StatelessWidget {
  /// Creates an empty state.
  const LooktaEmptyState({
    required this.icon,
    required this.title,
    required this.body,
    this.actionLabel,
    this.onAction,
    super.key,
  });

  /// Supporting icon.
  final IconData icon;

  /// Explanation of what is empty.
  final String title;

  /// Explanation or useful next step.
  final String body;

  /// Optional next-action label.
  final String? actionLabel;

  /// Optional next action.
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      liveRegion: true,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(28),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainer,
          border: Border.all(
            color: Theme.of(context).colorScheme.outlineVariant,
          ),
          borderRadius: BorderRadius.circular(context.shapes.medium),
        ),
        child: Column(
          children: [
            Icon(icon, size: 42, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 14),
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              body,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            if (actionLabel case final label?) ...[
              const SizedBox(height: 18),
              FilledButton.tonal(onPressed: onAction, child: Text(label)),
            ],
          ],
        ),
      ),
    );
  }
}

/// Inline, retryable failure that leaves the surrounding page usable.
class LooktaInlineError extends StatelessWidget {
  /// Creates an inline failure card.
  const LooktaInlineError({
    required this.message,
    this.onRetry,
    this.contentRemainsAvailable = false,
    this.runIdentifier,
    super.key,
  });

  /// Plain-language failure summary.
  final String message;

  /// Safe retry action.
  final VoidCallback? onRetry;

  /// Whether existing page content remains useful.
  final bool contentRemainsAvailable;

  /// Optional selectable identifier for operational surfaces.
  final String? runIdentifier;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      liveRegion: true,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Color.alphaBlend(
            Theme.of(context).colorScheme.error.withValues(alpha: 0.1),
            Theme.of(context).colorScheme.surfaceContainerLow,
          ),
          border: Border.all(
            color: Theme.of(context).colorScheme.error.withValues(alpha: 0.48),
          ),
          borderRadius: BorderRadius.circular(context.shapes.large),
        ),
        child: Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 12,
          runSpacing: 12,
          children: [
            Icon(
              Icons.error_outline_rounded,
              color: Theme.of(context).colorScheme.error,
            ),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 620),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(message),
                  if (contentRemainsAvailable)
                    Text(
                      context.l10n.existingContentAvailable,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  if (runIdentifier case final identifier?)
                    SelectableText(
                      identifier,
                      style: context.operationalTextStyle,
                    ),
                ],
              ),
            ),
            if (onRetry case final retry?) LooktaRetryButton(onPressed: retry),
          ],
        ),
      ),
    );
  }
}

/// Consistent retry action for safe, repeatable reads.
class LooktaRetryButton extends StatelessWidget {
  /// Creates a retry action.
  const LooktaRetryButton({required this.onPressed, super.key});

  /// Repeats the failed read.
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: onPressed,
      icon: const Icon(Icons.refresh_rounded),
      label: Text(context.l10n.retry),
    );
  }
}

/// Gentle composition-preserving loading placeholder.
class LooktaSkeleton extends StatefulWidget {
  /// Creates a skeleton block.
  const LooktaSkeleton({
    this.width,
    this.height,
    this.borderRadius = const BorderRadius.all(Radius.circular(14)),
    this.expand = false,
    super.key,
  });

  /// Optional fixed width.
  final double? width;

  /// Optional fixed height.
  final double? height;

  /// Skeleton shape.
  final BorderRadiusGeometry borderRadius;

  /// Whether to fill all available space.
  final bool expand;

  @override
  State<LooktaSkeleton> createState() => _LooktaSkeletonState();
}

class _LooktaSkeletonState extends State<LooktaSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool? _animationsDisabled;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
      lowerBound: 0.42,
      upperBound: 0.78,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final disabled = MediaQuery.disableAnimationsOf(context);
    if (_animationsDisabled == disabled) {
      return;
    }
    _animationsDisabled = disabled;
    if (disabled) {
      _controller
        ..stop()
        ..value = 0.58;
    } else {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: context.l10n.contentLoading,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) =>
            Opacity(opacity: _controller.value, child: child),
        child: Container(
          width: widget.expand && widget.width == null
              ? double.infinity
              : widget.width,
          height: widget.expand && widget.height == null
              ? double.infinity
              : widget.height,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainer,
            borderRadius: widget.borderRadius,
          ),
        ),
      ),
    );
  }
}

/// Product-card-shaped loading placeholder.
class LooktaProductCardSkeleton extends StatelessWidget {
  /// Creates a product-card skeleton.
  const LooktaProductCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLow,
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(context.shapes.medium),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: LooktaSkeleton(
              expand: true,
              borderRadius: BorderRadius.all(Radius.circular(27)),
            ),
          ),
          Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LooktaSkeleton(width: 72, height: 12),
                SizedBox(height: 10),
                LooktaSkeleton(expand: true, height: 18),
                SizedBox(height: 8),
                LooktaSkeleton(width: 112, height: 14),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Product-detail-shaped loading placeholder.
class LooktaProductDetailSkeleton extends StatelessWidget {
  /// Creates a product-detail skeleton.
  const LooktaProductDetailSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final gallery = const AspectRatio(
          aspectRatio: 0.92,
          child: LooktaSkeleton(
            expand: true,
            borderRadius: BorderRadius.all(Radius.circular(32)),
          ),
        );
        const copy = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            LooktaSkeleton(width: 88, height: 14),
            SizedBox(height: 16),
            LooktaSkeleton(expand: true, height: 34),
            SizedBox(height: 12),
            LooktaSkeleton(width: 150, height: 24),
            SizedBox(height: 28),
            LooktaSkeleton(expand: true, height: 108),
          ],
        );
        if (constraints.maxWidth >= 840) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 11, child: gallery),
              const SizedBox(width: 40),
              Expanded(flex: 9, child: copy),
            ],
          );
        }
        return Column(children: [gallery, const SizedBox(height: 28), copy]);
      },
    );
  }
}
