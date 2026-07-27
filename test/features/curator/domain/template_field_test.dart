import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/features/curator/domain/curator_models.dart';

Map<String, Object?> fieldRow({
  String id = 'field-1',
  String type = 'text',
  bool required = false,
  Object? options,
  Object? translations,
}) => <String, Object?>{
  'id': id,
  'field_key': 'driver_size',
  'default_label': 'Driver size',
  'default_placeholder': 'e.g. 40',
  'field_type': type,
  'canonical_options': options ?? const <Object?>[],
  'unit': 'mm',
  'is_required': required,
  'sort_order': 0,
  'template_field_translations': translations,
};

void main() {
  group('TemplateField.fromRow', () {
    test('prefers the translation for the interface language', () {
      final field = TemplateField.fromRow(
        fieldRow(
          type: 'single_select',
          options: const <Object?>['wired', 'wireless'],
          translations: const <Object?>[
            <String, Object?>{
              'language_code': 'en',
              'label': 'English label',
              'option_labels': <String, Object?>{'wired': 'Wired'},
            },
            <String, Object?>{
              'language_code': 'ar',
              'label': 'حجم المشغّل',
              'placeholder': 'مثال ٤٠',
              'option_labels': <String, Object?>{'wired': 'سلكي'},
            },
          ],
        ),
        languageCode: 'ar',
      );

      expect(field.label, 'حجم المشغّل');
      expect(field.placeholder, 'مثال ٤٠');
      expect(field.type, TemplateFieldType.singleSelect);
      expect(field.options, <String>['wired', 'wireless']);
      expect(field.optionLabel('wired'), 'سلكي');
      // An untranslated option still shows, as its canonical value.
      expect(field.optionLabel('wireless'), 'wireless');
    });

    test('falls back to the default label when untranslated', () {
      final field = TemplateField.fromRow(
        fieldRow(translations: const <Object?>[]),
        languageCode: 'ar',
      );

      expect(field.label, 'Driver size');
      expect(field.placeholder, 'e.g. 40');
      expect(field.unit, 'mm');
    });

    test('tolerates a field type this build does not know', () {
      final field = TemplateField.fromRow(
        fieldRow(type: 'colour_swatch'),
        languageCode: 'ar',
      );

      expect(field.type, TemplateFieldType.unknown);
    });
  });

  group('isUsableSpecValue', () {
    test('treats blank text and an empty selection as unanswered', () {
      expect(isUsableSpecValue(null), isFalse);
      expect(isUsableSpecValue(''), isFalse);
      expect(isUsableSpecValue('   '), isFalse);
      expect(isUsableSpecValue(const <String>[]), isFalse);
    });

    test('keeps false and zero, which are real answers', () {
      expect(isUsableSpecValue(false), isTrue);
      expect(isUsableSpecValue(0), isTrue);
      expect(isUsableSpecValue('40'), isTrue);
      expect(isUsableSpecValue(const <String>['wired']), isTrue);
    });
  });

  group('missingRequiredSpecs', () {
    final fields = <TemplateField>[
      TemplateField.fromRow(
        fieldRow(id: 'a', required: true),
        languageCode: 'ar',
      ),
      TemplateField.fromRow(
        fieldRow(id: 'b', type: 'boolean', required: true),
        languageCode: 'ar',
      ),
      TemplateField.fromRow(fieldRow(id: 'c'), languageCode: 'ar'),
    ];

    test('reports only unanswered required fields', () {
      final missing = missingRequiredSpecs(fields, <String, Object?>{
        'a': '  ',
        'c': 'optional answer',
      });

      expect(missing.map((field) => field.id), <String>['a', 'b']);
    });

    test('is satisfied by a false answer to a required boolean', () {
      final missing = missingRequiredSpecs(fields, <String, Object?>{
        'a': '40',
        'b': false,
      });

      expect(missing, isEmpty);
    });
  });
}
