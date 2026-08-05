@TestOn('vm')
library;

import 'dart:convert';
import 'dart:io';

import 'package:checks/checks.dart';
import 'package:flutter_test/flutter_test.dart';

/// Validates the language-neutral contracts themselves, rather than the Dart
/// models over them.
///
/// Phase 0's rule is that `contracts/schemas` stays the source of truth shared
/// by Flutter, the Edge Functions, and the web application. A model that stops
/// matching its schema fails in its own test; nothing until now checked that a
/// *schema* stayed well formed. Copying a schema and forgetting to change its
/// `$id` is the failure this catches, because the identifier is what a
/// consumer resolves and nothing else in the repository reads it.
void main() {
  group('transport contracts', () {
    final schemas = _schemaFiles();

    test('the contract directory is present and not empty', () {
      check(
        because: 'contracts/schemas is the source of truth for phase 0',
        schemas,
      ).isNotEmpty();
    });

    for (final schema in schemas) {
      final name = schema.uri.pathSegments.last;

      group(name, () {
        late final Map<String, Object?> document;

        setUpAll(() {
          final decoded = jsonDecode(schema.readAsStringSync());
          document = (decoded as Map).cast<String, Object?>();
        });

        test('declares the vocabulary every other contract uses', () {
          check(document['\$schema']).equals(_vocabulary);
        });

        test('carries an identifier matching its file name', () {
          check(document['\$id']).equals('$_identifierPrefix$name');
        });

        test('carries a non-empty title', () {
          check(document['title']).isA<String>().isNotEmpty();
        });
      });
    }
  });
}

/// JSON Schema dialect every contract in this repository is written against.
const _vocabulary = 'https://json-schema.org/draft/2020-12/schema';

/// Namespace each contract's `$id` is published under.
const _identifierPrefix = 'https://lookta.dev/contracts/';

/// Lists the contract documents in a stable order.
///
/// Tests run from the package root, so the relative path is the same for
/// `flutter test` and for a single-file run from an editor.
List<File> _schemaFiles() {
  final directory = Directory('contracts/schemas');
  if (!directory.existsSync()) {
    return const <File>[];
  }
  final files = directory
      .listSync()
      .whereType<File>()
      .where((file) => file.path.endsWith('.schema.json'))
      .toList();
  files.sort((first, second) => first.path.compareTo(second.path));
  return files;
}
