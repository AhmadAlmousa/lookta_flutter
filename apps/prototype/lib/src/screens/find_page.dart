import 'dart:math' as math;

import 'package:lookta_ui/lookta_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../content/finds.dart';
import '../content/issue.dart';
import '../links.dart';
import '../model.dart';
import '../widgets/board_sheet.dart';
import '../widgets/find_layouts.dart';
import 'discover.dart' show groupDigits;

/// How tall the photograph that opens a page is.
double openingPhotoHeight(BuildContext context) {
  final size = MediaQuery.sizeOf(context);
  return math.min(size.width * 1.25, math.max(280, size.height * 0.62));
}

/// One find, from its photographs to where it can be bought.
class FindPage extends StatefulWidget {
  /// Creates the page.
  const FindPage({required this.find, this.tag, super.key});

  /// The find.
  final Find find;

  /// Where its photograph came from.
  final String? tag;

  @override
  State<FindPage> createState() => _FindPageState();
}

class _FindPageState extends State<FindPage> {
  @override
  void initState() {
    super.initState();
    final app = context.appOnce;
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => app.opened(widget.find.id),
    );
  }

  @override
  Widget build(BuildContext context) {
    final find = widget.find;
    final margin = EdgeInsets.symmetric(horizontal: Gap.margin(context));
    final sameFamily = [
      for (final other in sampleFinds)
        if (other.id != find.id && other.interests.any(find.interests.contains))
          other,
    ];
    return PullToReturn(
      builder: (context, physics) => Scaffold(
        extendBody: true,
        body: PhotoBar(
          title: context.tr(find.title),
          photoHeight: openingPhotoHeight(context),
          backLabel: context.say('رجوع', 'Back'),
          trailing: IconAction(
            plate: true,
            glyph: LooktaGlyph.share,
            label: context.say('مشاركة', 'Share'),
            onTap: () => showNotice(
              context,
              context.say(
                'المشاركة موقوفة في النسخة التجريبية',
                'Sharing is off in the prototype',
              ),
            ),
          ),
          child: CustomScrollView(
            physics: physics,
            slivers: [
              SliverToBoxAdapter(
                child: _Gallery(find: find, tag: widget.tag),
              ),
              SliverPadding(
                padding: margin.copyWith(top: Gap.lg, bottom: Gap.xl),
                sliver: SliverToBoxAdapter(child: _TitleAndPrice(find)),
              ),
              SliverSection(
                toned: true,
                head: SectionHead(
                  context.say('ليش اخترناها', 'Why we picked it'),
                  spot: find.spot,
                ),
                slivers: [
                  SliverPadding(
                    padding: margin,
                    sliver: SliverToBoxAdapter(
                      child: WhyWePickedIt(
                        reason: context.tr(find.why),
                        name: context.tr(find.by),
                        spot: find.spot,
                        basis: context.say(
                          'حسب المكتوب في الإعلان، وما جرّبناها',
                          'From the listing. We haven’t tested it',
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              SliverSection(
                head: SectionHead(
                  context.say('التفصيلة المهمة', 'The detail that matters'),
                  spot: find.spot,
                ),
                slivers: [SliverToBoxAdapter(child: _DetailThatMatters(find))],
              ),
              SliverSection(
                toned: true,
                head: SectionHead(
                  context.say('المواصفات', 'What it is'),
                  spot: find.spot,
                ),
                slivers: [
                  SliverPadding(
                    padding: margin,
                    sliver: SliverToBoxAdapter(
                      child: AttributeTable([
                        for (final (label, value) in find.attributes)
                          (context.tr(label), context.tr(value)),
                      ]),
                    ),
                  ),
                ],
              ),
              SliverSection(
                head: SectionHead(
                  context.say('وش تقول الأرقام؟', 'What the numbers say'),
                  spot: find.spot,
                ),
                slivers: [
                  SliverPadding(
                    padding: margin,
                    sliver: SliverToBoxAdapter(
                      child: FactGrid(_facts(context, find)),
                    ),
                  ),
                ],
              ),
              SliverSection(
                toned: true,
                head: SectionHead(
                  context.say('من نفس العالم', 'From the same world'),
                  spot: find.spot,
                ),
                slivers: [
                  FindMasonry(
                    finds: sameFamily.take(4).toList(),
                    surface: 'find-${find.id}',
                    block: 'related',
                  ),
                ],
              ),
              const SliverBarGap(),
            ],
          ),
        ),
        bottomNavigationBar: _BuyBar(find),
      ),
    );
  }

  List<FactLine> _facts(BuildContext context, Find find) => [
    FactLine(
      kind: FactKind.curator,
      figure: '${find.curator}',
      label: context.say('تقييم المحرر', 'Curator rating'),
      source: context.say('من لقطة، من 5', 'Lookta, out of 5'),
    ),
    FactLine(
      kind: FactKind.marketplace,
      figure: '${find.rating}',
      label: context.say('تقييم المشترين', 'Buyers’ rating'),
      source: context.say(
        '${groupDigits(find.reviews)} تقييم في AliExpress',
        'AliExpress, ${groupDigits(find.reviews)} reviews',
      ),
    ),
    FactLine(
      kind: FactKind.feedback,
      figure: '${find.feedback}%',
      label: context.say('آراء إيجابية', 'Positive feedback'),
      source: 'AliExpress',
    ),
    FactLine(
      kind: FactKind.orders,
      figure: groupDigits(find.orders),
      label: context.say('طلب', 'Orders'),
      source: context.say(
        'آخر 30 يوم في AliExpress',
        'AliExpress, last 30 days',
      ),
    ),
  ];
}

class _Gallery extends StatefulWidget {
  const _Gallery({required this.find, required this.tag});

  final Find find;
  final String? tag;

  @override
  State<_Gallery> createState() => _GalleryState();
}

class _GalleryState extends State<_Gallery> {
  final _pages = PageController();
  int _index = 0;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  Future<void> _view(int index) async {
    final left = await PhotoViewer.open(
      context,
      photos: widget.find.photos,
      initial: index,
      closeLabel: context.say('إغلاق', 'Close'),
    );
    if (left != null && _pages.hasClients) _pages.jumpToPage(left);
  }

  @override
  Widget build(BuildContext context) {
    final photos = widget.find.photos;
    return SizedBox(
      height: openingPhotoHeight(context),
      child: CatchFrame(
        caught: context.app.isSaved(widget.find.id),
        child: Stack(
          fit: StackFit.expand,
          children: [
            PageView.builder(
              controller: _pages,
              itemCount: photos.length,
              onPageChanged: (index) => setState(() => _index = index),
              itemBuilder: (context, index) => Semantics(
                button: true,
                label: context.say(
                  'صورة ${index + 1} من ${photos.length}. افتحها كاملة',
                  'Photo ${index + 1} of ${photos.length}. Open it full size',
                ),
                child: GestureDetector(
                  onTap: () => _view(index),
                  child: FindFlight(
                    // Only the photograph on show flies home.
                    tag: index == _index ? widget.tag : null,
                    child: FindImage(photos[index]),
                  ),
                ),
              ),
            ),
            if (photos.length > 1)
              PositionedDirectional(
                start: Gap.margin(context),
                bottom: Gap.md,
                child: _PageMarks(count: photos.length, index: _index),
              ),
          ],
        ),
      ),
    );
  }
}

class _PageMarks extends StatelessWidget {
  const _PageMarks({required this.count, required this.index});

  final int count;
  final int index;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Vellum(
      thick: true,
      radius: Corner.photo,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: Gap.xs, vertical: 7),
        child: Row(
          children: [
            for (var mark = 0; mark < count; mark++)
              Padding(
                padding: EdgeInsetsDirectional.only(
                  start: mark == 0 ? 0 : Gap.xxs,
                ),
                child: SpringBuilder(
                  value: mark == index ? 1 : 0,
                  spring: LooktaSprings.select,
                  builder: (context, t, _) => Container(
                    width: 10 + 10 * t,
                    height: 2,
                    color: Color.lerp(
                      context.palette.edge,
                      context.palette.ink,
                      t.clamp(0, 1),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

class _TitleAndPrice extends StatelessWidget {
  const _TitleAndPrice(this.find);

  final Find find;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final quiet = context.palette.quiet;
    final price = context.app.price(find.price);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(context.tr(find.title), style: type.headline),
        ),
        const SizedBox(height: Gap.xxs),
        Text(context.tr(find.line), style: type.body.tint(quiet)),
        const SizedBox(height: Gap.md),
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.end,
          spacing: Gap.sm,
          children: [
            FindPrice(
              price,
              style: type.headline.tint(context.palette.spot(find.spot)),
              missing: context.say('السعر قديم', 'Price is out of date'),
            ),
            if (price != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 5),
                child: Text(
                  context.say('شفناه يوم 28 ديسمبر', 'Seen on 28 December'),
                  style: type.caption.tint(quiet),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

/// The photograph again, with the frame on the one part worth a closer look.
class _DetailThatMatters extends StatefulWidget {
  const _DetailThatMatters(this.find);

  final Find find;

  @override
  State<_DetailThatMatters> createState() => _DetailThatMattersState();
}

class _DetailThatMattersState extends State<_DetailThatMatters> {
  ScrollPosition? _position;
  bool _open = false;
  bool _shown = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _position?.removeListener(_look);
    _position = Scrollable.maybeOf(context)?.position?..addListener(_look);
  }

  /// Leans in once, when the photograph is properly on screen.
  void _look() {
    if (_shown) return;
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.attached) return;
    final top = box.localToGlobal(Offset.zero).dy;
    if (top > MediaQuery.heightOf(context) * 0.45) return;
    setState(() {
      _shown = true;
      _open = true;
    });
  }

  @override
  void dispose() {
    _position?.removeListener(_look);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final find = widget.find;
    final type = context.type;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AspectRatio(
          aspectRatio: 1,
          child: GestureDetector(
            excludeFromSemantics: true,
            onTap: () => setState(() => _open = !_open),
            child: DetailLens(
              photo: find.photo,
              detail: find.detail,
              open: _open,
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(
            Gap.margin(context),
            Gap.md,
            Gap.margin(context),
            0,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(context.tr(find.detailNote), style: type.title),
              const SizedBox(height: Gap.sm),
              QuietButton(
                glyph: _open ? null : LooktaGlyph.detail,
                label: _open
                    ? context.say('شوف الصورة كاملة', 'See the whole photo')
                    : context.say('قرّب عليها', 'Look closer'),
                onTap: () => setState(() => _open = !_open),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Save, boards and the way out, always in reach.
class _BuyBar extends StatelessWidget {
  const _BuyBar(this.find);

  final Find find;

  @override
  Widget build(BuildContext context) {
    final saved = context.app.isSaved(find.id);
    final title = context.tr(find.title);
    return Vellum(
      thick: true,
      border: Border(top: BorderSide(color: context.palette.hairline)),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsetsDirectional.fromSTEB(
            Gap.sm,
            Gap.sm,
            Gap.margin(context),
            Gap.xs,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  FrameSave(
                    saved: saved,
                    label: saved
                        ? context.say('شيل $title', 'Remove $title')
                        : context.say('احفظ $title', 'Save $title'),
                    onChanged: (value) =>
                        changeSaved(context, find, value: value),
                  ),
                  IconAction(
                    glyph: LooktaGlyph.board,
                    label: context.say('حطّها في لوحة', 'Add to a board'),
                    onTap: () => openBoardSheet(context, find),
                  ),
                  const SizedBox(width: Gap.xs),
                  Expanded(
                    child: InkButton.action(
                      label: context.say(
                        'شوفها في AliExpress',
                        'See it on AliExpress',
                      ),
                      glyph: LooktaGlyph.outbound,
                      onTap: () => _leave(context),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: Gap.xs),
              Disclosure(
                context.say(
                  'لو اشتريت من الرابط، ممكن تاخذ لقطة عمولة.',
                  'Lookta may earn a commission if you buy.',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _leave(BuildContext context) => showPaperSheet<void>(
    context,
    title: context.say('هنا ينفتح AliExpress', 'AliExpress opens here'),
    builder: (context) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          context.say(
            'هذي نسخة تجريبية ببيانات وهمية، فما فيه رابط شراء. '
                'في التطبيق ينفتح المنتج في AliExpress مباشرة.',
            'This is a prototype with invented data, so there is nothing to '
                'buy. In the app this opens the product on AliExpress.',
          ),
          style: context.type.body,
        ),
        const SizedBox(height: Gap.lg),
        InkButton(
          label: context.say('فهمت', 'Got it'),
          onTap: () => Navigator.of(context).pop(),
        ),
      ],
    ),
  );
}

/// The collections named by [ids], as ways on.
List<Widget> trails(BuildContext context, List<String> ids) => [
  for (final id in ids) ...[
    const Hairline(),
    Builder(
      builder: (context) {
        final collection = SampleIssue.collection(id);
        return Trail(
          title: context.tr(collection.title),
          count: context.tr(collection.note),
          photos: [for (final find in collection.finds) findsById[find]!.photo],
          spot: collection.spot,
          onTap: () => openCollection(context, collection),
        );
      },
    ),
  ],
];
