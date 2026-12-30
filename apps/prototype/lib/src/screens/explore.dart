import 'package:lookta_ui/lookta_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../content/finds.dart';
import '../content/issue.dart';
import '../content/photos.dart';
import '../discovery.dart';
import '../links.dart';
import '../model.dart';
import '../widgets/filter_sheet.dart';
import '../widgets/find_layouts.dart';
import 'discover.dart' show CollectionRail;
import 'surprise.dart';

const _surface = 'explore';

/// Everything ever published, by interest, collection, search and issue.
class ExploreScreen extends StatefulWidget {
  /// Creates the screen.
  const ExploreScreen({required this.scroll, super.key});

  /// Shared with the shell, which can return it to the top.
  final ScrollController scroll;

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final _query = TextEditingController();
  Filters _filters = const Filters();
  String _words = '';

  @override
  void initState() {
    super.initState();
    _query.addListener(_search);
  }

  /// New results are read from the top.
  void _search() {
    if (_query.text == _words) return;
    setState(() => _words = _query.text);
    if (widget.scroll.hasClients) widget.scroll.jumpTo(0);
  }

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  Future<void> _narrow() async {
    final chosen = await openFilterSheet(
      context,
      filters: _filters,
      query: _query.text,
    );
    if (chosen != null && mounted) setState(() => _filters = chosen);
  }

  void _clear() {
    _query.clear();
    setState(() => _filters = const Filters());
  }

  /// Somewhere to go when a search comes up empty.
  Iterable<Interest> get _nearby => _filters.interests.isEmpty
      ? Interest.values.take(3)
      : {
          for (final interest in _filters.interests) ...interest.neighbours,
        }.difference(_filters.interests).take(3);

  bool get _looking => _query.text.trim().isNotEmpty || _filters.count > 0;

