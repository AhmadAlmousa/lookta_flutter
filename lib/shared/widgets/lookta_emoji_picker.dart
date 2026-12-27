/// The one emoji chooser every symbol field opens.
///
/// Symbols are typed nowhere in Lookta. A free text field asking for an emoji
/// works only for someone with an emoji keyboard already open, which on the
/// desktop web build is nobody, and it accepts an entire paragraph just as
/// readily as one character. This offers a searchable set instead and returns
/// exactly one grapheme or nothing.
library;

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:unicode_emojis/unicode_emojis.dart';

import '../../l10n/l10n.dart';

/// One offered emoji and the words that should find it.
///
/// Keywords are carried beside the character rather than derived from it: an
/// emoji has no searchable text of its own, and the Unicode name alone would
/// not match "sale", "shipping" or "gift" the way an editorial catalogue needs.
class EmojiOption {
  /// Creates a searchable emoji.
  const EmojiOption(this.emoji, this.keywords);

  /// The character itself.
  final String emoji;

  /// Lowercase words that should match this emoji, space separated.
  final String keywords;

  /// Whether [query] should surface this emoji.
  bool matches(String query) =>
      query.isEmpty || keywords.contains(query) || emoji == query;
}

/// One named group of emoji in the picker.
class EmojiGroup {
  /// Creates a group.
  const EmojiGroup(this.name, this.options);

  /// Heading shown above the group.
  final String name;

  /// The group's emoji.
  final List<EmojiOption> options;
}

/// A labelled field that opens [showEmojiPicker] instead of a keyboard.
///
/// Shows the current choice at the size it will be rendered at, so a symbol
/// chosen for a category reads here the way it will read in the catalogue.
class EmojiField extends StatelessWidget {
  /// Creates an emoji field.
  const EmojiField({
    required this.value,
    required this.onChanged,
    required this.label,
    this.helperText,
    super.key,
  });

  /// Currently chosen emoji, or null for none.
  final String? value;

  /// Called with the new choice, or null when it is cleared.
  final ValueChanged<String?> onChanged;

  /// Field label.
  final String label;

  /// Optional line under the field.
  final String? helperText;

  @override
  Widget build(BuildContext context) {
    final chosen = value?.trim();
    final hasValue = chosen != null && chosen.isNotEmpty;
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () async {
        final picked = await showEmojiPicker(context, selected: chosen);
        // A dismissed sheet returns null and must not clear the field; only
        // the sheet's own Remove action does that, and it returns an empty
        // string to say so.
        if (picked == null) return;
        onChanged(picked.isEmpty ? null : picked);
      },
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          helperText: helperText,
          suffixIcon: const Icon(Icons.emoji_emotions_outlined),
        ),
        child: Row(
          children: [
            Text(
              hasValue ? chosen : '—',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: hasValue
                    ? null
                    : Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(width: 12),
            if (!hasValue)
              Text(
                context.l10n.emojiNone,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Opens the picker and answers with the chosen emoji.
///
/// Returns null when dismissed, an empty string when the choice was removed,
/// and the emoji otherwise. The three are distinct because "unchanged" and
/// "cleared" are different intentions and a nullable string alone cannot carry
/// both.
Future<String?> showEmojiPicker(BuildContext context, {String? selected}) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) => _EmojiPickerSheet(selected: selected),
  );
}

class _EmojiPickerSheet extends StatefulWidget {
  const _EmojiPickerSheet({required this.selected});

  final String? selected;

  @override
  State<_EmojiPickerSheet> createState() => _EmojiPickerSheetState();
}

class _EmojiPickerSheetState extends State<_EmojiPickerSheet> {
  final _search = TextEditingController();
  var _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final groups = [
      for (final group in offeredEmojiGroups(context.l10n.emojiSuggested))
        if (group.options.where((option) => option.matches(_query))
            case final options when options.isNotEmpty)
          EmojiGroup(group.name, options.toList(growable: false)),
    ];

    // The keyboard is the whole reason this measures anything. The sheet used
    // to size its grid at half the *screen*, which is most of what is left
    // once a keyboard covers the bottom third — so opening the search that
    // this picker autofocuses overflowed the column by the difference. The
    // budget is what the keyboard leaves behind, and the grid below is
    // `Flexible` so the column can always give way rather than overflow.
    final insets = MediaQuery.viewInsetsOf(context).bottom;
    final padding = MediaQuery.paddingOf(context);
    final available =
        MediaQuery.sizeOf(context).height - insets - padding.vertical;

    return Padding(
      padding: EdgeInsets.only(bottom: insets),
      child: SafeArea(
        top: false,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: math.max(available * 0.9, 200),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        context.l10n.emojiPickerTitle,
                        style: theme.textTheme.titleLarge,
                      ),
                    ),
                    if (widget.selected?.isNotEmpty ?? false)
                      TextButton.icon(
                        onPressed: () => Navigator.of(context).pop(''),
                        icon: const Icon(Icons.backspace_outlined, size: 18),
                        label: Text(context.l10n.emojiRemove),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: TextField(
                  controller: _search,
                  autofocus: true,
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    labelText: context.l10n.emojiSearchLabel,
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _query.isEmpty
                        ? null
                        : IconButton(
                            icon: const Icon(Icons.close),
                            tooltip: MaterialLocalizations.of(
                              context,
                            ).deleteButtonTooltip,
                            onPressed: () {
                              _search.clear();
                              setState(() => _query = '');
                            },
                          ),
                  ),
                  onChanged: (value) =>
                      setState(() => _query = value.trim().toLowerCase()),
                ),
              ),
              const SizedBox(height: 14),
              Flexible(
                child: groups.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.fromLTRB(20, 32, 20, 32),
                        child: Text(
                          context.l10n.emojiNoResults,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: Theme.of(
                              context,
                            ).colorScheme.onSurfaceVariant,
                          ),
                        ),
                      )
                    : _EmojiGrid(groups: groups, selected: widget.selected),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Every matching group, lazily built so two thousand cells cost one screen.
///
/// Slivers rather than a `ListView` of `Wrap`s: a `Wrap` lays out all of its
/// children whichever ones are on screen, which is affordable for a curated
/// hundred and is not for the whole Unicode set.
class _EmojiGrid extends StatelessWidget {
  const _EmojiGrid({required this.groups, required this.selected});

