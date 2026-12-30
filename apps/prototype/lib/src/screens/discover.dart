import 'dart:async';
import 'dart:math' as math;

import 'package:lookta_ui/lookta_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../content/finds.dart';
import '../content/issue.dart';
import '../discovery.dart';
import '../links.dart';
import '../model.dart';
import '../widgets/filter_sheet.dart';
import '../widgets/find_layouts.dart';
import 'surprise.dart';

const _surface = 'discover';

/// The issue: a cover, three stories, a few shelves and a last page.
class DiscoverScreen extends StatelessWidget {
  /// Creates the screen.
  const DiscoverScreen({required this.scroll, required this.onGo, super.key});

  /// Shared with the shell, which can return it to the top.
  final ScrollController scroll;

  /// Moves to another place in the shell.
  final ValueChanged<int> onGo;

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    if (app.edition == EditionAge.missing) {
      return SafeArea(
        child: SingleChildScrollView(
          controller: scroll,
          child: TroublePage(
            title: context.say('العدد ما وصل', 'The issue didn’t arrive'),
            message: context.say(
              'ما قدرنا نحمّله. لقطاتك المحفوظة وملاحظاتك موجودة وتفتح عادي.',
              'We couldn’t load it. Your saves and notes are still here and '
                  'open as usual.',
            ),
            action: InkButton(
              label: context.say('حاول مرة ثانية', 'Try again'),
              onTap: () => app.update(() => app.edition = EditionAge.fresh),
            ),
          ),
        ),
      );
    }
    final trending = [...sampleFinds]
      ..sort((a, b) => b.orders.compareTo(a.orders));
    final [entry, desk, kitchen] = SampleIssue.stories;
    return CustomScrollView(
      controller: scroll,
      slivers: [
        const _CoverHeader(),
        if (app.edition == EditionAge.old)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(bottom: Gap.md),
              child: StaleNote(
                context.say(
                  'هذي نسخة 18 ديسمبر. خبّينا الأسعار لأنها ممكن تغيّرت.',
                  'This copy is from 18 December. Prices are hidden because '
                      'they may have changed.',
                ),
              ),
            ),
          ),
        SliverToBoxAdapter(child: _Standfirst(stories: SampleIssue.stories)),
        _StorySection(
          entry,
          name: context.say('القصة الأولى', 'First story'),
          toned: false,
        ),
        SliverSection(
          toned: true,
          head: SectionHead(
            context.say('الناس تطلبها', 'What people are ordering'),
            note: context.say(
              'حسب طلبات AliExpress في آخر 30 يوم',
              'By AliExpress orders over the last 30 days',
            ),
            spot: SpotInk.sun,
          ),
          slivers: [
            SliverPadding(
              padding: EdgeInsets.symmetric(horizontal: Gap.margin(context)),
              sliver: SliverList.separated(
                itemCount: 4,
                separatorBuilder: (_, _) => const Hairline(),
                itemBuilder: (context, index) {
                  final find = trending[index];
                  return FindRow(
                    summarize(
                      context,
                      find,
                      surface: _surface,
                      block: 'trending',
                    ),
                    fact: _Orders(find.orders),
                  );
                },
              ),
            ),
          ],
        ),
        _StorySection(
          desk,
          name: context.say('القصة الثانية', 'Second story'),
          toned: false,
        ),
        const _ForYou(),
        SliverSection(
          head: SectionHead(
            context.say('مجموعات', 'Collections'),
            note: context.say('كل وحدة لها سبب', 'Each one for a reason'),
            spot: SpotInk.rose,
          ),
          slivers: const [SliverToBoxAdapter(child: CollectionRail())],
        ),
        _StorySection(
          kitchen,
          name: context.say('القصة الثالثة', 'Third story'),
          toned: true,
        ),
        SliverToBoxAdapter(
          child: LastPage(
            title: context.say('خلص العدد', 'That’s the issue'),
            next: context.tr(SampleIssue.next),
            actions: [
              InkButton(
                label: context.say(
                  'فاجئني بخمس لقطات',
                  'Surprise me with five',
                ),
                glyph: LooktaGlyph.draw,
                onTap: () => openSurprise(context),
              ),
              QuietButton(
                label: context.say('الأعداد السابقة', 'Past issues'),
                onTap: () => onGo(1),
              ),
            ],
          ),
        ),
        const SliverGap(Gap.section),
        const SliverBarGap(),
      ],
    );
  }
}

