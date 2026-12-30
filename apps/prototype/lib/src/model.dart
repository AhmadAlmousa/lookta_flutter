import 'package:flutter/widgets.dart';
import 'package:lookta_ui/lookta_ui.dart';

/// The same words in both languages.
typedef Bi = ({String ar, String en});

/// What a reader can be interested in, named the way people think.
enum Interest {
  entry((ar: 'مداخل البيوت', en: 'entryways')),
  kitchen((ar: 'المطابخ الصغيرة', en: 'small kitchens')),
  desk((ar: 'مكتب مرتّب', en: 'tidy desks')),
  coffee((ar: 'قهوة البيت', en: 'coffee at home')),
  evening((ar: 'إضاءة المساء', en: 'evening light')),
  road((ar: 'الطلعات والسفر', en: 'days out')),
  clever((ar: 'حلول ذكية', en: 'clever fixes')),
  sound((ar: 'صوت وصورة', en: 'sound and pictures'));

  const Interest(this.words);

  /// Name as it reads inside a sentence.
  final Bi words;

  /// Name standing on its own.
  Bi get title =>
      (ar: words.ar, en: words.en[0].toUpperCase() + words.en.substring(1));

  /// The ink its words are written in.
  SpotInk get spot => switch (this) {
    entry => SpotInk.olive,
    kitchen => SpotInk.leaf,
    desk => SpotInk.sky,
    coffee => SpotInk.caramel,
    evening => SpotInk.sun,
    road => SpotInk.teal,
    clever => SpotInk.violet,
    sound => SpotInk.rose,
  };

  /// Interests that sit next to this one.
  List<Interest> get neighbours => switch (this) {
    entry => const [clever, evening],
    kitchen => const [coffee, clever],
    desk => const [clever, sound],
    coffee => const [kitchen, evening],
    evening => const [coffee, sound],
    road => const [sound, clever],
    clever => const [desk, entry],
    sound => const [road, desk],
  };
}

/// One find, with everything its page needs.
@immutable
class Find {
  const Find({
    required this.id,
    required this.title,
    required this.line,
    required this.why,
    required this.detail,
    required this.detailNote,
    required this.photos,
    required this.price,
    required this.interests,
    required this.feedback,
    required this.orders,
    required this.rating,
    required this.reviews,
    required this.curator,
    required this.attributes,
    required this.by,
    this.age = 3,
    this.aspectRatio = 4 / 5,
  });

  final String id;
  final Bi title;
  final Bi line;
  final Bi why;

  /// The part that matters, in fractions of the first photograph.
  final Rect detail;
  final Bi detailNote;
  final List<FindPhoto> photos;

  /// In SAR.
  final double price;
  final List<Interest> interests;

  /// Positive feedback, in percent.
  final int feedback;

  /// Orders in 30 days.
  final int orders;

  /// Marketplace rating and how many people left one.
  final double rating;
  final int reviews;

  /// Lookta's own rating, out of 5.
  final double curator;
  final List<(Bi, Bi)> attributes;
  final Bi by;

  /// Days since it was published.
  final int age;

  /// Shape of its card in a mixed grid.
  final double aspectRatio;

  FindPhoto get photo => photos.first;

  /// The ink of the interest it belongs to first.
  SpotInk get spot => interests.first.spot;
}

/// A short piece of writing around a few finds.
@immutable
class Story {
  const Story({
    required this.id,
    required this.title,
    required this.standfirst,
    required this.photo,
    required this.passages,
    required this.by,
    required this.minutes,
    required this.trails,
    required this.interest,
    this.openerRatio = 1,
  });

  final String id;
  final Bi title;
  final Bi standfirst;
  final FindPhoto photo;

  /// Words, each followed by the finds they lead to.
  final List<(Bi, List<String>)> passages;
  final Bi by;
  final int minutes;

  /// Collections to continue with.
  final List<String> trails;
  final double openerRatio;

  /// What it is about.
  final Interest interest;

  List<String> get finds => [for (final (_, ids) in passages) ...ids];
}

/// A named set of finds.
@immutable
class Collection {
  const Collection({
    required this.id,
    required this.title,
    required this.note,
    required this.finds,
    required this.spot,
  });

  final String id;
  final Bi title;
  final Bi note;
  final List<String> finds;
  final SpotInk spot;
}

/// An earlier issue.
@immutable
class PastIssue {
  const PastIssue(this.number, this.title, this.photo, this.collection);

  final int number;
  final Bi title;
  final FindPhoto photo;
  final String collection;
}
