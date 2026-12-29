import 'package:lookta_ui/lookta_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../discovery.dart';
import '../model.dart';

/// Opens the filters, and returns the chosen ones or null if dismissed.
Future<Filters?> openFilterSheet(
  BuildContext context, {
  required Filters filters,
  required String query,
}) => showPaperSheet<Filters>(
  context,
  title: context.say('ضيّق الاختيار', 'Narrow it down'),
  builder: (context) => _FilterForm(filters: filters, query: query),
);

class _FilterForm extends StatefulWidget {
  const _FilterForm({required this.filters, required this.query});

  final Filters filters;
  final String query;

  @override
  State<_FilterForm> createState() => _FilterFormState();
}

class _FilterFormState extends State<_FilterForm> {
  late Filters _filters = widget.filters;

  void _set(Filters filters) => setState(() => _filters = filters);

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final app = context.app;
    final count = searchFinds(widget.query, _filters).length;
    Widget head(String text) => Padding(
      padding: const EdgeInsets.only(top: Gap.md, bottom: Gap.xs),
      child: Text(text, style: type.label.tint(context.palette.quiet)),
    );
    LooktaPrice amount(double riyals) => LooktaPrice(
      (riyals * AppState.rates[app.currency]!).roundToDouble(),
      app.currency,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        head(context.say('يهمّني', 'I’m interested in')),
        Wrap(
          spacing: Gap.xs,
          children: [
            for (final interest in Interest.values)
              IntrinsicWidth(
                child: ChoiceTile(
                  label: context.tr(interest.title),
                  selected: _filters.interests.contains(interest),
                  onTap: () => _set(
                    _filters.copyWith(
                      interests: _filters.interests.contains(interest)
                          ? _filters.interests.difference({interest})
                          : _filters.interests.union({interest}),
                    ),
                  ),
                ),
              ),
          ],
        ),
        head(context.say('السعر', 'Price')),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            FindPrice(amount(_filters.minPrice), style: type.title),
            Row(
              children: [
                FindPrice(amount(_filters.maxPrice), style: type.title),
                if (_filters.maxPrice >= Filters.priceCeiling)
                  Text(
                    context.say(' وأكثر', ' and up'),
                    style: type.label.tint(context.palette.quiet),
                  ),
              ],
            ),
          ],
        ),
        RangeChoice(
          start: _filters.minPrice,
          end: _filters.maxPrice,
          max: Filters.priceCeiling,
          startLabel: context.say('أقل سعر', 'Lowest price'),
          endLabel: context.say('أعلى سعر', 'Highest price'),
          onChanged: (start, end) =>
              _set(_filters.copyWith(minPrice: start, maxPrice: end)),
        ),
        head(context.say('الترتيب', 'Order')),
        TabChoice(
          options: SortBy.values,
          value: _filters.sort,
          labelOf: (sort) => context.tr(sort.words),
          onChanged: (sort) => _set(_filters.copyWith(sort: sort)),
        ),
        const SizedBox(height: Gap.lg),
        InkButton(
          label: count == 0
              ? context.say(
                  'ما فيه شيء بهالمواصفات',
                  'Nothing fits all of that',
                )
              : context.say(
                  'شوف ${findCount(context, count)}',
                  'Show ${findCount(context, count)}',
                ),
          onTap: count == 0 ? null : () => Navigator.of(context).pop(_filters),
        ),
        const SizedBox(height: Gap.xs),
        Center(
          child: TextAction(
            label: context.say('امسح الكل', 'Clear all'),
            onTap: () => _set(Filters(sort: _filters.sort)),
          ),
        ),
      ],
    );
  }
}

/// "3 finds", with Arabic's own plurals.
String findCount(BuildContext context, int count) => context.arabic
    ? switch (count) {
        1 => 'لقطة وحدة',
        2 => 'لقطتين',
        >= 3 && <= 10 => '$count لقطات',
        _ => '$count لقطة',
      }
    : count == 1
    ? '1 find'
    : '$count finds';
