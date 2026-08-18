# Fix: After an update, nothing tells the user what changed

> Follow the steps in order. Run every check. If anything in "STOP if"
> happens, stop and report instead of improvising.

- **Link**: https://flutterpro.design/details/md/in-app-changelog
- **Needs new dependency**: `package_info_plus` (read the running version) and `pub_semver` (compare versions when a user skips releases).

## Why

A user updates, opens the app, and everything looks the same. The bug they
reported and the feature they asked for both went unnoticed. Showing the
changes once, on the first open after an update, is how they find out — and how
someone who asked for something learns that it landed.

## Where

Nothing in the app tracks or shows a version. Verify before starting:

```
grep -rniE "changelog|whats_new|last_seen_version|release_notes" lib --include=*.dart
grep -rn "PackageInfo" lib --include=*.dart
```

Both should return nothing.

Three things this app already has, which the fix must use rather than
duplicate.

**A local key-value store.** Do **not** add `shared_preferences`; this app
persists device-local values in drift:

```dart
// lib/core/database/app_database.dart:7 — current
class AppPreferences extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column<Object>> get primaryKey => {key};
}
```

```dart
// lib/core/database/app_database.dart:107 — current
  /// Returns a persisted value for [key], when one exists.
  Future<String?> readPreference(String key) async {
    final row = await (select(
      appPreferences,
    )..where((row) => row.key.equals(key))).getSingleOrNull();
    return row?.value;
  }

  /// Stores a safe, device-local preference.
  Future<void> writePreference(String key, String value) {
    return into(appPreferences).insertOnConflictUpdate(
      AppPreferencesCompanion.insert(key: key, value: value),
    );
  }
```

The repository that owns those keys, and the naming convention for them:

```dart
// lib/app/settings/app_settings_repository.dart:13 — current
  static const _languageKey = 'settings.language';
  static const _themeKey = 'settings.theme';
  static const _themeColorSourceKey = 'settings.theme_color_source';
```

**A startup phase** that runs before the first frame:

```dart
// lib/app/app_startup.dart:13 — current
/// Restores safe local state before the main application shell is built.
final appStartupProvider = FutureProvider<void>((ref) async {
```

**Plain Riverpod providers.** There are zero `@riverpod` annotations in this
codebase; every provider is declared by hand, for example
`lib/core/database/app_database.dart:340` and
`lib/app/settings/app_settings_repository.dart:144`. Follow that.

The app is localized to English and Arabic through
`lib/l10n/app_en.arb` and `lib/l10n/app_ar.arb`.

## The fix

Add the dependencies:

```
flutter pub add package_info_plus pub_semver
```

### 1. The changelog itself

Create `lib/features/changelog/domain/changelog_entries.dart`:

```dart
/// What changed in each released version, per language code.
///
/// Keyed by the `version:` in `pubspec.yaml` without its build number. Add the
/// new version's entry in the same change that bumps that line, in both
/// languages — a version present here in only one language shows nothing to
/// speakers of the other.
const changelogEntries = <String, Map<String, List<String>>>{
  // Replace with the app's current version and its real changes before
  // shipping; an entry for a version users already have would show a
  // changelog they have no reason to read.
  '0.0.0': {'en': <String>[], 'ar': <String>[]},
};
```

The developer fills this in. Do not invent release notes.

Create `lib/features/changelog/domain/unseen_changes.dart`:

```dart
import 'package:pub_semver/pub_semver.dart';

import 'changelog_entries.dart';

/// Changes released after [lastSeen] and no later than [current].
///
/// Every version in between, not just the newest: a user who skips two
/// releases should still see what those two brought.
List<String> unseenChanges({
  required String lastSeen,
  required String current,
  required String languageCode,
}) {
  final seen = Version.parse(lastSeen);
  final now = Version.parse(current);
  final changes = <String>[];
  for (final entry in changelogEntries.entries) {
    final released = Version.parse(entry.key);
    if (released > seen && released <= now) {
      changes.addAll(entry.value[languageCode] ?? const <String>[]);
    }
  }
  return changes;
}
```

### 2. The repository

Create `lib/features/changelog/data/changelog_repository.dart`:

