import 'package:lookta_ui/lookta_ui.dart';
import 'package:material_ui/material_ui.dart';

import 'app_state.dart';
import 'model.dart';
import 'screens/find_page.dart';
import 'screens/set_page.dart';
import 'screens/story_page.dart';
import 'widgets/board_sheet.dart';

/// Opens a find's page, flying its photograph there from [tag].
void openFind(BuildContext context, Find find, {String? tag}) {
  Navigator.of(context).push(
    FindRoute<void>(
      builder: (context) => FindPage(find: find, tag: tag),
    ),
  );
}

/// Opens a story, flying its photograph there from [tag].
void openStory(BuildContext context, Story story, {String? tag}) {
  Navigator.of(context).push(
    FindRoute<void>(
      builder: (context) => StoryPage(story: story, tag: tag),
    ),
  );
}

/// Opens a collection.
void openCollection(BuildContext context, Collection collection) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (context) => SetPage.collection(collection),
    ),
  );
}

/// Opens everything on one interest.
void openInterest(BuildContext context, Interest interest) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (context) => SetPage.interest(interest)),
  );
}

/// Saves at once. Letting go also offers a way back.
void changeSaved(BuildContext context, Find find, {required bool value}) {
  final app = context.appOnce;
  if (value) {
    app.setSaved(find.id, value: true);
    return;
  }
  showNotice(
    context,
    context.say('طلعت من لقطاتك', 'Removed from your saves'),
    undoLabel: context.say('رجّعها', 'Undo'),
    onUndo: app.letGo(find.id),
  );
}

/// What a card shows for [find], wired to the app.
FindSummary summarize(
  BuildContext context,
  Find find, {
  required String surface,
  required String block,
}) {
  final app = context.app;
  final saved = app.isSaved(find.id);
  final title = context.tr(find.title);
  final tag = findTag(surface, block, find.id);
  return FindSummary(
    title: title,
    line: context.tr(find.line),
    photo: find.photo,
    spot: find.spot,
    price: app.price(find.price),
    saved: saved,
    saveLabel: saved
        ? context.say('شيل $title من لقطاتي', 'Remove $title from saves')
        : context.say('احفظ $title', 'Save $title'),
    onSave: (value) => changeSaved(context, find, value: value),
    onOpen: () => openFind(context, find, tag: tag),
    onHold: () => openBoardSheet(context, find),
    tag: tag,
  );
}