class _StorySection extends StatelessWidget {
  const _StorySection(this.story, {required this.name, required this.toned});

  final Story story;
  final String name;
  final bool toned;

  @override
  Widget build(BuildContext context) {
    final tag = findTag(_surface, 'story', story.id);
    return SliverSection(
      toned: toned,
      head: SectionHead(name, spot: story.interest.spot),
      slivers: [
        SliverToBoxAdapter(
          child: StoryOpener(
            photo: story.photo,
            title: context.tr(story.title),
            standfirst: context.tr(story.standfirst),
            meta: storyMeta(context, story),
            aspectRatio: story.openerRatio,
            tag: tag,
            spot: story.interest.spot,
            onTap: () => openStory(context, story, tag: tag),
          ),
        ),
        const SliverGap(Gap.xl),
        SliverToBoxAdapter(
          child: FindPair(
            surface: _surface,
            block: 'story-${story.id}',
            finds: [for (final id in story.finds.take(2)) findsById[id]!],
          ),
        ),
      ],
    );
  }
}

/// How long a story is and what is in it.
String storyMeta(BuildContext context, Story story) => context.say(
  'قراءة ${story.minutes == 2 ? 'دقيقتين' : '${story.minutes} دقايق'}، '
      '${findCount(context, story.finds.length)}',
  '${story.minutes} minute read, ${story.finds.length} finds',
);

/// Collections, sideways.
class CollectionRail extends StatelessWidget {
  /// Creates the rail.
  const CollectionRail({super.key});

  @override
  Widget build(BuildContext context) => Rail(
    itemWidth: 264,
    itemCount: SampleIssue.collections.length,
    itemBuilder: (context, index) {
      final collection = SampleIssue.collections[index];
      return CollectionTile(
        title: context.tr(collection.title),
        count: findCount(context, collection.finds.length),
        photos: [
          for (final id in collection.finds.take(3)) findsById[id]!.photo,
        ],
        spot: collection.spot,
        onTap: () => openCollection(context, collection),
      );
    },
  );
}

class _Orders extends StatelessWidget {
  const _Orders(this.count);

  final int count;

  @override
  Widget build(BuildContext context) => Text(
    context.say('${groupDigits(count)} طلب', '${groupDigits(count)} orders'),
    style: context.type.label.tabular.tint(context.palette.orders),
  );
}

/// Latin digits with thousands separators, in both languages.
String groupDigits(int value) => LooktaPrice(value.toDouble(), '').digits;

class _Standfirst extends StatelessWidget {
  const _Standfirst({required this.stories});

  final List<Story> stories;

  @override
  Widget build(BuildContext context) {
    final count = stories.expand((story) => story.finds).toSet().length;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        Gap.margin(context),
        0,
        Gap.margin(context),
        Gap.xxl,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(context.tr(SampleIssue.standfirst), style: context.type.body),
          const SizedBox(height: Gap.xs),
          Text(
            context.say(
              '3 قصص، ${findCount(context, count)}، وصفحة أخيرة',
              '3 stories, $count finds and a last page',
            ),
            style: context.type.caption.tint(context.palette.quiet),
          ),
        ],
      ),
    );
  }
}

