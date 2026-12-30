import 'dart:async';
import 'dart:math' as math;

import 'package:lookta_ui/lookta_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../content/finds.dart';
import '../discovery.dart';
import '../links.dart';
import '../model.dart';

/// Opens Surprise Me.
void openSurprise(BuildContext context) => Navigator.of(
  context,
).push(FindRoute<void>(builder: (context) => const SurpriseScreen()));

/// Five finds, one at a time, then a contact sheet of all five.
///
/// Drag towards a button to do what it says. The frame answers as you drag: it
/// closes when you are keeping and opens when you are passing.
class SurpriseScreen extends StatefulWidget {
  /// Creates the experience. [random] fixes the draw in tests.
  const SurpriseScreen({this.random, super.key});

  /// Source of chance.
  final math.Random? random;

  @override
  State<SurpriseScreen> createState() => _SurpriseScreenState();
}

class _SurpriseScreenState extends State<SurpriseScreen> {
  late final _random = widget.random ?? math.Random();
  final _shown = <String>{};
  late List<Find> _finds;
  final _kept = <bool>[];

  /// Finds this draw saved, so undo never lets go of an older save.
  final _added = <String>{};
  Timer? _shuffle;
  int _flicker = 0;

  bool get _done => _kept.length == _finds.length;

  @override
  void initState() {
    super.initState();
    _deal(shuffle: true);
  }

  @override
  void dispose() {
    _shuffle?.cancel();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _ready();
  }

  /// Decodes the drawn photographs while the colours are still turning.
  void _ready() {
    for (final find in _finds) {
      precacheImage(find.photo.image, context);
    }
  }

  void _deal({required bool shuffle}) {
    _finds = drawFive(
      interests: context.appOnce.interests,
      random: _random,
      avoid: _shown,
    );
    _shown.addAll([for (final find in _finds) find.id]);
    if (_shown.length > sampleFinds.length - 5) _shown.clear();
    _kept.clear();
    _added.clear();
    _flicker = shuffle ? 6 : 0;
    _shuffle?.cancel();
    if (_flicker == 0) return;
    _shuffle = Timer.periodic(const Duration(milliseconds: 85), (timer) {
      setState(() => _flicker = context.reduceMotion ? 0 : _flicker - 1);
      if (_flicker == 0) timer.cancel();
    });
  }

  void _decide(bool keep) {
    final find = _finds[_kept.length];
    final app = context.appOnce;
    if (keep) {
      LooktaHaptics.caught();
      if (!app.isSaved(find.id)) {
        app.setSaved(find.id, value: true);
        _added.add(find.id);
      }
    } else {
      LooktaHaptics.chosen();
      app.skipped.add(find.id);
    }
    setState(() => _kept.add(keep));
  }

  void _undo() {
    LooktaHaptics.caught();
    final kept = _kept.last;
    final find = _finds[_kept.length - 1];
    final app = context.appOnce;
    if (kept) {
      if (_added.remove(find.id)) app.letGo(find.id);
    } else {
      app.skipped.remove(find.id);
    }
    setState(_kept.removeLast);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Gap.xs),
            child: Row(
              children: [
                IconAction(
                  glyph: LooktaGlyph.close,
                  label: context.say('إغلاق', 'Close'),
                  onTap: () => Navigator.of(context).maybePop(),
                ),
                Expanded(
                  child: _FilmStrip(finds: _finds, kept: _kept),
                ),
                IconAction(
                  glyph: LooktaGlyph.undo,
                  label: context.say('رجّع آخر وحدة', 'Undo the last one'),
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
              child: _done
                  ? _ContactSheet(
                      key: const ValueKey('sheet'),
                      finds: _finds,
                      kept: _kept,
                      onAgain: () => setState(() {
                        _deal(shuffle: true);
                        _ready();
                      }),
                    )
                  : _flicker > 0
                  ? _Shuffling(step: _flicker)
                  : _Draw(
                      key: const ValueKey('draw'),
                      find: _finds[_kept.length],
                      next: _kept.length + 1 < _finds.length
                          ? _finds[_kept.length + 1]
                          : null,
                      onDecide: _decide,
                    ),
            ),
          ),
        ],
      ),
    ),
  );
}

/// The five shots along the top, filling in as they are taken.
class _FilmStrip extends StatelessWidget {
  const _FilmStrip({required this.finds, required this.kept});

