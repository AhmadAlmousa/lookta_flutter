/// Edit mode: the real Home, with handles on it.
///
/// The blocks here are the same widget classes a shopper sees, wrapped in
/// chrome. That is the whole argument for editing on Home rather than in a
/// builder — nothing on this screen is a stand-in for the real thing.
///
/// Two input models, one layout. A resize grip is a mouse gesture: eight
/// points across, needing pixel accuracy, and entirely covered by a thumb. So
/// touch resizes with chips in a sheet instead, and the *authored* twelve
/// column layout is what both of them edit. See decision 36.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/lookta_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/lookta_state_widgets.dart';
import '../../catalog/domain/discovery_models.dart';
import '../../catalog/domain/homepage_grid.dart';
import '../../catalog/presentation/widgets/home_grid.dart';
import '../application/admin_providers.dart';
import '../application/homepage_editor_controller.dart';
import '../data/admin_repository.dart';
import '../domain/homepage_layout_models.dart';
import 'admin_widgets.dart';
import 'homepage_block_sheet.dart';

/// Width the canvas is rendered at for each previewed viewport.
///
/// The chips exist on every platform, not only on a desktop. An administrator
/// arranging Home on a phone would otherwise author something that reads
/// correctly under their thumb and wrongly on every laptop, with nothing on
/// screen to say so.
const _previewWidths = <HomeGridBreakpoint, double>{
  HomeGridBreakpoint.phone: 390,
  HomeGridBreakpoint.tablet: 900,
  HomeGridBreakpoint.desktop: 1240,
};

/// How close to an edge a drag must come before the page scrolls itself.
const _autoScrollMargin = 96.0;

/// Pixels per tick of edge auto-scroll.
const _autoScrollStep = 18.0;

/// The whole editing surface.
class HomepageEditorOverlay extends ConsumerStatefulWidget {
  /// Creates the overlay.
  const HomepageEditorOverlay({
    required this.controller,
    required this.onExit,
    super.key,
  });

  /// State this overlay edits.
  final HomepageEditorController controller;

  /// Leaves edit mode. Never publishes.
  final VoidCallback onExit;

  @override
  ConsumerState<HomepageEditorOverlay> createState() =>
      _HomepageEditorOverlayState();
}

class _HomepageEditorOverlayState extends ConsumerState<HomepageEditorOverlay> {
  final _scroll = ScrollController();
  HomeGridBreakpoint? _preview;
  var _autoScrolling = false;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// Scrolls the canvas while a drag hovers near the top or bottom edge.
  ///
  /// `Draggable` does not scroll its ancestor, so a Home longer than the
  /// viewport could otherwise only be reordered within one screenful — which
  /// on a phone is about two blocks.
  void _autoScroll(Offset globalPosition) {
    if (!_scroll.hasClients) return;
    final height = MediaQuery.sizeOf(context).height;
    final delta = switch (globalPosition.dy) {
      final y when y < _autoScrollMargin => -_autoScrollStep,
      final y when y > height - _autoScrollMargin => _autoScrollStep,
      _ => 0.0,
    };
    if (delta == 0) {
      _autoScrolling = false;
      return;
    }
    if (_autoScrolling) return;
    _autoScrolling = true;
    final target = (_scroll.offset + delta).clamp(
      0.0,
      _scroll.position.maxScrollExtent,
    );
    _scroll
        .animateTo(
          target,
          duration: const Duration(milliseconds: 60),
          curve: Curves.linear,
        )
        .whenComplete(() => _autoScrolling = false);
  }

  @override
  Widget build(BuildContext context) {
    // Read once here rather than in each block: the target pickers all want
    // the same repository, and a provider read per block would be a read per
    // frame of a drag.
    final repository = ref.watch(adminRepositoryProvider);
    return ValueListenableBuilder<HomepageEditorState>(
      valueListenable: widget.controller,
      builder: (context, state, _) {
        return Column(
          children: [
            _EditBar(
              controller: widget.controller,
              state: state,
              preview: _preview,
              onPreview: (value) => setState(() => _preview = value),
              onExit: widget.onExit,
              repository: repository,
            ),
            Expanded(
              child: state.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _Canvas(
                      controller: widget.controller,
                      state: state,
                      preview: _preview,
                      scroll: _scroll,
                      onDragMove: _autoScroll,
                      repository: repository,
                    ),
            ),
          ],
        );
      },
    );
  }
}