```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../../core/database/app_database.dart';
import '../domain/unseen_changes.dart';

/// Decides whether there is anything to tell the user about this version.
class ChangelogRepository {
  /// Creates a repository backed by [_database].
  const ChangelogRepository(this._database);

  static const _lastSeenKey = 'changelog.last_seen_version';

  final AppDatabase _database;

  /// Changes the user has not seen yet, or empty when there are none.
  ///
  /// Returns empty on a first install and marks the version seen: there is
  /// nothing to catch up on, and a changelog on first launch is noise.
  Future<List<String>> unseenFor(String languageCode) async {
    final current = (await PackageInfo.fromPlatform()).version;
    final lastSeen = await _database.readPreference(_lastSeenKey);

    if (lastSeen == null || lastSeen == current) {
      await _database.writePreference(_lastSeenKey, current);
      return const <String>[];
    }

    final changes = unseenChanges(
      lastSeen: lastSeen,
      current: current,
      languageCode: languageCode,
    );
    if (changes.isEmpty) {
      await _database.writePreference(_lastSeenKey, current);
    }
    return changes;
  }

  /// Records that the user has seen this version's changes.
  Future<void> markSeen() async {
    final current = (await PackageInfo.fromPlatform()).version;
    await _database.writePreference(_lastSeenKey, current);
  }
}

/// Access to the changelog state.
final changelogRepositoryProvider = Provider<ChangelogRepository>(
  (ref) => ChangelogRepository(ref.watch(appDatabaseProvider)),
);
```

`_lastSeenKey` follows the `area.name` shape the settings repository uses.

`PackageInfo.fromPlatform()` returns the version without the build number, so
`Version.parse` accepts it. If `pubspec.yaml`'s version ever gains a suffix
that `pub_semver` rejects, `unseenFor` must not throw at startup — wrap the
comparison in a `try`/`catch` that returns empty and log through `AppLogger`,
the way `lib/app/app_startup.dart` handles its own failures.

### 3. Showing it

Create the presentation under `lib/features/changelog/presentation/`: a modal
that lists the strings and calls `markSeen()` when it is dismissed. Build it
from the app's own vocabulary — `LooktaPage` spacing, `context.shapes`, a
`FilledButton` to dismiss — not a bare `AlertDialog`.

Show it once, after the first frame with the shell on screen, from
`LooktaApp`'s state — the same place `deviceNotificationsProvider` is kept
alive. It must run **after** `appStartupProvider` resolves, since that is what
restores the locale the changelog is written in.

Two localization keys are needed, in both `lib/l10n/app_en.arb` and
`lib/l10n/app_ar.arb`: a title (`"changelogTitle"`) and a dismiss label
(`"changelogDismiss"`).

## Steps

1. `flutter pub add package_info_plus pub_semver`, then `flutter pub get`.
2. Create the two domain files, then the repository.
3. Add `changelogTitle` and `changelogDismiss` to both ARB files and run
   `flutter gen-l10n`.
4. Build the modal and wire it into `LooktaApp` after startup resolves.
5. Fill `changelogEntries` with the app's current version and its real changes,
   in both languages. **Ask the developer for the copy; do not write release
   notes yourself.**
6. Run `dart format` on every new and changed file.
7. Add a unit test for `unseenChanges` covering: one version skipped, a
   language with no entry for a version, `lastSeen == current`, and a
   `lastSeen` newer than anything in the map. Put it under
   `test/features/changelog/`.
8. Verify by hand: write an older version into the preference
   (`changelog.last_seen_version`), restart, confirm the modal appears once
   and does not reappear on the next launch.

## Check it

- `dart analyze` exits clean.
- `grep -c "package_info_plus" pubspec.yaml` → `1`
- `grep -c "pub_semver" pubspec.yaml` → `1`
- `grep -c "shared_preferences" pubspec.yaml` → `0`
- `grep -c "changelog.last_seen_version" lib/features/changelog/data/changelog_repository.dart`
  → `1`
- `grep -c "changelogTitle" lib/l10n/app_ar.arb` → `1`
- `grep -c "changelogRepositoryProvider" lib/app/lookta_app.dart` → `1`
- `flutter test` passes, including the new `unseenChanges` test.

## Don't touch

- `shared_preferences`. This app stores device-local values in the drift
  `AppPreferences` table; adding a second store would split the state.
- `lib/app/settings/app_settings_repository.dart`. The changelog key is its
  own concern and belongs with the changelog code, not among the user's
  settings.
- `appStartupProvider`. The changelog is not startup restoration and must not
  be able to delay or fail the first frame.
- `pubspec.yaml`'s `version:` line. The feature reads it; bumping it is a
  release decision.
- The `@riverpod` code generator. This codebase declares providers by hand and
  has no generated provider files.
- No other new dependencies.

## STOP if

- Either package fails to resolve against the Dart SDK constraint (`^3.12.2`).
- `PackageInfo.fromPlatform().version` returns something `Version.parse`
  rejects.
- You reach step 5 without release-note copy from the developer. Ship the
  machinery with an empty `changelogEntries` and say so — an invented changelog
  is worse than none.
- A check fails twice.

## When you're done

The app can now show, once after each update, a list of what changed — in the
user's language, covering every version they skipped, and never on a first
install. Tell the developer that `changelogEntries` in
`lib/features/changelog/domain/changelog_entries.dart` needs real copy for the
current version, in both English and Arabic, and that it should be updated in
the same change that bumps `pubspec.yaml`'s version.
