import 'package:lookta_ui/lookta_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../model.dart';
import '../widgets/find_layouts.dart';

/// What the reader likes, and how they like to read.
class YouScreen extends StatelessWidget {
  /// Creates the screen.
  const YouScreen({required this.scroll, super.key});

  /// Shared with the shell, which can return it to the top.
  final ScrollController scroll;

  static const _currencies = {
    'SAR': (ar: 'ريال سعودي', en: 'Saudi riyal'),
    'AED': (ar: 'درهم إماراتي', en: 'UAE dirham'),
    'QAR': (ar: 'ريال قطري', en: 'Qatari riyal'),
    'BHD': (ar: 'دينار بحريني', en: 'Bahraini dinar'),
    'OMR': (ar: 'ريال عماني', en: 'Omani rial'),
    'USD': (ar: 'دولار أمريكي', en: 'US dollar'),
  };

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final type = context.type;
    final quiet = context.palette.quiet;
    final margin = Gap.margin(context);
    Widget group(String title, List<Widget> rows) => Padding(
      padding: const EdgeInsets.only(top: Gap.xxl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(header: true, child: Text(title, style: type.title)),
          const SizedBox(height: Gap.xs),
          for (final (index, row) in rows.indexed) ...[
            // A row of tabs already ends in a rule.
            if (index == 0 || rows[index - 1] is! _Choice) const Hairline(),
            row,
          ],
        ],
      ),
    );
    return SafeArea(
      bottom: false,
      child: CustomScrollView(
        controller: scroll,
        slivers: [
          SliverPadding(
            padding: EdgeInsets.fromLTRB(margin, Gap.lg, margin, 0),
            sliver: SliverList.list(
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    context.say('وش يهمّك؟', 'What are you into?'),
                    style: type.cover,
                  ),
                ),
                const SizedBox(height: Gap.sm),
                Text(
                  context.say(
                    'اضغط على اللي يعجبك. يغيّر «على ذوقك» و«فاجئني» بس، '
                        'والعدد واحد للكل.',
                    'Tap what you like. It changes “For you” and Surprise Me. '
                        'The issue is the same for everyone.',
                  ),
                  style: type.label.tint(quiet),
                ),
                const SizedBox(height: Gap.lg),
                const _InterestWords(),
                group(context.say('القراءة', 'Reading'), [
                  _Choice(
                    context.say('اللغة', 'Language'),
                    TabChoice(
                      options: const ['ar', 'en'],
                      value: app.language,
                      labelOf: (code) => code == 'ar' ? 'العربية' : 'English',
                      onChanged: (code) =>
                          app.update(() => app.language = code),
                    ),
                  ),
                  _Choice(
                    context.say('المظهر', 'Appearance'),
                    TabChoice(
                      options: const [
                        ThemeMode.light,
                        ThemeMode.dark,
                        ThemeMode.system,
                      ],
                      value: app.themeMode,
                      labelOf: (mode) => switch (mode) {
                        ThemeMode.light => context.say('نهار', 'Day'),
                        ThemeMode.dark => context.say('ليل', 'Night'),
                        ThemeMode.system => context.say('الجوال', 'Phone'),
                      },
                      onChanged: (mode) =>
                          app.update(() => app.themeMode = mode),
                    ),
                  ),
                  SettingRow(
                    label: context.say('العملة', 'Currency'),
                    value: context.tr(_currencies[app.currency]!),
                    onTap: () => _chooseCurrency(context),
                  ),
                ]),
                group(context.say('هدوء', 'Quiet'), [
                  ToggleRow(
                    label: context.say('غلاف اليوم', 'Daily cover'),
                    note: context.say(
                      'إشعار واحد في اليوم كحد أقصى',
                      'One notification a day at most',
                    ),
                    value: app.dailyCover,
                    onChanged: (on) => app.update(() => app.dailyCover = on),
                  ),
                  ToggleRow(
                    label: context.say(
                      'رتّب «على ذوقك» لي',
                      'Order “For you” for me',
                    ),
                    note: context.say(
                      'يصير على جوالك، وما يطلع منه',
                      'Happens on your phone and stays there',
                    ),
                    value: app.personal,
                    onChanged: (on) => app.update(() => app.personal = on),
                  ),
                ]),
                group(context.say('النسخة التجريبية', 'Prototype'), [
                  _Choice(
                    context.say(
                      'العدد اللي على الجوال',
                      'The issue on this phone',
                    ),
                    TabChoice(
                      options: EditionAge.values,
                      value: app.edition,
                      labelOf: (age) => context.tr(age.words),
                      onChanged: (age) => app.update(() => app.edition = age),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: Gap.md),
                    child: Text(
                      context.say(
                        'كل الأسعار والتقييمات والأسماء هنا وهمية. '
                            'الصور من Unsplash.',
                        'Every price, rating and name here is invented. '
                            'Photographs are from Unsplash.',
                      ),
                      style: type.caption.tint(quiet),
                    ),
                  ),
                ]),
              ],
            ),
          ),
          const SliverGap(Gap.section),
        ],
      ),
    );
  }

  void _chooseCurrency(BuildContext context) => showPaperSheet<void>(
    context,
    title: context.say('العملة', 'Currency'),
    builder: (context) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final MapEntry(:key, :value) in _currencies.entries) ...[
          const Hairline(),
          Pressable(
            selected: key == context.app.currency,
            onTap: () {
              LooktaHaptics.chosen();
              context.appOnce.update(() => context.appOnce.currency = key);
              Navigator.of(context).pop();
            },
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 56),
              child: Row(
                children: [
                  Expanded(
                    child: Text(context.tr(value), style: context.type.body),
                  ),
                  if (key == context.app.currency)
                    const LooktaIcon(LooktaGlyph.check, size: 20),
                ],
              ),
            ),
          ),
        ],
      ],
    ),
  );
}

/// Interests set as large words. Chosen ones turn to ink and gain a tick.
class _InterestWords extends StatelessWidget {
  const _InterestWords();

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final palette = context.palette;
    return Wrap(
      spacing: Gap.lg,
      children: [
        for (final interest in Interest.values)
          Pressable(
            selected: app.interests.contains(interest),
            pressedScale: 0.96,
            onTap: () {
              LooktaHaptics.chosen();
              app.update(
                () => app.interests.contains(interest)
                    ? app.interests.remove(interest)
                    : app.interests.add(interest),
              );
            },
            child: SpringBuilder(
              value: app.interests.contains(interest) ? 1 : 0,
              spring: LooktaSprings.select,
              builder: (context, t, _) {
                final on = t.clamp(0.0, 1.0);
                return ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 52),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Text(
                          context.tr(interest.title),
                          style: context.type.headline.copyWith(
                            color: Color.lerp(palette.edge, palette.ink, on),
                          ),
                        ),
                      ),
                      ClipRect(
                        child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          widthFactor: on,
                          child: Padding(
                            padding: const EdgeInsetsDirectional.only(
                              start: Gap.xs,
                            ),
                            child: LooktaIcon(
                              LooktaGlyph.check,
                              size: 20,
                              color: palette.ink,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}

/// A setting whose choices are all in view.
class _Choice extends StatelessWidget {
  const _Choice(this.label, this.control);

  final String label;
  final Widget control;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: Gap.md),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(label, style: context.type.body),
        control,
      ],
    ),
  );
}