  @override
  Widget build(BuildContext context) => CustomScrollView(
    controller: widget.scroll,
    keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
    slivers: [
      SliverVellumBar(
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: EdgeInsetsDirectional.fromSTEB(
              Gap.margin(context),
              Gap.xs,
              Gap.margin(context) - Gap.sm,
              Gap.sm,
            ),
            child: Row(
              children: [
                Expanded(
                  child: SearchField(
                    controller: _query,
                    hint: context.say('وش تدوّر عليه؟', 'What are you after?'),
                    clearLabel: context.say('امسح البحث', 'Clear search'),
                  ),
                ),
                const SizedBox(width: Gap.xxs),
                IconAction(
                  glyph: LooktaGlyph.filter,
                  label: _filters.count == 0
                      ? context.say('ضيّق الاختيار', 'Filters')
                      : context.say(
                          'ضيّق الاختيار، ${_filters.count} مفعّلة',
                          'Filters, ${_filters.count} on',
                        ),
                  onTap: _narrow,
                ),
              ],
            ),
          ),
        ),
      ),
      ...(_looking ? _results(context) : _wander(context)),
      const SliverBarGap(),
    ],
  );

  List<Widget> _results(BuildContext context) {
    final finds = searchFinds(_query.text, _filters);
    final type = context.type;
    return [
      if (_filters.count > 0)
        SliverToBoxAdapter(
          child: ChoiceRow<Object>(
            options: [..._filters.interests, if (_filters.hasPrice) 'price'],
            labelOf: (option) => option is Interest
                ? context.tr(option.title)
                : context.say('السعر', 'Price'),
            isSelected: (_) => true,
            onTap: (option) => setState(() {
              _filters = option is Interest
                  ? _filters.copyWith(
                      interests: _filters.interests.difference({option}),
                    )
                  : _filters.copyWith(
                      minPrice: 0,
                      maxPrice: Filters.priceCeiling,
                    );
            }),
          ),
        ),
      SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            Gap.margin(context),
            Gap.xs,
            Gap.margin(context),
            Gap.md,
          ),
          child: Semantics(
            liveRegion: true,
            child: Text(
              finds.isEmpty
                  ? context.say('ما لقينا شيء', 'Nothing found')
                  : '${findCount(context, finds.length)}، '
                            '${context.tr(_filters.sort.words)}'
                        .replaceAll('، ', context.say('، ', ', ')),
              style: type.label.tint(context.palette.quiet),
            ),
          ),
        ),
      ),
      if (finds.isEmpty)
        SliverToBoxAdapter(
          child: EmptyPage(
            title: context.say(
              'ما عندنا هذي. للحين.',
              'We don’t have that. Yet.',
            ),
            message: context.say(
              'جرّب كلمة أوسع، أو ابدأ من شيء قريب.',
              'Try a wider word, or start from something nearby.',
            ),
            action: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final interest in _nearby)
                  TextAction(
                    label: context.tr(interest.title),
                    onTap: () => openInterest(context, interest),
                  ),
                const SizedBox(height: Gap.md),
                QuietButton(
                  label: context.say('ارجع لكل شيء', 'Back to everything'),
                  onTap: _clear,
                ),
              ],
            ),
          ),
        )
      else
        FindMasonry(finds: finds, surface: _surface, block: 'results'),
      const SliverGap(Gap.section),
    ];
  }

  List<Widget> _wander(BuildContext context) => [
    SliverSection(
      head: SectionHead(
        context.say('تصفّح بالاهتمام', 'Browse by interest'),
        spot: SpotInk.teal,
      ),
      slivers: const [SliverToBoxAdapter(child: _Interests())],
    ),
    const SliverToBoxAdapter(child: _SurpriseDoor()),
    SliverSection(
      head: SectionHead(
        context.say('مجموعات', 'Collections'),
        spot: SpotInk.rose,
      ),
      slivers: const [SliverToBoxAdapter(child: CollectionRail())],
    ),
    SliverSection(
      toned: true,
      head: SectionHead(
        context.say('أعداد سابقة', 'Past issues'),
        spot: SpotInk.caramel,
      ),
      slivers: const [SliverToBoxAdapter(child: _Archive())],
    ),
    SliverSection(
      head: SectionHead(
        context.say('الرف', 'The shelf'),
        note: context.say('كل اللي نشرناه', 'Everything we’ve published'),
        spot: SpotInk.sky,
      ),
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              Gap.margin(context),
              0,
              Gap.margin(context),
              Gap.lg,
            ),
            child: TabChoice(
              options: SortBy.values,
              value: _filters.sort,
              labelOf: (sort) => context.tr(sort.words),
              onChanged: (sort) =>
                  setState(() => _filters = _filters.copyWith(sort: sort)),
            ),
          ),
        ),
        FindMasonry(
          finds: searchFinds('', _filters),
          surface: _surface,
          block: 'shelf',
        ),
      ],
    ),
  ];
}

/// Interests as a wall of photographs, uneven on purpose.
class _Interests extends StatelessWidget {
  const _Interests();

  static final _photos = {
    Interest.entry: Photos.storyEntry,
    Interest.kitchen: Photos.storyKitchen,
    Interest.desk: Photos.storyDesk,
    Interest.coffee: Photos.issueCoffee,
    Interest.evening: Photos.issueLight,
    Interest.road: Photos.issueRoad,
    Interest.clever: findsById['cable']!.photo,
    Interest.sound: findsById['radio']!.photo,
  };

  @override
  Widget build(BuildContext context) {
    final large = context.largeText;
    const wall = [
      ([(Interest.kitchen, 3), (Interest.evening, 2)], 188.0),
      ([(Interest.entry, 1), (Interest.coffee, 1), (Interest.road, 1)], 148.0),
      ([(Interest.sound, 2), (Interest.desk, 3)], 188.0),
      ([(Interest.clever, 1)], 148.0),
    ];
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: Gap.margin(context)),
      child: Column(
        children: [
          if (large)
            for (final interest in Interest.values)
              Padding(
                padding: const EdgeInsets.only(bottom: Gap.sm),
                child: _InterestTile(interest, _photos[interest]!, 148),
              )
          else
            for (final (row, height) in wall)
              Padding(
                padding: const EdgeInsets.only(bottom: Gap.sm),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final (index, (interest, flex)) in row.indexed) ...[
                      if (index > 0) const SizedBox(width: Gap.xs),
                      Expanded(
                        flex: flex,
                        child: _InterestTile(
                          interest,
                          _photos[interest]!,
                          height,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
        ],
      ),
    );
  }
}

class _InterestTile extends StatelessWidget {
  const _InterestTile(this.interest, this.photo, this.height);