  final List<EmojiGroup> groups;
  final String? selected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return CustomScrollView(
      slivers: [
        for (final group in groups) ...[
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(22, 10, 22, 8),
              child: Text(
                group.name.toUpperCase(),
                style: theme.textTheme.labelSmall?.copyWith(
                  letterSpacing: 1.2,
                  fontWeight: FontWeight.w800,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            sliver: SliverGrid.builder(
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 52,
                mainAxisSpacing: 4,
                crossAxisSpacing: 4,
              ),
              itemCount: group.options.length,
              itemBuilder: (context, index) => _EmojiCell(
                option: group.options[index],
                selected: group.options[index].emoji == selected,
              ),
            ),
          ),
        ],
        const SliverToBoxAdapter(child: SizedBox(height: 16)),
      ],
    );
  }
}

class _EmojiCell extends StatelessWidget {
  const _EmojiCell({required this.option, required this.selected});

  final EmojiOption option;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      // The character alone is announced as its Unicode name, which is often
      // nothing like the word someone searched for. The keywords are the words
      // this catalogue actually uses for it.
      label: option.keywords.split(' ').first,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => Navigator.of(context).pop(option.emoji),
        child: Container(
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: selected
                ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.16)
                : null,
            border: selected
                ? Border.all(
                    color: Theme.of(context).colorScheme.primary,
                    width: 2,
                  )
                : null,
          ),
          child: Text(option.emoji, style: const TextStyle(fontSize: 24)),
        ),
      ),
    );
  }
}

/// Everything the picker offers: the shortlist first, then all of Unicode.
///
/// [suggestedName] titles the shortlist, which is [emojiGroups] flattened into
/// one group at the top. It stays first because it is the only part of this
/// list written for a shopping catalogue: its keywords answer "sale",
/// "shipping" and "delivery", which no Unicode name does. Everything below it
/// is the complete set, grouped and ordered the way Unicode groups and orders
/// it, so a symbol that is simply not in the shortlist can still be found.
///
/// The Unicode half is built once and reused: it is two thousand entries, and
/// rebuilding it on every keystroke of the search field would be the most
/// expensive thing this widget does.
List<EmojiGroup> offeredEmojiGroups(String suggestedName) => [
  EmojiGroup(suggestedName, [
    for (final group in emojiGroups) ...group.options,
  ]),
  ..._unicodeGroups ??= _buildUnicodeGroups(),
];

List<EmojiGroup>? _unicodeGroups;

/// Reads `package:unicode_emojis` into the picker's own shape.
///
/// Skin-tone variations are left out. They multiply the set several times over
/// for a distinction that means nothing on the only thing these mark — a
/// category badge — and the base glyph is what an editor is choosing.
///
/// An emoji superseded by another is dropped too: offering both spellings of
/// one symbol asks the editor a question that has no consequence.
List<EmojiGroup> _buildUnicodeGroups() {
  final byCategory = <Category, List<EmojiOption>>{};
  final all = [...UnicodeEmojis.allEmojis]
    ..sort((first, second) => first.sortOrder.compareTo(second.sortOrder));
  for (final emoji in all) {
    if (emoji.obsoletedBy != null) continue;
    byCategory
        .putIfAbsent(emoji.category, () => <EmojiOption>[])
        .add(EmojiOption(emoji.emoji, _keywordsOf(emoji)));
  }
  return [
    for (final category in Category.values)
      if (byCategory[category] case final options?)
        EmojiGroup(category.description, options),
  ];
}

