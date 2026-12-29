import 'package:lookta_ui/lookta_ui.dart';
import 'package:material_ui/material_ui.dart';

import 'content/finds.dart';
import 'model.dart';

/// How recent the magazine on the phone is.
enum EditionAge {
  /// Published today.
  fresh((ar: 'جديد', en: 'Fresh')),

  /// Over a week old. Prices are hidden rather than shown stale.
  old((ar: 'قديم', en: 'Old')),

  /// Nothing to read, and no way to fetch it.
  missing((ar: 'ما وصل', en: 'Missing'));

  const EditionAge(this.words);

  /// Display name.
  final Bi words;
}

/// A reader's own named set of finds.
class Board {
  /// Creates a board.
  Board(this.name, this.finds);

  /// The reader's name for it.
  Bi name;

  /// Find IDs, newest first.
  final List<String> finds;
}

/// Everything the reader can change. Lives in memory only.
class AppState extends ChangeNotifier {
  /// Creates a reader part-way through their first month.
  AppState({this.language = 'ar', this.themeMode = ThemeMode.system});

  /// Currencies with a fixed official dollar peg, as units per riyal.
  static const rates = {
    'SAR': 1.0,
    'AED': 3.6725 / 3.75,
    'QAR': 3.64 / 3.75,
    'BHD': 0.376 / 3.75,
    'OMR': 0.3845 / 3.75,
    'USD': 1 / 3.75,
  };

  /// `ar` or `en`.
  String language;

  /// Light, dark, or whatever the phone uses.
  ThemeMode themeMode;

  /// ISO 4217 code of the display currency.
  String currency = 'SAR';

  /// Which edition the prototype pretends to hold.
  EditionAge edition = EditionAge.fresh;

  /// One quiet notification a day.
  bool dailyCover = false;

  /// Whether Lookta may reorder the "for you" slots.
  bool personal = true;

  /// Chosen interests.
  final interests = {Interest.entry, Interest.desk, Interest.coffee};

  /// Saved find IDs, newest first.
  final saved = ['mushroom', 'pegboard', 'dripper', 'radio', 'stool'];

  /// Private notes by find ID.
  final notes = {'mushroom': 'لغرفة الجلوس، جنب الكنبة'};

  /// The reader's boards.
  final boards = [
    Board(
      (ar: 'بيتنا الجديد', en: 'The new flat'),
      ['mushroom', 'pegboard', 'stool'],
    ),
    Board((ar: 'هدايا', en: 'Presents'), ['radio', 'dripper']),
  ];

  /// Recently opened find IDs, newest first.
  final recent = ['knife', 'grinder', 'arm_lamp'];

  /// Finds the reader waved away in Surprise Me.
  final skipped = <String>{};

  /// How many saves have been made, which nudges the Saved tab.
  int catches = 0;

  /// Applies [change] and tells everyone.
  void update(VoidCallback change) {
    change();
    notifyListeners();
  }

  /// Whether a find is saved.
  bool isSaved(String id) => saved.contains(id);

  /// Saves or lets go of a find.
  void setSaved(String id, {required bool value}) => update(() {
    saved.remove(id);
    if (value) {
      saved.insert(0, id);
      catches++;
    }
  });

  /// Lets go of a find, and returns a way to put everything back.
  VoidCallback letGo(String id) {
    final at = saved.indexOf(id);
    final homes = {
      for (final board in boards)
        if (board.finds.contains(id)) board: board.finds.indexOf(id),
    };
    update(() {
      saved.remove(id);
      for (final board in homes.keys) {
        board.finds.remove(id);
      }
    });
    return () => update(() {
      if (!saved.contains(id)) saved.insert(at.clamp(0, saved.length), id);
      homes.forEach((board, at) {
        if (!board.finds.contains(id)) {
          board.finds.insert(at.clamp(0, board.finds.length), id);
        }
      });
    });
  }

  /// Notes that a find was opened.
  void opened(String id) {
    recent
      ..remove(id)
      ..insert(0, id);
    if (recent.length > 8) recent.removeLast();
    notifyListeners();
  }

  /// A riyal amount in the reader's currency, or null if it is too old.
  LooktaPrice? price(double riyals) => edition == EditionAge.fresh
      ? LooktaPrice(
          double.parse((riyals * rates[currency]!).toStringAsFixed(2)),
          currency,
        )
      : null;

  /// The saved finds.
  List<Find> get savedFinds => [for (final id in saved) findsById[id]!];
}

/// Hands [AppState] down the tree.
class AppScope extends InheritedNotifier<AppState> {
  /// Creates the scope.
  const AppScope({required AppState state, required super.child, super.key})
    : super(notifier: state);
}

/// Short access to state and words.
extension AppContext on BuildContext {
  /// The app's state. Rebuilds the caller when it changes.
  AppState get app => dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;

  /// The app's state, without rebuilding.
  AppState get appOnce => getInheritedWidgetOfExactType<AppScope>()!.notifier!;

  /// Whether the page reads right to left.
  bool get arabic => Localizations.localeOf(this).languageCode == 'ar';

  /// Picks the reader's language.
  String tr(Bi words) => arabic ? words.ar : words.en;

  /// Picks the reader's language from two literals.
  String say(String ar, String en) => arabic ? ar : en;
}