/// The bar across the top of edit mode.
class _EditBar extends StatelessWidget {
  const _EditBar({
    required this.controller,
    required this.state,
    required this.preview,
    required this.onPreview,
    required this.onExit,
    required this.repository,
  });

  final HomepageEditorController controller;
  final HomepageEditorState state;
  final HomeGridBreakpoint? preview;
  final ValueChanged<HomeGridBreakpoint?> onPreview;
  final VoidCallback onExit;
  final AdminRepository? repository;

  Future<void> _publish(BuildContext context) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await confirmAction(
      context,
      title: l10n.publishConfirmTitle,
      body: l10n.editModeUnsaved(state.blocks.length),
      confirmLabel: l10n.editModePublish,
    );
    if (!confirmed) return;
    final summary = await controller.publish();
    if (summary == null) return;
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          '${l10n.publishedNotice} '
          '${l10n.publishSummary(summary.added, summary.removed)}',
        ),
      ),
    );
  }

  Future<void> _switchMarket(BuildContext context, String? market) async {
    if (state.isDirty) {
      final confirmed = await confirmAction(
        context,
        title: context.l10n.editModeDiscard,
        body: context.l10n.editModeUnsaved(state.blocks.length),
        confirmLabel: context.l10n.editModeDiscard,
        isDestructive: true,
      );
      if (!confirmed) return;
    }
    await controller.switchMarket(market);
  }

  Future<void> _openRevisions(BuildContext context) async {
    final notice = context.l10n.revisionRestored;
    final messenger = ScaffoldMessenger.of(context);
    final layoutId = await showRevisionHistory(
      context,
      repository: repository,
      countryCode: controller.countryCode,
    );
    if (layoutId == null) return;
    if (await controller.restore(layoutId)) {
      messenger.showSnackBar(SnackBar(content: Text(notice)));
    }
  }

  Future<void> _save(BuildContext context) async {
    final notice = context.l10n.editModeSaved;
    final messenger = ScaffoldMessenger.of(context);
    if (await controller.save()) {
      messenger.showSnackBar(SnackBar(content: Text(notice)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final incomplete = state.incompleteBlocks.length;
    return Material(
      color: Theme.of(context).colorScheme.surfaceContainer,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 6,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primary,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      l10n.editModeTitle.toUpperCase(),
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: Theme.of(context).colorScheme.surface,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.1,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.editModeUndo,
                    onPressed: state.canUndo ? controller.undo : null,
                    icon: const Icon(Icons.undo_rounded),
                    visualDensity: VisualDensity.compact,
                  ),
                  IconButton(
                    tooltip: l10n.editModeRedo,
                    onPressed: state.canRedo ? controller.redo : null,
                    icon: const Icon(Icons.redo_rounded),
                    visualDensity: VisualDensity.compact,
                  ),
                  // No Spacer: this is a Wrap, so the actions flow onto a
                  // second line on a phone rather than being pushed to an
                  // edge that may not exist.
                  TextButton.icon(
                    onPressed: state.isBusy ? null : () => _save(context),
                    icon: const Icon(Icons.save_outlined, size: 18),
                    label: Text(l10n.editModeSave),
                  ),
                  // Publishing is the one action here a shopper can see, so it
                  // sits apart from the handles that were just being dragged.
                  FilledButton.icon(
                    onPressed: state.canPublish
                        ? () => _publish(context)
                        : null,
                    icon: const Icon(Icons.publish_outlined, size: 18),
                    label: Text(l10n.editModePublish),
                  ),
                  TextButton(
                    onPressed: state.isBusy ? null : onExit,
                    child: Text(l10n.editModeExit),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    l10n.editModeViewport,
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  for (final entry in [
                    (null, l10n.viewportDesktop.substring(0, 0)),
                    (HomeGridBreakpoint.phone, l10n.viewportPhone),
                    (HomeGridBreakpoint.tablet, l10n.viewportTablet),
                    (HomeGridBreakpoint.desktop, l10n.viewportDesktop),
                  ])
                    if (entry.$1 != null)
                      ChoiceChip(
                        label: Text(entry.$2),
                        selected: preview == entry.$1,
                        // Tapping the selected chip returns to the real
                        // width, so there is always a way back to editing at
                        // the size the screen actually is.
                        onSelected: (_) =>
                            onPreview(preview == entry.$1 ? null : entry.$1),
                        visualDensity: VisualDensity.compact,
                      ),
                  if (state.isDirty)
                    Text(
                      l10n.editModeUnsaved(1),
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: context.semantics.warning,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    l10n.marketLabel,
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  // A market is a different draft, not a filter on this one, so
                  // switching asks before discarding unsaved work.
                  DropdownButton<String?>(
                    value: controller.countryCode,
                    underline: const SizedBox.shrink(),
                    items: [
                      for (final market in homepageMarkets)
                        DropdownMenuItem(
                          value: market,
                          child: Text(market ?? l10n.marketDefault),
                        ),
                    ],
                    onChanged: state.isBusy
                        ? null
                        : (value) => _switchMarket(context, value),
                  ),
                  TextButton.icon(
                    onPressed: state.isBusy
                        ? null
                        : () => _openRevisions(context),
                    icon: const Icon(Icons.history_rounded, size: 16),
                    label: Text(l10n.revisionHistory),
                  ),
                ],
              ),
              if (incomplete > 0) ...[
                const SizedBox(height: 6),
                Text(
                  l10n.blockIncompleteBody(incomplete),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: context.semantics.warning,
                  ),
                ),
              ],
              if (state.failure case final failure?) ...[
                const SizedBox(height: 6),
                Text(
                  failure,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.error,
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

/// The blocks themselves, with an insert bar between each pair.
class _Canvas extends StatelessWidget {
  const _Canvas({
    required this.controller,
    required this.state,
    required this.preview,
    required this.scroll,
    required this.onDragMove,
    required this.repository,
  });

  final AdminRepository? repository;
  final HomepageEditorController controller;
  final HomepageEditorState state;
  final HomeGridBreakpoint? preview;
  final ScrollController scroll;
  final ValueChanged<Offset> onDragMove;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      controller: scroll,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: preview == null
                ? double.infinity
                : _previewWidths[preview]!,
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              // The previewed breakpoint decides the collapse, not the real
              // window: that is what makes the chips a preview rather than a
              // second layout.
              final breakpoint =
                  preview ?? HomeGridBreakpoint.of(constraints.maxWidth);
              if (state.blocks.isEmpty) {
                return Column(
                  children: [
                    LooktaEmptyState(
                      icon: Icons.dashboard_customize_outlined,
                      title: context.l10n.editModeEmptyTitle,
                      body: context.l10n.editModeEmptyBody,
                    ),
                    const SizedBox(height: 16),
                    _InsertBar(controller: controller, index: 0),
                  ],
                );
              }
              return Column(
                children: [
                  for (final (index, block) in state.blocks.indexed) ...[
                    _InsertBar(controller: controller, index: index),
                    const SizedBox(height: 8),
                    _EditableBlock(
                      key: ValueKey(block.id),
                      controller: controller,
                      block: block,
                      index: index,
                      breakpoint: breakpoint,
                      available: constraints.maxWidth,
                      onDragMove: onDragMove,
                      repository: repository,
                    ),
                    const SizedBox(height: 8),
                  ],
                  _InsertBar(
                    controller: controller,
                    index: state.blocks.length,
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

/// The dashed rule between two blocks that adds one there.
///
/// Also the drop target: dropping onto the gap between two blocks is a far
/// easier gesture to aim than dropping onto a block and hoping the editor
/// guesses which side was meant.
class _InsertBar extends StatefulWidget {
  const _InsertBar({required this.controller, required this.index});

  final HomepageEditorController controller;
  final int index;

  @override
  State<_InsertBar> createState() => _InsertBarState();
}

class _InsertBarState extends State<_InsertBar> {
  var _hovering = false;

  @override
  Widget build(BuildContext context) {
    return DragTarget<int>(
      onWillAcceptWithDetails: (details) {
        setState(() => _hovering = true);
        return true;
      },
      onLeave: (_) => setState(() => _hovering = false),
      onAcceptWithDetails: (details) {
        setState(() => _hovering = false);
        widget.controller.reorder(
          details.data,
          dropIndexFor(dragged: details.data, target: widget.index),
        );
      },
      builder: (context, candidate, rejected) {
        final active = _hovering || candidate.isNotEmpty;
        return SizedBox(
          height: active ? 44 : 32,
          child: Row(
            children: [
              Expanded(
                child: Divider(
                  color: active
                      ? Theme.of(context).colorScheme.primary
                      : Theme.of(context).colorScheme.outlineVariant,
                  thickness: active ? 3 : 1,
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton.icon(
                onPressed: () =>
                    _openPalette(context, widget.controller, widget.index),
                icon: const Icon(Icons.add_rounded, size: 16),
                label: Text(context.l10n.blockAddHere),
                style: OutlinedButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Divider(
                  color: active
                      ? Theme.of(context).colorScheme.primary
                      : Theme.of(context).colorScheme.outlineVariant,
                  thickness: active ? 3 : 1,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// One block, wrapped in the chrome that makes it editable.
class _EditableBlock extends StatelessWidget {
  const _EditableBlock({
    required this.controller,
    required this.block,
    required this.index,
    required this.breakpoint,
    required this.available,
    required this.onDragMove,
    required this.repository,
    super.key,
  });

  final AdminRepository? repository;
  final HomepageEditorController controller;
  final HomepageDraftBlock block;
  final int index;
  final HomeGridBreakpoint breakpoint;
  final double available;
  final ValueChanged<Offset> onDragMove;

  @override
  Widget build(BuildContext context) {
    final span = block.spanAt(breakpoint);
    final width = blockWidth(
      available: available,
      span: span,
      breakpoint: breakpoint,
      gap: 14,
    );
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: SizedBox(
        width: width,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // A floor under every block, whatever it draws.
            //
            // Edit mode deliberately loads no products, and the presentations
            // that are *made* of products — rail, grid, list — render nothing
            // at all without them. Without this the chrome of such a block had
            // no height to live in and could not be tapped: an administrator
            // could see a rail on the canvas and neither open nor delete it.
            _BlockPlaceholder(block: block),
            // The block as a shopper would see it, not a mock of one. Left
            // unpositioned on purpose: the Stack then takes the taller of the
            // two, so the placeholder is a floor rather than a cage. Forcing
            // the block to the placeholder's exact height made every block
            // whose title sits below its artwork overflow.
            IgnorePointer(child: HomeBlock(section: _preview(context, block))),
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  border: Border.all(
                    color: block.isComplete
                        ? Theme.of(
                            context,
                          ).colorScheme.primary.withValues(alpha: 0.55)
                        : context.semantics.warning,
                    width: 2,
                  ),
                  borderRadius: BorderRadius.circular(context.shapes.medium),
                ),
              ),
            ),
            PositionedDirectional(
              top: 6,
              start: 6,
              end: 6,
              child: _BlockChrome(
                controller: controller,
                block: block,
                index: index,
                span: span,
                breakpoint: breakpoint,
                onDragMove: onDragMove,
                repository: repository,
              ),
            ),
            // The grip is a pointer affordance and is offered only where a
            // pointer exists. On touch the same widths live as chips in the
            // sheet, which a thumb can actually hit.
            if (_hasPointer(context))
              PositionedDirectional(
                bottom: -6,
                end: -6,
                child: _ResizeGrip(
                  controller: controller,
                  block: block,
                  available: available,
                  breakpoint: breakpoint,
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// Renders the draft block through the shopper-facing widget.
  ///
  /// Products are not loaded in edit mode: a rail of live cards inside a
  /// canvas being dragged is a lot of work for a picture of a rail. The block
  /// still draws at its real size, with its real title, which is what a layout
  /// decision needs.
  DiscoverySection _preview(BuildContext context, HomepageDraftBlock block) {
    return DiscoverySection(
      id: block.id,
      title: block.title.trim().isEmpty
          ? _sourceLabel(context, block.source)
          : block.title,
      kind: block.source.name,
      products: const [],
      description: '',
      presentation: BlockPresentation.fromName(block.look.name),
      columnSpan: block.columnSpan,
      rowSpan: block.rowSpan,
    );
  }
}

/// The shape a block occupies, drawn before the block itself.
///
/// Names what the block is in words, because on this canvas that is often the
/// only thing distinguishing two empty rectangles from each other.
class _BlockPlaceholder extends StatelessWidget {
  const _BlockPlaceholder({required this.block});

  final HomepageDraftBlock block;

  @override
  Widget build(BuildContext context) {
    return Container(
      // Room for the chrome above whatever the block draws, plus the authored
      // height. One row is still tall enough to hold a 40-point control row.
      height: 52.0 + block.rowSpan * 72.0,
      width: double.infinity,
      alignment: AlignmentDirectional.bottomStart,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(context.shapes.medium),
      ),
      child: Text(
        block.title.trim().isEmpty
            ? _sourceLabel(context, block.source)
            : block.title,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

/// Whether this device has a pointer that can aim at a small grip.
///
/// The platform is the honest signal available: Flutter reports the *host*
/// platform on web, so a browser on a laptop gets the grip and a browser on a
/// phone does not. Nothing is lost where it is absent — every width the grip
/// reaches is a chip in the block sheet, which is the control a thumb can
/// actually hit. The grip is the shortcut, never the only way.
bool _hasPointer(BuildContext context) => switch (Theme.of(context).platform) {
  TargetPlatform.macOS ||
  TargetPlatform.linux ||
  TargetPlatform.windows => true,
  _ => false,
};

/// Handle, settings and delete, on one line above the block.
class _BlockChrome extends StatelessWidget {
  const _BlockChrome({
    required this.controller,
    required this.block,
    required this.index,
    required this.span,
    required this.breakpoint,
    required this.onDragMove,
    required this.repository,
  });

  final AdminRepository? repository;
  final HomepageEditorController controller;
  final HomepageDraftBlock block;
  final int index;
  final int span;
  final HomeGridBreakpoint breakpoint;
  final ValueChanged<Offset> onDragMove;

  Future<void> _delete(BuildContext context) async {
    final confirmed = await confirmAction(
      context,
      title: context.l10n.blockDelete,
      body: context.l10n.blockDeleteConfirm,
      confirmLabel: context.l10n.delete,
      isDestructive: true,
    );
    if (confirmed) controller.remove(block.id);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Material(
      color: Theme.of(
        context,
      ).colorScheme.surfaceContainerLow.withValues(alpha: 0.94),
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
        child: Row(
          children: [
            // A handle rather than a long press on the block. A long press
            // inside a scrolling page fights the scroll, and a handle is
            // discoverable, cannot be triggered by accident, and is one code
            // path for pointer and thumb alike — so it is 44 points wide.
            Draggable<int>(
              data: index,
              onDragUpdate: (details) => onDragMove(details.globalPosition),
              feedback: _DragFeedback(block: block),
              childWhenDragging: const SizedBox(width: 44, height: 40),
              child: Tooltip(
                message: l10n.blockDragHandle,
                child: SizedBox(
                  width: 44,
                  height: 40,
                  child: Icon(
                    Icons.drag_indicator,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
            Expanded(
              child: Text(
                '${_sourceLabel(context, block.source)} · '
                '${_lookLabel(context, block.look)} · '
                '$span/${breakpoint.columns}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            if (!block.isComplete)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Tooltip(
                  message: l10n.blockIncomplete,
                  child: Icon(
                    Icons.error_outline_rounded,
                    size: 18,
                    color: context.semantics.warning,
                  ),
                ),
              ),
            IconButton(
              tooltip: l10n.blockSettings,
              onPressed: () => showBlockSheet(
                context,
                controller,
                block.id,
                repository: repository,
              ),
              icon: const Icon(Icons.tune_rounded, size: 18),
              visualDensity: VisualDensity.compact,
              constraints: const BoxConstraints.tightFor(width: 40, height: 40),
            ),
            IconButton(
              tooltip: l10n.blockDelete,
              onPressed: () => _delete(context),
              icon: Icon(
                Icons.delete_outline,
                size: 18,
                color: Theme.of(context).colorScheme.error,
              ),
              visualDensity: VisualDensity.compact,
              constraints: const BoxConstraints.tightFor(width: 40, height: 40),
            ),
          ],
        ),
      ),
    );
  }
}

/// What follows the cursor while a block is being dragged.
class _DragFeedback extends StatelessWidget {
  const _DragFeedback({required this.block});

  final HomepageDraftBlock block;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.primary,
          borderRadius: BorderRadius.circular(10),
          boxShadow: context.elevation.level1,
        ),
        child: Text(
          block.title.trim().isEmpty
              ? _sourceLabel(context, block.source)
              : block.title,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
            color: Theme.of(context).colorScheme.surface,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}

/// The corner grip that widens a block by whole columns.
class _ResizeGrip extends StatefulWidget {
  const _ResizeGrip({
    required this.controller,
    required this.block,
    required this.available,
    required this.breakpoint,
  });

  final HomepageEditorController controller;
  final HomepageDraftBlock block;
  final double available;
  final HomeGridBreakpoint breakpoint;

  @override
  State<_ResizeGrip> createState() => _ResizeGripState();
}

class _ResizeGripState extends State<_ResizeGrip> {
  double _accumulated = 0;

  @override
  Widget build(BuildContext context) {
    // One column of the *authored* grid, so dragging changes the stored span
    // rather than the previewed one: the grip edits the layout, not the view.
    final columnWidth = widget.available / authoredColumns;
    return Semantics(
      label: context.l10n.blockResizeHandle,
      child: MouseRegion(
        cursor: SystemMouseCursors.resizeLeftRight,
        child: GestureDetector(
          onHorizontalDragStart: (_) => _accumulated = 0,
          onHorizontalDragUpdate: (details) {
            // Mirrored, because in Arabic a block grows towards the start.
            final direction = Directionality.of(context) == TextDirection.rtl
                ? -1
                : 1;
            _accumulated += details.delta.dx * direction;
            final columns = (_accumulated / columnWidth).round();
            if (columns == 0) return;
            _accumulated -= columns * columnWidth;
            widget.controller.resizeWidth(
              widget.block.id,
              widget.block.columnSpan + columns,
            );
          },
          child: Container(
            width: 26,
            height: 26,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary,
              borderRadius: BorderRadius.circular(7),
              boxShadow: context.elevation.level2,
            ),
            child: Icon(
              Icons.open_in_full_rounded,
              size: 14,
              color: Theme.of(context).colorScheme.surface,
            ),
          ),
        ),
      ),
    );
  }
}

/// Opens the palette and adds whatever was chosen at [index].
Future<void> _openPalette(
  BuildContext context,
  HomepageEditorController controller,
  int index,
) async {
  final choice = await showBlockPalette(context);
  if (choice == null) return;
  final block = controller.insert(
    source: choice.source,
    look: choice.look,
    index: index,
  );
  if (!context.mounted) return;
  // Straight into the sheet: a block that does not yet name what it points at
  // is the one thing standing between the canvas and publishing, so the editor
  // asks immediately rather than leaving a warning to be found later.
  await showBlockSheet(context, controller, block.id);
}

/// Localized name of a block source.
String sourceLabel(BuildContext context, BlockSource source) =>
    _sourceLabel(context, source);

String _sourceLabel(BuildContext context, BlockSource source) =>
    switch (source) {
      BlockSource.category => context.l10n.sourceCategory,
      BlockSource.collection => context.l10n.sourceCollection,
      BlockSource.campaign => context.l10n.sourceCampaign,
      BlockSource.product => context.l10n.sourceProduct,
      BlockSource.curator => context.l10n.sourceCurator,
      BlockSource.tag => context.l10n.sourceTag,
      BlockSource.query => context.l10n.sourceQuery,
      BlockSource.static => context.l10n.sourceStatic,
      BlockSource.unknown => context.l10n.sourceUnknown,
    };

/// Localized name of a block look.
String lookLabel(BuildContext context, BlockLook look) =>
    _lookLabel(context, look);

String _lookLabel(BuildContext context, BlockLook look) => switch (look) {
  BlockLook.tile => context.l10n.lookTile,
  BlockLook.rail => context.l10n.lookRail,
  BlockLook.grid => context.l10n.lookGrid,
  BlockLook.banner => context.l10n.lookBanner,
  BlockLook.spotlight => context.l10n.lookSpotlight,
  BlockLook.carousel => context.l10n.lookCarousel,
  BlockLook.list => context.l10n.lookList,
  BlockLook.marquee => context.l10n.lookMarquee,
};