  final List<Find> finds;
  final List<bool> kept;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final at = math.min(kept.length + 1, finds.length);
    return Semantics(
      label: context.say(
        'اللقطة $at من ${finds.length}',
        'Find $at of ${finds.length}',
      ),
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
                              child: FindImage(find.photo),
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
    label: context.say('نختار لك خمس', 'Choosing five for you'),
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
            child: ColoredBox(
              color:
                  sampleFinds[(step * 5 + 2) % sampleFinds.length].photo.plate,
            ),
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

  final Find find;
  final Find? next;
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

  String get _tag => findTag('surprise', 'draw', widget.find.id);

  void _look() => openFind(context, widget.find, tag: _tag);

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
                          tag: _tag,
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
            child: Row(
              children: [
                Expanded(
                  child: QuietButton(
                    label: context.say('عدّيها', 'Pass'),
                    onTap: () => _leave(keep: false),
                  ),
                ),
                const SizedBox(width: Gap.xs),
                Expanded(
                  child: QuietButton(
                    label: context.say('شوفها', 'Look'),
                    onTap: _look,
                  ),
                ),
                const SizedBox(width: Gap.xs),
                Expanded(
                  child: InkButton(
                    label: context.say('احفظها', 'Keep'),
                    onTap: () => _leave(keep: true),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A photograph with its name beneath, on one sheet of paper.
class _Shot extends StatelessWidget {
  const _Shot({
    required this.find,
    this.tag,
    this.inset,
    this.fade = 1,
    this.words = true,
  });

  final Find find;
  final String? tag;
  final double? inset;
  final double fade;
  final bool words;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final palette = context.palette;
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
                child: FindFlight(tag: tag, child: FindImage(find.photo)),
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
                            context.tr(find.title),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: type.title,
                          ),
                          Text(
                            context.tr(find.line),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: type.label.tint(palette.quiet),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: Gap.md),
                    FindPrice(
                      context.app.price(find.price),
                      style: type.title.tint(palette.spot(find.spot)),
                    ),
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
    super.key,
  });

  final List<Find> finds;
  final List<bool> kept;
  final VoidCallback onAgain;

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
              context.say('هذي الخمس', 'Those were your five'),
              style: type.headline,
            ),
          ),
          Text(switch (count) {
            0 => context.say(
              'ما حفظت شيء. عادي، ذوقك صعب.',
              'You kept none. Fair enough, you’re hard to please.',
            ),
            5 => context.say('حفظتها كلها!', 'You kept them all!'),
            _ => context.say(
              'حفظت $count، وموجودة في لقطاتي.',
              'You kept $count. ${count == 1 ? 'It’s' : 'They’re'} in Saved.',
            ),
          }, style: type.body.tint(context.palette.quiet)),
          const SizedBox(height: Gap.lg),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: shot(0, 1)),
              const SizedBox(width: Gap.xs),
              Expanded(child: shot(1, 1)),
            ],
          ),
          const SizedBox(height: Gap.xs),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final index in [2, 3, 4]) ...[
                if (index > 2) const SizedBox(width: Gap.xs),
                Expanded(child: shot(index, 4 / 5)),
              ],
            ],
          ),
          const SizedBox(height: Gap.xl),
          InkButton(
            label: context.say('خمس ثانية', 'Five more'),
            glyph: LooktaGlyph.draw,
            onTap: onAgain,
          ),
          const SizedBox(height: Gap.sm),
          QuietButton(
            label: context.say('يكفي اليوم', 'That’s enough for today'),
            onTap: () => Navigator.of(context).maybePop(),
          ),
        ],
      ),
    );
  }
}

class _Print extends StatelessWidget {
  const _Print({required this.find, required this.kept, required this.ratio});

  final Find find;
  final bool kept;
  final double ratio;

  @override
  Widget build(BuildContext context) {
    final tag = findTag('surprise', 'sheet', find.id);
    final title = context.tr(find.title);
    return Pressable(
      label: kept ? context.say('$title، محفوظة', '$title, kept') : title,
      onTap: () => openFind(context, find, tag: tag),
      child: Frame(
        inset: 8,
        stroke: 3,
        color: context.palette.mark.withValues(alpha: kept ? 1 : 0),
        child: AspectRatio(
          aspectRatio: ratio,
          child: ClipRRect(
            borderRadius: const BorderRadius.all(Corner.photo),
            child: FindFlight(tag: tag, child: FindImage(find.photo)),
          ),
        ),
      ),
    );
  }
}