class _ForYou extends StatelessWidget {
  const _ForYou();

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final finds =
        app.personal
              ? rankForYou(
                  interests: app.interests,
                  saved: app.saved,
                  recent: app.recent,
                  skipped: app.skipped,
                )
              : [...sampleFinds]
          ..sort((a, b) => app.personal ? 0 : b.curator.compareTo(a.curator));
    // Nothing the issue has already shown on this page.
    final shown = {
      SampleIssue.coverFind,
      for (final story in SampleIssue.stories) ...story.finds.take(2),
    };
    return SliverSection(
      toned: true,
      head: SectionHead(
        app.personal
            ? context.say('على ذوقك', 'For you')
            : context.say('اختيار المحررين', 'Editors’ picks'),
        note: app.personal
            ? context.say(
                'الجزء الوحيد اللي يتغيّر من شخص لشخص',
                'The only part that differs from reader to reader',
              )
            : null,
        actionLabel: context.say('ليش هذي؟', 'Why these?'),
        onAction: () => _explain(context),
        spot: SpotInk.violet,
      ),
      slivers: [
        FindMasonry(
          finds: finds
              .where((find) => !shown.contains(find.id))
              .take(4)
              .toList(),
          surface: _surface,
          block: 'for-you',
        ),
      ],
    );
  }

  void _explain(BuildContext context) => showPaperSheet<void>(
    context,
    title: context.say('ليش هذي؟', 'Why these?'),
    builder: (context) {
      final app = context.app;
      final names = [
        for (final interest in app.interests) context.tr(interest.words),
      ].join(context.say('، ', ', '));
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            names.isEmpty
                ? context.say(
                    'ما اخترت اهتمامات، فرتّبناها حسب تقييم المحررين والجديد.',
                    'You haven’t chosen interests, so these are ordered by our '
                        'editors’ rating and how new they are.',
                  )
                : context.say(
                    'لأنك اخترت: $names. وبعدها تقييم المحررين، والجديد، '
                        'واللي يشبه لقطاتك.',
                    'Because you chose $names. After that: our editors’ '
                        'rating, what’s new, and what resembles your saves.',
                  ),
            style: context.type.body,
          ),
          const SizedBox(height: Gap.sm),
          Text(
            context.say(
              'الترتيب يصير على جوالك، وما يطلع منه.',
              'The ordering happens on your phone and never leaves it.',
            ),
            style: context.type.label.tint(context.palette.quiet),
          ),
          const SizedBox(height: Gap.md),
          ToggleRow(
            label: context.say('رتّبها على ذوقي', 'Order these for me'),
            value: app.personal,
            onChanged: (on) => app.update(() => app.personal = on),
          ),
        ],
      );
    },
  );
}

/// The cover, whose headline shrinks into the masthead as the page turns.
class _CoverHeader extends StatefulWidget {
  const _CoverHeader();

  @override
  State<_CoverHeader> createState() => _CoverHeaderState();
}

class _CoverHeaderState extends State<_CoverHeader> {
  Timer? _focus;
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _focus = Timer(
      const Duration(milliseconds: 650),
      () => setState(() => _focused = true),
    );
  }

  @override
  void dispose() {
    _focus?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final type = context.type;
    final headline = context.tr(SampleIssue.title);
    final painter = TextPainter(
      text: TextSpan(text: headline, style: type.cover),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      locale: Localizations.localeOf(context),
    )..layout(maxWidth: size.width - Gap.margin(context) * 2);
    final headlineHeight = painter.height;
    painter.dispose();
    return SliverPersistentHeader(
      pinned: true,
      delegate: _CoverDelegate(
        top: MediaQuery.paddingOf(context).top,
        photoHeight: math.min(
          size.width * 1.25,
          math.max(280, size.height * 0.5),
        ),
        headline: headline,
        headlineHeight: headlineHeight,
        focused: _focused,
        largeText: context.largeText,
        saved: context.app.isSaved(SampleIssue.coverFind),
        language: Localizations.localeOf(context).languageCode,
        brightness: Theme.of(context).brightness,
      ),
    );
  }
}

class _CoverDelegate extends SliverPersistentHeaderDelegate {
  _CoverDelegate({
    required this.top,
    required this.photoHeight,
    required this.headline,
    required this.headlineHeight,
    required this.focused,
    required this.largeText,
    required this.saved,
    required this.language,
    required this.brightness,
  });

  final double top;
  final double photoHeight;
  final String headline;
  final double headlineHeight;
  final bool focused;
  final bool largeText;
  final bool saved;
  final String language;
  final Brightness brightness;

  static const _bar = 60.0;

  double get _head => top + _bar;

  @override
  double get minExtent => _head;

