import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/features/curator/domain/curator_models.dart';

/// A model's answer must survive being turned into a specification, or not
/// become one.
///
/// A `product_specs` row is a published claim about what a shopper will
/// receive, and `save_product_draft` refuses a value outside a field's
/// canonical options with a bare `22023`. So the coercion here is deliberately
/// unforgiving: a near-miss is a different claim, not a typo to be fixed.
TemplateField field({
  String id = 'field-1',
  String key = 'driver_size',
  String type = 'text',
  List<String> options = const <String>[],
  Map<String, String> optionLabels = const <String, String>{},
}) => TemplateField.fromRow(<String, Object?>{
  'id': id,
  'field_key': key,
  'default_label': 'Driver size',
  'field_type': type,
  'canonical_options': options,
  'unit': 'mm',
  'is_required': false,
  'sort_order': 0,
  'template_field_translations': <Object?>[
    <String, Object?>{
      'language_code': 'ar',
      'label': 'مقاس السائق',
      'option_labels': optionLabels,
    },
  ],
}, languageCode: 'ar');

void main() {
  group('resolveSuggestedSpecs', () {
    test('keys answers by field identifier, not by the model\'s key', () {
      final result = resolveSuggestedSpecs(
        [field(id: 'f1', key: 'driver_size')],
        [
          <String, Object?>{'field_key': 'driver_size', 'value': '40'},
        ],
      );
      expect(result.values, {'f1': '40'});
      expect(result.unknown, 0);
    });

    test('matches a field key case-insensitively', () {
      final result = resolveSuggestedSpecs(
        [field(id: 'f1', key: 'driver_size')],
        [
          <String, Object?>{'field_key': 'Driver_Size', 'value': '40'},
        ],
      );
      expect(result.values, {'f1': '40'});
    });

    test('a number answer keeps its number and drops its unit', () {
      final result = resolveSuggestedSpecs(
        [field(id: 'f1', type: 'number')],
        [
          <String, Object?>{'field_key': 'driver_size', 'value': 40},
        ],
      );
      expect(result.values['f1'], 40);
    });

    test('a number that does not parse is dropped, not stored as text', () {
      final result = resolveSuggestedSpecs(
        [field(id: 'f1', type: 'number')],
        [
          <String, Object?>{'field_key': 'driver_size', 'value': 'about 40mm'},
        ],
      );
      expect(result.values, isEmpty);
      expect(result.unknown, 1);
    });

    test('a select answer must be one of the canonical options', () {
      final fields = [
        field(id: 'f1', type: 'single_select', options: ['wired', 'wireless']),
      ];
      expect(
        resolveSuggestedSpecs(fields, [
          <String, Object?>{'field_key': 'driver_size', 'value': 'Wireless'},
        ]).values,
        {'f1': 'wireless'},
      );
      // "bluetooth" is a reasonable-sounding answer and a different claim.
      final missed = resolveSuggestedSpecs(fields, [
        <String, Object?>{'field_key': 'driver_size', 'value': 'bluetooth'},
      ]);
      expect(missed.values, isEmpty);
      expect(missed.unknown, 1);
    });

    /// A model shown Arabic labels answers with them, and the column stores
    /// the canonical value either way.
    test('a translated option label resolves to its canonical value', () {
      final result = resolveSuggestedSpecs(
        [
          field(
            id: 'f1',
            type: 'single_select',
            options: ['wireless'],
            optionLabels: {'wireless': 'لاسلكي'},
          ),
        ],
        [
          <String, Object?>{'field_key': 'driver_size', 'value': 'لاسلكي'},
        ],
      );
      expect(result.values, {'f1': 'wireless'});
    });

    test(
      'a multi-select keeps the options it recognises and counts the rest',
      () {
        final result = resolveSuggestedSpecs(
          [
            field(id: 'f1', type: 'multi_select', options: ['usb_c', 'jack']),
          ],
          [
            <String, Object?>{
              'field_key': 'driver_size',
              'value': ['usb_c', 'lightning'],
            },
          ],
        );
        expect(result.values, {
          'f1': ['usb_c'],
        });
        expect(result.unknown, 0);
      },
    );

    test('a multi-select that recognises nothing is dropped entirely', () {
      final result = resolveSuggestedSpecs(
        [
          field(id: 'f1', type: 'multi_select', options: ['usb_c']),
        ],
        [
          <String, Object?>{
            'field_key': 'driver_size',
            'value': ['lightning'],
          },
        ],
      );
      expect(result.values, isEmpty);
      expect(result.unknown, 1);
    });

    test('a boolean accepts the words a model actually answers with', () {
      final fields = [field(id: 'f1', type: 'boolean')];
      for (final (answer, expected) in <(Object, bool)>[
        (true, true),
        ('yes', true),
        ('true', true),
        ('No', false),
      ]) {
        expect(
          resolveSuggestedSpecs(fields, [
            <String, Object?>{'field_key': 'driver_size', 'value': answer},
          ]).values['f1'],
          expected,
          reason: '$answer',
        );
      }
      // `false` is a real answer and must survive, not read as unanswered.
      expect(
        resolveSuggestedSpecs(fields, [
          <String, Object?>{'field_key': 'driver_size', 'value': false},
        ]).values,
        {'f1': false},
      );
    });

    test('a field this template does not declare is dropped', () {
      final result = resolveSuggestedSpecs(
        [field(id: 'f1', key: 'driver_size')],
        [
          <String, Object?>{'field_key': 'battery_life', 'value': '120h'},
        ],
      );
      expect(result.values, isEmpty);
      expect(result.unknown, 1);
    });

    test('an empty answer is not an answer', () {
      final result = resolveSuggestedSpecs(
        [field(id: 'f1')],
        [
          <String, Object?>{'field_key': 'driver_size', 'value': '   '},
        ],
      );
      expect(result.values, isEmpty);
      expect(result.unknown, 1);
    });

    test('a reply that is not a list yields nothing rather than throwing', () {
      for (final reply in <Object?>[null, 'specs', 42, <String, Object?>{}]) {
        final result = resolveSuggestedSpecs([field()], reply);
        expect(result.values, isEmpty);
        expect(result.unknown, 0);
      }
    });
  });

  /// The frozen import payload is where the seller's own attributes live, and
  /// the provider names every array after its singular element type.
  group('sourcePropertiesFrom', () {
    test('reads attributes out of the wrapped provider reply', () {
      final properties = sourcePropertiesFrom(<String, Object?>{
        'aliexpress_ds_product_get_response': <String, Object?>{
          'result': <String, Object?>{
            'ae_item_properties': <String, Object?>{
              'ae_item_property': <Object?>[
                <String, Object?>{
                  'attr_name': 'Brand Name',
                  'attr_value': 'UGREEN',
                },
                <String, Object?>{
                  'attr_name': 'Noise Reduction',
                  'attr_value': 48,
                },
                // Half a pair is not an attribute.
                <String, Object?>{'attr_name': 'Origin'},
              ],
            },
          },
        },
      });
      expect(properties.map((item) => '${item.name}=${item.value}'), [
        'Brand Name=UGREEN',
        'Noise Reduction=48',
      ]);
    });

    test('a product imported without a grant simply has none', () {
      expect(sourcePropertiesFrom(<String, Object?>{}), isEmpty);
      expect(sourcePropertiesFrom(null), isEmpty);
    });
  });
}
