import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lookta_ui/lookta_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../../../shared/widgets/lookta_content_widgets.dart';
import '../../catalog/application/catalog_providers.dart';
import '../../catalog/domain/catalog_item.dart';
import '../../catalog/presentation/widgets/product_card.dart';
import '../application/taste_provider.dart';
import '../domain/find_ranking.dart';
import '../domain/taste.dart';

/// Five finds, one at a time, then a contact sheet of all five.
///
/// Drag towards a button to do what it says. The frame answers as you drag: it
/// closes when you are keeping and opens when you are passing.
class SurprisePage extends ConsumerStatefulWidget {
  /// Creates the experience. [random] fixes the draw in tests.
  const SurprisePage({this.random, super.key});

  /// Source of chance.
  final math.Random? random;

  @override
  ConsumerState<SurprisePage> createState() => _SurprisePageState();
}

class _SurprisePageState extends ConsumerState<SurprisePage> {
  late final _random = widget.random ?? math.Random();
  final _shown = <String>{};
  final _kept = <bool>[];

  /// Finds this draw saved, so undo never lets go of an older save.
  final _added = <String>{};

  /// Nothing until the catalogue has answered.
  List<CatalogItem>? _finds;
  Timer? _shuffle;
  int _flicker = 0;

  @override
  void initState() {
    super.initState();
    unawaited(_deal());
  }

  @override
  void dispose() {
    _shuffle?.cancel();
    super.dispose();
  }

  Future<void> _deal() async {
    var catalog = const <CatalogItem>[];
    var taste = const Taste();
    try {
      catalog = await ref.read(approvedCatalogProvider.future);
      taste = await ref.read(tasteProvider.future);
    } on Object {
      // An empty draw says there is nothing to draw from.
    }
    if (!mounted) return;
    final finds = drawFive(
      catalog,
      interests: taste.interests,
      random: _random,
      avoid: _shown,
    );
    _shown.addAll([for (final find in finds) find.id]);
    if (_shown.length > catalog.length - 5) _shown.clear();
    // Decoded while the colours are still turning.
    for (final find in finds) {
      if (find.imageUrl != null) {
        unawaited(
          precacheImage(
            find.photo(context.palette.band).image,
            context,
            onError: (_, _) {},
          ),
        );
      }
    }
    setState(() {
      _finds = finds;
      _kept.clear();
      _added.clear();
      _flicker = finds.isEmpty || context.reduceMotion ? 0 : 6;
    });
    _shuffle?.cancel();
    if (_flicker == 0) return;
    _shuffle = Timer.periodic(const Duration(milliseconds: 85), (timer) {
      setState(() => _flicker--);
      if (_flicker == 0) timer.cancel();
    });
  }

  Future<void> _setSaved(CatalogItem find, {required bool saved}) async {
    final messenger = ScaffoldMessenger.of(context);
    final failed = context.l10n.likesSyncFailed;
    final likes = ref.read(guestLikesProvider.notifier);
    try {
      final now = await ref.read(guestLikesProvider.future);
      if (now.contains(find.id) == saved) return;
      if (saved) _added.add(find.id);
      await likes.toggle(find.id);
    } on Object {
      messenger.showSnackBar(SnackBar(content: Text(failed)));
    }
  }

  void _setPassed(CatalogItem find, {required bool passed}) => ref
      .read(tasteProvider.notifier)
      .setPassed(find.id, passed: passed)
      .ignore();

  void _decide(bool keep) {
    final find = _finds![_kept.length];
    if (keep) {
      LooktaHaptics.caught();
      unawaited(_setSaved(find, saved: true));
    } else {
      LooktaHaptics.chosen();
      _setPassed(find, passed: true);
    }
    setState(() => _kept.add(keep));
  }

  void _undo() {
    LooktaHaptics.caught();
    final find = _finds![_kept.length - 1];
    if (!_kept.last) {
      _setPassed(find, passed: false);
    } else if (_added.remove(find.id)) {
      unawaited(_setSaved(find, saved: false));
    }
    setState(_kept.removeLast);
  }

  void _leave() => context.canPop() ? context.pop() : context.go('/browse');

