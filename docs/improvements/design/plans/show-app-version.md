# Fix: There is nowhere in the app to see which version you are running

> Follow the steps in order. Run every check. If anything in "STOP if"
> happens, stop and report instead of improvising.

- **Link**: https://flutterpro.design/details/md/show-app-version
- **Needs new dependency**: `package_info_plus` — the only way to read the version and build number at runtime.

## Why

When someone reports a problem, the first question is which build they are on,
and this app has no way to answer it. Neither does QA while testing, and
neither do you when a fix is supposed to have shipped.

## Where

Nothing reads or shows a version. Verify before starting:

```
grep -rn "PackageInfo\|package_info_plus\|buildNumber" lib --include=*.dart
grep -n "package_info_plus" pubspec.yaml
```

Both should return nothing.

Account settings is the natural home — it is the app's settings page, reached
from Profile, and it currently ends with the close-account section:

```dart
// lib/features/account/presentation/account_settings_page.dart:25 — current
    return Scaffold(
      appBar: AppBar(
        leading: const WorkspaceBackButton(fallback: '/profile'),
        title: Text(context.l10n.accountSettings),
      ),
      body: SingleChildScrollView(
        child: LooktaPage(
          maxWidth: 640,
          child: profile == null
              ? const Center(child: CircularProgressIndicator())
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _DisplayNameSection(initialName: profile.displayName),
                    const SizedBox(height: 32),
                    const _PasswordSection(),
                    const SizedBox(height: 32),
                    const _CloseAccountSection(),
                  ],
                ),
        ),
      ),
    );
```

There is no `shorebird.yaml` in this project and no `shorebird` entry in
`pubspec.yaml`, so the article's patch-number half does not apply. Do not add
`shorebird_code_push`.

## The fix

Add the dependency:

```
flutter pub add package_info_plus
```

### New file

Create `lib/shared/widgets/lookta_version_label.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// Quiet line naming the running build.
///
/// Shows the version and the build number, because the version alone does not
/// identify which build a report came from. Renders nothing until the platform
/// answers, so it never flashes a partial label.
class LooktaVersionLabel extends StatefulWidget {
  /// Creates the version line.
  const LooktaVersionLabel({super.key});

  @override
  State<LooktaVersionLabel> createState() => _LooktaVersionLabelState();
}

class _LooktaVersionLabelState extends State<LooktaVersionLabel> {
  String? _label;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    final info = await PackageInfo.fromPlatform();
    if (!mounted) {
      return;
    }
    setState(() => _label = '${info.version} (${info.buildNumber})');
  }

  @override
  Widget build(BuildContext context) {
    final label = _label;
    if (label == null) {
      return const SizedBox.shrink();
    }
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      label: '${context.l10n.appVersion} $label',
      child: ExcludeSemantics(
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: scheme.onSurfaceVariant,
            // A version is read digit by digit and sits under other text, so
            // equal-width digits keep it steady and legible.
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ),
    );
  }
}
```

Imports needed at the top of that file, in order:

```dart
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../l10n/l10n.dart';
```

`dart:async` for `unawaited`, and `l10n.dart` for the `context.l10n` extension.
`FontFeature` needs no import; `material.dart` supplies it, as it does at
`lib/shared/widgets/lookta_content_widgets.dart:132`.

The article keeps the label dim and small — `bodySmall` on
`onSurfaceVariant` is this app's equivalent of its `Colors.grey.shade500`. Do
not hardcode a grey.

### Placing it

```dart
// target — lib/features/account/presentation/account_settings_page.dart:36
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _DisplayNameSection(initialName: profile.displayName),
                    const SizedBox(height: 32),
                    const _PasswordSection(),
                    const SizedBox(height: 32),
                    const _CloseAccountSection(),
                    const SizedBox(height: 32),
                    const LooktaVersionLabel(),
                  ],
                ),
```

with the import:

```dart
import '../../../shared/widgets/lookta_version_label.dart';
```

## Steps

1. `flutter pub add package_info_plus`, then `flutter pub get`.
2. Add one localization key for the spoken label. In `lib/l10n/app_en.arb`:
   `"appVersion": "App version"`. In `lib/l10n/app_ar.arb`: the same key with
   the Arabic wording. Then run `flutter gen-l10n`.
3. Create `lib/shared/widgets/lookta_version_label.dart` with the file above.
4. Add the two lines and the import to
   `lib/features/account/presentation/account_settings_page.dart`.
5. Run `dart format` on the changed Dart files.
6. Run the app, open Profile → Account settings, scroll to the bottom, and
   confirm the version and build number appear and match `pubspec.yaml`'s
   `version:` line.

## Check it

- `dart analyze` exits clean.
- `grep -c "package_info_plus" pubspec.yaml` → `1`
- `grep -c "class LooktaVersionLabel" lib/shared/widgets/lookta_version_label.dart`
  → `1`
- `grep -c "buildNumber" lib/shared/widgets/lookta_version_label.dart` → `1`
- `grep -c "LooktaVersionLabel" lib/features/account/presentation/account_settings_page.dart`
  → `2` (import plus use).
- `grep -c "appVersion" lib/l10n/app_ar.arb` → `1`
- `grep -c "shorebird" pubspec.yaml` → `0`
- `flutter test` passes.

## Don't touch

- `lib/features/account/presentation/profile_page.dart`. Account settings is
  the settings page; Profile is the account overview that links to it.
- The three existing sections in `account_settings_page.dart`. The label is
  appended after them, nothing is reordered.
- `pubspec.yaml`'s `version:` line. The label reads it; it does not set it.
- No other new dependencies — in particular no Shorebird packages, since this
  project does not use Shorebird.

## STOP if

- `grep -rn "PackageInfo" lib --include=*.dart` returns anything before you
  start.
- `flutter pub add package_info_plus` fails to resolve against the project's
  Dart SDK constraint (`^3.12.2`).
- `account_settings_page.dart` does not match the excerpt in "Where".
- `flutter gen-l10n` reports `appVersion` missing from `app_ar.arb`.
- A check fails twice.

## When you're done

Profile → Account settings now ends with a quiet line naming the version and
build number, so a bug report can say which build it came from. Open that
screen and scroll to the bottom.