  @override
  double get maxExtent =>
      _head + photoHeight + Gap.lg + headlineHeight + Gap.xs;

  @override
  Widget build(BuildContext context, double shrink, bool overlaps) {
    final palette = context.palette;
    final type = context.type;
    final margin = Gap.margin(context);
    final find = findsById[SampleIssue.coverFind]!;
    final tag = findTag(_surface, 'cover', find.id);
    final from = _head + photoHeight + Gap.lg - shrink;
    final rest = top + (_bar - 30) / 2;
    final turned = (1 - (from - rest) / 150).clamp(0.0, 1.0);
    final settled = ((turned - 0.55) / 0.45).clamp(0.0, 1.0);
    final small = type.title.fontSize! / type.cover.fontSize!;
    final reduced = context.reduceMotion;
    return ClipRect(
      child: Stack(
        children: [
          Positioned(
            // The words keep pace with the page, so they cut the slower
            // photograph off. Below them the page shows through the masthead.
            top: 0,
            left: 0,
            right: 0,
            height: math.max(0, _head + photoHeight - shrink),
            child: Stack(
              children: [
                Positioned(
                  // A little slower than the words: the only parallax in the
                  // app.
                  top: _head - shrink * (reduced ? 1 : 0.86),
                  left: 0,
                  right: 0,
                  height: photoHeight,
                  child: Pressable(
                    label:
                        '${context.tr(find.title)}. ${context.tr(find.line)}',
                    onTap: () => openFind(context, find, tag: tag),
                    child: DetailLens(
                      photo: find.photo,
                      detail: const Rect.fromLTRB(.36, .37, .83, .88),
                      open: focused && !reduced,
                      maxZoom: 1,
                      child: FindFlight(tag: tag, child: FindImage(find.photo)),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: _head,
            child: Vellum(
              border: Border(
                bottom: BorderSide(
                  color: palette.hairline.withValues(alpha: settled),
                ),
              ),
              child: Padding(
                padding: EdgeInsetsDirectional.fromSTEB(
                  margin,
                  top,
                  margin - Gap.sm,
                  0,
                ),
                child: Row(
                  children: [
                    Opacity(
                      opacity: (1 - turned * 2.2).clamp(0, 1),
                      child: LooktaWordmark(
                        name: context.say('لقطة', 'Lookta'),
                      ),
                    ),
                    const Spacer(),
                    if (!largeText)
                      Text(
                        context.say(
                          'العدد ${SampleIssue.number}',
                          'Issue ${SampleIssue.number}',
                        ),
                        style: type.label,
                      ),
                    const SizedBox(width: Gap.xs),
                    IconAction(
                      glyph: LooktaGlyph.draw,
                      label: context.say('فاجئني', 'Surprise me'),
                      onTap: () => openSurprise(context),
                    ),
                  ],
                ),
              ),
            ),
          ),
          PositionedDirectional(
            top: math.max(from, rest),
            start: margin,
            end: margin,
            child: IgnorePointer(
              child: Semantics(
                header: true,
                label: headline,
                child: ExcludeSemantics(
                  child: Opacity(
                    opacity: 1 - settled,
                    child: Transform.scale(
                      scale: 1 + (small - 1) * turned,
                      alignment: AlignmentDirectional.topStart.resolve(
                        Directionality.of(context),
                      ),
                      child: Text(
                        headline,
                        style: type.cover.tint(palette.spot(find.spot)),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (settled > 0)
            PositionedDirectional(
              top: top,
              height: _bar,
              start: margin,
              end: 140,
              child: IgnorePointer(
                child: ExcludeSemantics(
                  child: Opacity(
                    opacity: settled,
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(
                        headline,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: type.title,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  @override
  bool shouldRebuild(_CoverDelegate oldDelegate) =>
      oldDelegate.top != top ||
      oldDelegate.photoHeight != photoHeight ||
      oldDelegate.headlineHeight != headlineHeight ||
      oldDelegate.headline != headline ||
      oldDelegate.focused != focused ||
      oldDelegate.largeText != largeText ||
      oldDelegate.saved != saved ||
      oldDelegate.language != language ||
      oldDelegate.brightness != brightness;
}