/// The words that should find one Unicode emoji, deduplicated.
///
/// The official name, every `:short_name:` spelling and the subcategory all
/// go in, because they disagree usefully: "grinning face", "smiley" and
/// "face-smiling" are three ways the same emoji gets looked for. Punctuation
/// becomes spaces so a hyphenated subcategory still matches a typed word.
String _keywordsOf(Emoji emoji) {
  final words = <String>{};
  for (final source in [emoji.name, emoji.subcategory, ...emoji.shortNames]) {
    for (final word in source.toLowerCase().split(RegExp('[^a-z0-9]+'))) {
      if (word.isNotEmpty) words.add(word);
    }
  }
  return words.join(' ');
}

/// The shortlist: the symbols a shopping catalogue actually reaches for.
///
/// Kept as its own table beside the complete Unicode set rather than replaced
/// by it, because the editorial keywords here are the ones this catalogue
/// searches by — "sale", "shipping", "premium" — and Unicode carries none of
/// them. [offeredEmojiGroups] puts these first for that reason.
const emojiGroups = <EmojiGroup>[
  EmojiGroup('Shopping', [
    EmojiOption('🛍️', 'shopping bag buy store retail'),
    EmojiOption('🛒', 'cart trolley shopping buy basket'),
    EmojiOption('🏷️', 'tag label price sale'),
    EmojiOption('💰', 'money bag price cash deal'),
    EmojiOption('💳', 'card payment credit pay'),
    EmojiOption('🎁', 'gift present box surprise'),
    EmojiOption('🔥', 'fire hot trending popular deal'),
    EmojiOption('⭐', 'star favourite favorite rating best'),
    EmojiOption('✨', 'sparkles new shine featured special'),
    EmojiOption('💎', 'diamond gem premium luxury quality'),
    EmojiOption('📦', 'package box parcel shipping delivery'),
    EmojiOption('🚚', 'truck delivery shipping freight'),
    EmojiOption('⚡', 'lightning fast flash quick deal'),
    EmojiOption('🎯', 'target goal accurate picks'),
  ]),
  EmojiGroup('Home and living', [
    EmojiOption('🏠', 'home house living room'),
    EmojiOption('🛋️', 'sofa couch furniture living'),
    EmojiOption('🛏️', 'bed bedroom sleep furniture'),
    EmojiOption('🪑', 'chair seat furniture'),
    EmojiOption('🚿', 'shower bathroom bath'),
    EmojiOption('🧹', 'broom cleaning clean household'),
    EmojiOption('🧺', 'basket laundry storage'),
    EmojiOption('🕯️', 'candle decor light scent'),
    EmojiOption('🪴', 'plant pot garden green decor'),
    EmojiOption('🖼️', 'frame picture art decor wall'),
    EmojiOption('💡', 'light bulb lamp lighting idea'),
    EmojiOption('🔑', 'key lock security door'),
  ]),
  EmojiGroup('Kitchen and food', [
    EmojiOption('🍳', 'cooking pan kitchen fry food'),
    EmojiOption('🍽️', 'plate dining tableware dishes'),
    EmojiOption('☕', 'coffee cup drink mug tea'),
    EmojiOption('🍵', 'tea cup drink hot'),
    EmojiOption('🥤', 'drink cup bottle beverage'),
    EmojiOption('🧊', 'ice cold freezer fridge'),
    EmojiOption('🔪', 'knife kitchen cutting blade'),
    EmojiOption('🥘', 'pot food cooking dish meal'),
    EmojiOption('🧁', 'cupcake baking dessert sweet'),
    EmojiOption('🍯', 'honey jar food sweet'),
  ]),
  EmojiGroup('Technology', [
    EmojiOption('📱', 'phone mobile smartphone device'),
    EmojiOption('💻', 'laptop computer notebook device'),
    EmojiOption('🖥️', 'desktop computer monitor screen'),
    EmojiOption('⌨️', 'keyboard typing computer'),
    EmojiOption('🖱️', 'mouse computer pointer'),
    EmojiOption('🎧', 'headphones audio music sound'),
    EmojiOption('🔊', 'speaker sound audio volume'),
    EmojiOption('📷', 'camera photo photography'),
    EmojiOption('🎮', 'gaming game controller console'),
    EmojiOption('⌚', 'watch smartwatch wearable time'),
    EmojiOption('🔋', 'battery power charge energy'),
    EmojiOption('🔌', 'plug power cable charger'),
    EmojiOption('📺', 'television tv screen display'),
    EmojiOption('🛰️', 'satellite signal network'),
  ]),
  EmojiGroup('Fashion and beauty', [
    EmojiOption('👗', 'dress clothing fashion women'),
    EmojiOption('👕', 'shirt tshirt clothing top'),
    EmojiOption('👖', 'jeans trousers pants clothing'),
    EmojiOption('👟', 'shoes sneakers trainers footwear'),
    EmojiOption('👜', 'handbag purse bag accessory'),
    EmojiOption('🧢', 'cap hat headwear'),
    EmojiOption('🕶️', 'sunglasses glasses eyewear'),
    EmojiOption('💄', 'lipstick makeup cosmetics beauty'),
    EmojiOption('💅', 'nails manicure beauty polish'),
    EmojiOption('🧴', 'lotion skincare bottle cosmetics'),
    EmojiOption('🪞', 'mirror beauty reflection'),
    EmojiOption('💍', 'ring jewellery jewelry gem'),
    EmojiOption('⌛', 'hourglass time waiting'),
    EmojiOption('🧣', 'scarf winter clothing accessory'),
  ]),
  EmojiGroup('Sport and outdoors', [
    EmojiOption('⚽', 'football soccer sport ball'),
    EmojiOption('🏀', 'basketball sport ball'),
    EmojiOption('🏋️', 'gym fitness weights workout'),
    EmojiOption('🚴', 'cycling bike bicycle sport'),
    EmojiOption('🏕️', 'camping outdoors tent nature'),
    EmojiOption('🎣', 'fishing outdoors rod'),
    EmojiOption('🥾', 'boots hiking outdoors footwear'),
    EmojiOption('🏊', 'swimming pool water sport'),
    EmojiOption('🧘', 'yoga wellness fitness calm'),
    EmojiOption('🎒', 'backpack bag travel school'),
  ]),
  EmojiGroup('Kids, pets and hobbies', [
    EmojiOption('🧸', 'toy teddy bear kids children'),
    EmojiOption('🍼', 'baby bottle infant kids'),
    EmojiOption('🐶', 'dog pet puppy animal'),
    EmojiOption('🐱', 'cat pet kitten animal'),
    EmojiOption('🐟', 'fish aquarium pet'),
    EmojiOption('🎨', 'art paint craft hobby creative'),
    EmojiOption('🧵', 'thread sewing craft textile'),
    EmojiOption('🎵', 'music note audio song'),
    EmojiOption('📚', 'books reading study education'),
    EmojiOption('🧩', 'puzzle game toy hobby'),
  ]),
  EmojiGroup('Tools, car and workshop', [
    EmojiOption('🔧', 'wrench tool repair spanner'),
    EmojiOption('🔨', 'hammer tool build repair'),
    EmojiOption('🪛', 'screwdriver tool repair'),
    EmojiOption('🧰', 'toolbox tools repair kit'),
    EmojiOption('🚗', 'car vehicle auto automotive'),
    EmojiOption('🏍️', 'motorcycle bike vehicle'),
    EmojiOption('🛞', 'tyre tire wheel car'),
    EmojiOption('⛽', 'fuel petrol gas station car'),
    EmojiOption('🪚', 'saw tool woodwork workshop'),
    EmojiOption('📏', 'ruler measure tool'),
  ]),
  EmojiGroup('Health and office', [
    EmojiOption('🩺', 'health medical doctor care'),
    EmojiOption('💊', 'medicine pill health pharmacy'),
    EmojiOption('🧼', 'soap hygiene cleaning wash'),
    EmojiOption('😷', 'mask health protection'),
    EmojiOption('✏️', 'pencil write office stationery'),
    EmojiOption('📎', 'clip office stationery paper'),
    EmojiOption('📁', 'folder office files documents'),
    EmojiOption('🗓️', 'calendar date schedule planner'),
    EmojiOption('📈', 'chart growth analytics trending'),
    EmojiOption('🏢', 'office building business work'),
  ]),
  EmojiGroup('Marks and seasons', [
    EmojiOption('❤️', 'heart love favourite favorite'),
    EmojiOption('🌙', 'moon night ramadan crescent'),
    EmojiOption('🕌', 'mosque ramadan eid islamic'),
    EmojiOption('🌸', 'flower spring blossom season'),
    EmojiOption('☀️', 'sun summer hot season'),
    EmojiOption('❄️', 'snow winter cold season'),
    EmojiOption('🍂', 'autumn fall leaves season'),
    EmojiOption('🎉', 'party celebration festive event'),
    EmojiOption('🎊', 'confetti celebration party'),
    EmojiOption('🏆', 'trophy best winner award top'),
    EmojiOption('✅', 'check done approved verified'),
    EmojiOption('🌍', 'globe world international earth'),
    EmojiOption('🔷', 'shape diamond blue marker'),
    EmojiOption('◆', 'shape diamond marker plain'),
  ]),
];