  final Interest interest;
  final FindPhoto photo;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: () => openInterest(context, interest),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.all(Corner.photo),
            child: SizedBox(
              height: height,
              width: double.infinity,
              child: FindImage(photo),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: Gap.xs),
            child: Text(
              context.tr(interest.title),
              style: context.type.label.tint(
                context.palette.spot(interest.spot),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The way into Surprise Me: the page turned to its night side.
class _SurpriseDoor extends StatelessWidget {
  const _SurpriseDoor();

  @override
  Widget build(BuildContext context) {
    final night = LooktaUiTheme.of(
      Theme.of(context).brightness == Brightness.dark
          ? Brightness.light
          : Brightness.dark,
      Localizations.localeOf(context).languageCode,
    );
    return Theme(
      data: night,
      child: Builder(
        builder: (context) {
          final type = context.type;
          final margin = Gap.margin(context);
          return Pressable(
            onTap: () => openSurprise(context),
            child: ColoredBox(
              color: context.palette.paper,
              child: Padding(
                padding: EdgeInsets.fromLTRB(margin, Gap.xl, margin, Gap.xl),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const _Fan(),
                    const SizedBox(height: Gap.lg),
                    Text(
                      context.say('فاجئني', 'Surprise me'),
                      style: type.headline,
                    ),
                    const SizedBox(height: Gap.xxs),
                    Text(
                      context.say(
                        'خمس لقطات، وحدة ورا الثانية. احفظ أو عدّي.',
                        'Five finds, one after another. Keep it or pass.',
                      ),
                      style: type.body.tint(context.palette.quiet),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _Fan extends StatelessWidget {
  const _Fan();

  @override
  Widget build(BuildContext context) {
    const ids = ['bottles', 'dripper', 'instant', 'radio', 'keyboard'];
    return SizedBox(
      height: 132,
      child: LayoutBuilder(
        builder: (context, constraints) {
          const width = 92.0;
          final step = (constraints.maxWidth - width) / (ids.length - 1);
          return Stack(
            children: [
              // The framed one goes on last, so nothing covers its corners.
              for (final (index, id) in [
                for (final at in [0, 1, 3, 4, 2]) (at, ids[at]),
              ])
                PositionedDirectional(
                  start: step * index,
                  top: index.isEven ? 0 : 16,
                  width: width,
                  height: 116,
                  child: Frame(
                    inset: index == 2 ? -6 : 0,
                    color: index == 2 ? null : const Color(0x00000000),
                    stroke: 2.5,
                    child: ClipRRect(
                      borderRadius: const BorderRadius.all(Corner.photo),
                      child: FindImage(findsById[id]!.photo),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _Archive extends StatelessWidget {
  const _Archive();

  @override
  Widget build(BuildContext context) => Rail(
    itemWidth: 176,
    itemCount: SampleIssue.archive.length,
    itemBuilder: (context, index) {
      final issue = SampleIssue.archive[index];
      return Pressable(
        onTap: () =>
            openCollection(context, SampleIssue.collection(issue.collection)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.all(Corner.photo),
              child: AspectRatio(
                aspectRatio: 3 / 4,
                child: FindImage(issue.photo),
              ),
            ),
            const SizedBox(height: Gap.sm),
            Text(
              context.tr(issue.title),
              style: context.type.label.tint(
                context.palette.spot(
                  SampleIssue.collection(issue.collection).spot,
                ),
              ),
            ),
            Text(
              context.say('العدد ${issue.number}', 'Issue ${issue.number}'),
              style: context.type.caption.tint(context.palette.quiet),
            ),
          ],
        ),
      );
    },
  );
}
