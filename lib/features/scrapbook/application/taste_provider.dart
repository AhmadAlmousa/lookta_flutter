import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../domain/taste.dart';

/// The reader's interests and what they have waved away.
final tasteProvider = AsyncNotifierProvider<TasteController, Taste>(
  TasteController.new,
);

/// Keeps the reader's taste in the phone's preferences.
class TasteController extends AsyncNotifier<Taste> {
  static const _key = 'reader.taste';

  /// How many passes are remembered before the oldest is forgiven.
  static const passedLimit = 60;

  @override
  Future<Taste> build() async {
    final stored = await ref.watch(appDatabaseProvider).readPreference(_key);
    if (stored == null) return const Taste();
    try {
      return Taste.fromJson(jsonDecode(stored) as Map<String, Object?>);
    } on Object {
      return const Taste();
    }
  }

  Future<void> _change(Taste Function(Taste taste) change) async {
    final next = change(await future);
    state = AsyncData(next);
    await ref
        .read(appDatabaseProvider)
        .writePreference(_key, jsonEncode(next.toJson()));
  }

  /// Adds an interest, or drops it.
  Future<void> toggleInterest(String id) => _change(
    (taste) => taste.copyWith(
      interests: taste.interests.contains(id)
          ? taste.interests.difference({id})
          : {...taste.interests, id},
    ),
  );

  /// Allows or stops personal ordering.
  Future<void> setPersonal({required bool on}) =>
      _change((taste) => taste.copyWith(personal: on));

  /// Remembers a pass, or takes it back.
  Future<void> setPassed(String productId, {required bool passed}) => _change(
    (taste) => taste.copyWith(
      passed: [
        if (passed) productId,
        for (final id in taste.passed)
          if (id != productId) id,
      ].take(passedLimit).toList(),
    ),
  );
}