  @override
  Widget build(BuildContext context) {
    final finds = _finds ?? const <CatalogItem>[];
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: Gap.xs),
                  child: Row(
                    children: [
                      IconAction(
                        glyph: LooktaGlyph.close,
                        label: context.l10n.close,
                        onTap: _leave,
                      ),
                      Expanded(
                        child: finds.isEmpty
                            ? const SizedBox.shrink()
                            : _FilmStrip(finds: finds, kept: _kept),
                      ),
                      IconAction(
                        glyph: LooktaGlyph.undo,
                        label: context.l10n.surpriseUndo,
                        onTap: _kept.isEmpty ? null : _undo,
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: LooktaFades.reveal,
                    layoutBuilder: (current, previous) => Stack(
                      alignment: Alignment.topCenter,
                      children: [...previous, ?current],
                    ),
                    child: _stage(context, finds),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _stage(BuildContext context, List<CatalogItem> finds) {
    if (_finds != null && finds.isEmpty) {
      return SingleChildScrollView(
        child: EmptyPage(
          title: context.l10n.surpriseEmptyTitle,
          message: context.l10n.surpriseEmptyBody,
          action: InkButton(
            label: context.l10n.retry,
            onTap: () {
              ref.invalidate(approvedCatalogProvider);
              unawaited(_deal());
            },
          ),
        ),
      );
    }
    if (finds.isEmpty || _flicker > 0) return _Shuffling(step: _flicker);
    if (_kept.length == finds.length) {
      return _ContactSheet(
        key: const ValueKey('sheet'),
        finds: finds,
        kept: _kept,
        onAgain: () => unawaited(_deal()),
        onLeave: _leave,
      );
    }
    return _Draw(
      key: const ValueKey('draw'),
      find: finds[_kept.length],
      next: finds.elementAtOrNull(_kept.length + 1),
      onDecide: _decide,
    );
  }
}

/// Opens a find's own page.
void _open(BuildContext context, CatalogItem find) =>
    unawaited(context.push('/product/${find.slug}?placement=surprise'));

String _titleOf(BuildContext context, CatalogItem find) =>
    find.title(Localizations.localeOf(context).languageCode);

/// The five shots along the top, filling in as they are taken.
class _FilmStrip extends StatelessWidget {
  const _FilmStrip({required this.finds, required this.kept});

  final List<CatalogItem> finds;
  final List<bool> kept;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final at = math.min(kept.length + 1, finds.length);
    return Semantics(
      label: context.l10n.surpriseProgress(at, finds.length),
      child: ExcludeSemantics(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (final (index, find) in finds.indexed)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: Gap.xxs),
                child: SizedBox(
                  width: 30,
                  height: 38,
                  child: index < kept.length
                      ? Opacity(
                          opacity: kept[index] ? 1 : 0.35,
                          child: Frame(
                            arm: 6,
                            color: kept[index]
                                ? palette.mark
                                : palette.mark.withValues(alpha: 0),
                            child: Padding(
                              padding: const EdgeInsets.all(4),
                              child: CatalogItemPhoto(find),
                            ),
                          ),
                        )
                      : Padding(
                          padding: const EdgeInsets.all(4),
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: index == kept.length
                                  ? palette.ink
                                  : palette.hairline,
                            ),
                          ),
                        ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Shuffling extends StatelessWidget {
  const _Shuffling({required this.step});

  final int step;

  @override
  Widget build(BuildContext context) => Semantics(
    label: context.l10n.surpriseChoosing,
    child: Padding(
      padding: EdgeInsets.fromLTRB(
        Gap.margin(context),
        Gap.sm,
        Gap.margin(context),
        Gap.lg,
      ),
      child: Frame(
        stroke: 3,
        inset: -4.0 * step + 14,
        child: SizedBox.expand(
          child: ClipRRect(
            borderRadius: const BorderRadius.all(Corner.photo),
            // Colour only: the photographs stay a surprise, and nothing has to
            // be decoded to keep up.
            child: ColoredBox(color: context.palette.spots[(step * 5 + 2) % 8]),
          ),
        ),
      ),
    ),
  );
}

class _Draw extends StatefulWidget {
  const _Draw({
    required this.find,
    required this.next,
    required this.onDecide,
    super.key,
  });

  final CatalogItem find;
  final CatalogItem? next;
  final ValueChanged<bool> onDecide;

  @override
  State<_Draw> createState() => _DrawState();
}

class _DrawState extends State<_Draw> with TickerProviderStateMixin {
  late final AnimationController _travel = AnimationController.unbounded(
    vsync: this,
  )..addListener(_follow);
  late final AnimationController _focus = AnimationController.unbounded(
    vsync: this,
    value: 1,
  );

  Offset _offset = Offset.zero;
  Offset _from = Offset.zero;
  Offset _to = Offset.zero;
  bool _leaving = false;

  void _follow() =>
      setState(() => _offset = Offset.lerp(_from, _to, _travel.value)!);

  /// Keeping is towards the end of the line, where the save button is.
  double get _keepSign =>
      Directionality.of(context) == TextDirection.rtl ? -1 : 1;

  double get _width => MediaQuery.widthOf(context);

  /// -1 for a full pass, 1 for a full keep.
  double get _lean =>
      (_offset.dx * _keepSign / (_width * 0.32)).clamp(-1.0, 1.0);

  @override
  void didUpdateWidget(_Draw oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.find.id == widget.find.id) return;
    _travel.stop();
    _offset = Offset.zero;
    _leaving = false;
    if (context.reduceMotion) return;
    _focus.value = 0;
    springTo(_focus, 1, LooktaSprings.catching, velocity: 0);
  }

  @override
  void dispose() {
    _travel.dispose();
    _focus.dispose();
    super.dispose();
  }

  TickerFuture _moveTo(Offset target, Offset velocity) {
    _from = _offset;
    _to = target;
    final way = target - _from;
    final along = way.distanceSquared == 0
        ? 0.0
        : (velocity.dx * way.dx + velocity.dy * way.dy) / way.distanceSquared;
    _travel.value = 0;
    return springTo(_travel, 1, LooktaSprings.travel, velocity: along);
  }

  Future<void> _leave({
    required bool keep,
    Offset velocity = Offset.zero,
  }) async {
    if (_leaving) return;
    _leaving = true;
    if (!context.reduceMotion) {
      final side = _width * 1.35 * _keepSign * (keep ? 1 : -1);
      final find = widget.find.id;
      _moveTo(Offset(side, _offset.dy + velocity.dy * 0.12), velocity);
      // The next find is ready as soon as this one is out of sight. Waiting
      // for the spring to rest would make quick hands wait.
      while (mounted && _offset.dx.abs() < _width * 1.05) {
        await WidgetsBinding.instance.endOfFrame;
      }
      if (!mounted || widget.find.id != find) return;
    }
    widget.onDecide(keep);
  }

  void _end(DragEndDetails details) {
    if (_leaving) return;
    final velocity = details.velocity.pixelsPerSecond;
    final flung =
        velocity.dx.abs() > 750 &&
        velocity.dx.sign == _offset.dx.sign &&
        velocity.dx.abs() > velocity.dy.abs();
    if (flung || _lean.abs() >= 0.9) {
      _leave(keep: _offset.dx * _keepSign > 0, velocity: velocity);
    } else {
      final lookCloser = _offset.dy < -110 || velocity.dy < -900;
      _moveTo(Offset.zero, velocity);
      if (lookCloser) _look();
    }
  }

  void _look() => _open(context, widget.find);

  @override
  Widget build(BuildContext context) {
    final margin = Gap.margin(context);
    final lean = _lean;
    final next = widget.next;
    return Padding(
      padding: EdgeInsets.fromLTRB(margin, Gap.sm, margin, Gap.md),
      child: Column(
        children: [
          Expanded(
            child: GestureDetector(
              onPanStart: (_) => _travel.stop(),
              onPanUpdate: (details) {
                if (!_leaving) setState(() => _offset += details.delta);
              },
              onPanEnd: _end,
              onTap: _look,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (next != null)
                    Transform.scale(
                      scale: 0.94 + 0.06 * lean.abs(),
                      child: _Shot(find: next, words: false),
                    ),
                  Transform.translate(
                    offset: _offset,
                    child: Transform.rotate(
                      angle: _offset.dx / _width * 0.16,
                      child: AnimatedBuilder(
                        animation: _focus,
                        builder: (context, _) => _Shot(
                          find: widget.find,
                          inset:
                              14 * _focus.value +
                              (lean > 0 ? 34 * lean : 14 * lean),
                          fade: lean < 0 ? 1 + lean : 1,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: Gap.md),
          // On its own paper, so a card dragged low passes behind the buttons.
          ColoredBox(
            color: context.palette.paper,
            child: _Decisions(
              onPass: () => _leave(keep: false),
              onLook: _look,
              onKeep: () => _leave(keep: true),
            ),
          ),
        ],
      ),
    );
  }
}

/// Pass, look or keep: a row, or a stack when enlarged words need the width.
class _Decisions extends StatelessWidget {
  const _Decisions({
    required this.onPass,
    required this.onLook,
    required this.onKeep,
  });

  final VoidCallback onPass;
  final VoidCallback onLook;
  final VoidCallback onKeep;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final buttons = [
      QuietButton(label: l10n.surprisePass, onTap: onPass),
      QuietButton(label: l10n.surpriseLook, onTap: onLook),
      InkButton(label: l10n.surpriseKeep, onTap: onKeep),
    ];
    if (context.largeText) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Gap.xs,
        children: buttons,
      );
    }
    return Row(
      spacing: Gap.xs,
      children: [for (final button in buttons) Expanded(child: button)],
    );
  }
}

/// A photograph with its name beneath, on one sheet of paper.
class _Shot extends StatelessWidget {
  const _Shot({
    required this.find,
    this.inset,
    this.fade = 1,
    this.words = true,
  });

  final CatalogItem find;
  final double? inset;
  final double fade;
  final bool words;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final palette = context.palette;
    final price = LooktaCurrencyText(
      money: find.price,
      style: type.title.tint(palette.spot(find.spot)),
    );
    return ColoredBox(
      color: palette.paper,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: CustomPaint(
              foregroundPainter: FramePainter(
                color: palette.mark.withValues(
                  alpha: inset == null ? 0 : fade.clamp(0, 1),
                ),
                inset: inset ?? 0,
                stroke: 3,
              ),
              child: ClipRRect(
                borderRadius: const BorderRadius.all(Corner.photo),
                child: CatalogItemPhoto(find),
              ),
            ),
          ),
          Opacity(
            opacity: words ? 1 : 0,
            child: Semantics(
              liveRegion: words,
              child: Padding(
                padding: const EdgeInsets.only(top: Gap.md),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _titleOf(context, find),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: type.title,
                          ),
                          if (context.largeText) price,
                          Text(
                            find.note(
                              Localizations.localeOf(context).languageCode,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: type.label.tint(palette.quiet),
                          ),
                        ],
                      ),
                    ),
                    if (!context.largeText) ...[
                      const SizedBox(width: Gap.md),
                      price,
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ContactSheet extends StatelessWidget {
  const _ContactSheet({
    required this.finds,
    required this.kept,
    required this.onAgain,
    required this.onLeave,
    super.key,
  });

  final List<CatalogItem> finds;
  final List<bool> kept;
  final VoidCallback onAgain;
  final VoidCallback onLeave;

  @override
  Widget build(BuildContext context) {
    final count = kept.where((keep) => keep).length;
    final type = context.type;
    Widget shot(int index, double ratio) =>
        _Print(find: finds[index], kept: kept[index], ratio: ratio);
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        Gap.margin(context),
        Gap.lg,
        Gap.margin(context),
        Gap.lg,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            liveRegion: true,
            child: Text(
              finds.length == 5
                  ? context.l10n.surpriseDoneFive
                  : context.l10n.surpriseDoneFew,
              style: type.headline,
            ),
          ),
          Text(
            count == 0
                ? context.l10n.surpriseKeptNone
                : count == finds.length
                ? context.l10n.surpriseKeptAll
                : context.l10n.surpriseKeptSome(count),
            style: type.body.tint(context.palette.quiet),
          ),
          const SizedBox(height: Gap.lg),
          // Two across, then three. A short draw fills what it can.
          for (final (row, ratio) in [
            ([0, 1], 1.0),
            ([2, 3, 4], 4 / 5),
          ])
            if (row.first < finds.length)
              Padding(
                padding: const EdgeInsets.only(bottom: Gap.xs),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: Gap.xs,
                  children: [
                    for (final index in row)
                      if (index < finds.length)
                        Expanded(child: shot(index, ratio)),
                  ],
                ),
              ),
          const SizedBox(height: Gap.xl),
          InkButton(
            label: finds.length == 5
                ? context.l10n.surpriseMoreFive
                : context.l10n.surpriseMoreFew,
            glyph: LooktaGlyph.draw,
            onTap: onAgain,
          ),
          const SizedBox(height: Gap.sm),
          QuietButton(label: context.l10n.surpriseEnough, onTap: onLeave),
        ],
      ),
    );
  }
}

class _Print extends StatelessWidget {
  const _Print({required this.find, required this.kept, required this.ratio});

  final CatalogItem find;
  final bool kept;
  final double ratio;

  @override
  Widget build(BuildContext context) {
    final title = _titleOf(context, find);
    return Pressable(
      label: kept ? context.l10n.surpriseKeptLabel(title) : title,
      onTap: () => _open(context, find),
      child: Frame(
        inset: 8,
        stroke: 3,
        color: context.palette.mark.withValues(alpha: kept ? 1 : 0),
        child: AspectRatio(
          aspectRatio: ratio,
          child: ClipRRect(
            borderRadius: const BorderRadius.all(Corner.photo),
            child: CatalogItemPhoto(find),
          ),
        ),
      ),
    );
  }
}
