import 'package:lookta_ui/lookta_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../content/finds.dart';
import '../model.dart';
import '../widgets/find_layouts.dart';
import 'discover.dart' show storyMeta;
import 'find_page.dart' show openingPhotoHeight, trails;

/// A story: words, the finds they lead to, and three ways on.
class StoryPage extends StatelessWidget {
  /// Creates the page.
  const StoryPage({required this.story, this.tag, super.key});

  /// The story.
  final Story story;

  /// Where its photograph came from.
  final String? tag;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final margin = EdgeInsets.symmetric(horizontal: Gap.margin(context));
    return PullToReturn(
      builder: (context, physics) => Scaffold(
        body: PhotoBar(
          title: context.tr(story.title),
          photoHeight: openingPhotoHeight(context),
          backLabel: context.say('رجوع', 'Back'),
          child: CustomScrollView(
            physics: physics,
            slivers: [
              SliverToBoxAdapter(
                child: SizedBox(
                  height: openingPhotoHeight(context),
                  child: FindFlight(tag: tag, child: FindImage(story.photo)),
                ),
              ),
              SliverPadding(
                padding: margin,
                sliver: SliverList.list(
                  children: [
                    const SizedBox(height: Gap.lg),
                    Semantics(
                      header: true,
                      child: Text(
                        context.tr(story.title),
                        style: type.cover.copyWith(
                          fontSize: type.cover.fontSize! - 4,
                          color: context.palette.spot(story.interest.spot),
                        ),
                      ),
                    ),
                    const SizedBox(height: Gap.sm),
                    Text(context.tr(story.standfirst), style: type.title),
                    const SizedBox(height: Gap.lg),
                    Byline(
                      name: context.tr(story.by),
                      role: storyMeta(context, story),
                      spot: story.interest.spot,
                    ),
                  ],
                ),
              ),
              for (final (index, (words, finds)) in story.passages.indexed) ...[
                SliverPadding(
                  padding: margin.copyWith(top: Gap.xl, bottom: Gap.xl),
                  sliver: SliverToBoxAdapter(
                    child: Text(context.tr(words), style: type.body),
                  ),
                ),
                for (var at = 0; at < finds.length; at += 2)
                  SliverToBoxAdapter(
                    child: FindPair(
                      surface: 'story-${story.id}',
                      block: '$index-$at',
                      finds: [
                        for (final id in finds.skip(at).take(2)) findsById[id]!,
                      ],
                    ),
                  ),
              ],
              const SliverGap(Gap.xl),
              SliverSection(
                toned: true,
                head: SectionHead(
                  context.say('وين تكمّل؟', 'Where next?'),
                  note: context.say(
                    'كل طريق قصير، وله نهاية',
                    'Each trail is short, and it ends',
                  ),
                  spot: story.interest.spot,
                ),
                slivers: [
                  SliverPadding(
                    padding: margin,
                    sliver: SliverList.list(
                      children: trails(context, story.trails),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
