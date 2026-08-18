# Fix: A widget that fails to build leaves an empty grey box on screen

> Follow the steps in order. Run every check. If anything in "STOP if"
> happens, stop and report instead of improvising.

- **Link**: https://flutterpro.design/details/md/friendly-error-view
- **Needs new dependency**: none

## Why

When any widget throws during build, Flutter replaces it with a red banner in
debug and a blank grey box in release. A user hitting that in the shipped app
sees nothing that explains itself and nothing to do next. A themed
"Something went wrong" in the app's own colors, with a hidden long-press that
copies the real exception, turns a dead box into something the user can read
and you can debug.

## Where

Nothing sets `ErrorWidget.builder`. Verify before starting:

```
grep -rn "ErrorWidget" lib --include=*.dart    # expect: no output
```

`main()` installs the uncaught-failure handlers but not the error widget:

```dart
// lib/main.dart:17 — current
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Installed before anything else can fail: a failure during service
  // initialization is exactly the kind this build has never been able to see.
  installUncaughtFailureHandlers();

  const config = AppConfig.fromEnvironment();
  final tracer = await _initializeOptionalServices(config);

  runApp(
```

## The fix

Two parts: a new widget file, and one line in `main()`.

### Constraints specific to this codebase

- **No dot shorthands.** The article writes `mainAxisSize: .min` and
  `blendMode: .dstIn`. This codebase uses no dot shorthands anywhere; write
  every enum value out in full (`MainAxisSize.min`, `MainAxisAlignment.center`).
- **The view can render outside `Localizations`.** `ErrorWidget.builder` is
  invoked wherever the failure happened, which may be above the app's
  `Localizations` widget. `AppLocalizations.of(context)` asserts when absent
  (`l10n.yaml` sets `nullable-getter: false`), so this file must look the
  bundle up nullably and fall back to English. That is the one place in the app
  where a hardcoded English string is correct.
- **`Theme.of(context)` is safe** even with no `Theme` ancestor; it falls back
  to a default `ThemeData`.
- 80-column lines, single quotes, `///` on public APIs, per `CLAUDE.md`.

### New file

Create `lib/shared/widgets/lookta_error_view.dart`:

```dart
import 'dart:async';

import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../l10n/generated/app_localizations.dart';

/// Friendly replacement for Flutter's red error screen and release grey box.
///
/// Installed through [ErrorWidget.builder]. Release builds show no technical
/// detail; debug builds add the exception and stack trace. A long press
/// anywhere copies both to the clipboard, which is the only way to recover
/// them from a release build.
///
/// The view adapts to the space the broken widget occupied: a full layout
/// where there is room, an icon-only badge inside a small slot.
class LooktaErrorView extends StatefulWidget {
  /// Creates the replacement view for [details].
  const LooktaErrorView({required this.details, super.key});

  /// What Flutter caught.
  final FlutterErrorDetails details;

  @override
  State<LooktaErrorView> createState() => _LooktaErrorViewState();
}

class _LooktaErrorViewState extends State<LooktaErrorView> {
  Timer? _timer;
  bool _copied = false;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _copy() async {
    await HapticFeedback.mediumImpact();
    await Clipboard.setData(
      ClipboardData(
        text: '${widget.details.exceptionAsString()}\n\n'
            '${widget.details.stack}',
      ),
    );
    if (!mounted) {
      return;
    }
    setState(() => _copied = true);
    _timer?.cancel();
    _timer = Timer(const Duration(milliseconds: 2600), () {
      if (mounted) {
        setState(() => _copied = false);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final strings = _ErrorStrings.of(context);
    // The view can land anywhere in the tree, including where no Material or
    // Directionality ancestor exists, so it supplies its own. The transparent
    // Material also prevents the yellow "missing Material" underlines.
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Material(
        type: MaterialType.transparency,
        child: Semantics(
          container: true,
          label: '${strings.title} ${strings.body}',
          child: ExcludeSemantics(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onLongPress: _copy,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final roomy =
                      constraints.maxHeight.isFinite &&
                      constraints.maxHeight >= 320 &&
                      constraints.maxWidth.isFinite &&
                      constraints.maxWidth >= 300;
                  // Only fill bounded axes; under unbounded constraints
                  // (lists, FittedBox) the view sizes to its content.
                  return Container(
                    width: constraints.hasBoundedWidth
                        ? constraints.maxWidth
                        : null,
                    height: constraints.hasBoundedHeight
                        ? constraints.maxHeight
                        : null,
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(roomy ? 0 : 28),
                    ),
                    child: roomy
                        ? _FullView(
                            details: widget.details,
                            strings: strings,
                            copied: _copied,
                          )
                        : _CompactView(
                            details: widget.details,
                            copied: _copied,
                          ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The two sentences the view shows, in the app's language when one is
/// reachable and in English when the failure happened above [Localizations].
class _ErrorStrings {
  const _ErrorStrings({required this.title, required this.body});

  factory _ErrorStrings.of(BuildContext context) {
    final l10n = Localizations.of<AppLocalizations>(
      context,
      AppLocalizations,
    );
    if (l10n == null) {
      return const _ErrorStrings(
        title: 'Something went wrong',
        body: 'Restarting the app should fix it.',
      );
    }
    return _ErrorStrings(
      title: l10n.errorViewTitle,
      body: l10n.errorViewBody,
    );
  }

  final String title;
  final String body;
}

class _FullView extends StatelessWidget {
  const _FullView({
    required this.details,
    required this.strings,
    required this.copied,
  });

  final FlutterErrorDetails details;
  final _ErrorStrings strings;
  final bool copied;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final padding = MediaQuery.maybePaddingOf(context) ?? EdgeInsets.zero;
    // Centred while the content fits, scrollable once it does not: the sliver
    // forces the child to at least viewport height, and the centred column
    // grows past it when a debug stack trace is long.
    return CustomScrollView(
      slivers: [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Padding(
            // Clears the status bar and the gesture bar; the view has no
            // Scaffold or SafeArea above it, and possibly no MediaQuery.
            padding: EdgeInsets.fromLTRB(
              32,
              padding.top + 32,
              32,
              padding.bottom + 32,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _Badge(size: 104, copied: copied),
                const SizedBox(height: 24),
                Text(
                  strings.title,
                  textAlign: TextAlign.center,
                  style: textTheme.titleLarge?.copyWith(
                    color: scheme.onPrimaryContainer,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  strings.body,
                  textAlign: TextAlign.center,
                  style: textTheme.bodyMedium?.copyWith(
                    color: scheme.onPrimaryContainer.withValues(alpha: 0.75),
                  ),
                ),
                if (kDebugMode) ...[
                  const SizedBox(height: 32),
                  _DebugText(
                    '${details.exceptionAsString()}\n\n${details.stack}',
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _CompactView extends StatelessWidget {
  const _CompactView({required this.details, required this.copied});

  final FlutterErrorDetails details;
  final bool copied;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _Badge(size: 48, copied: copied),
              if (kDebugMode) ...[
                const SizedBox(height: 8),
                SizedBox(
                  width: 240,
                  child: _DebugText(
                    details.exceptionAsString(),
                    maxLines: 2,
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Swaps its exclamation for a check after the hidden long-press copy, so
/// nothing advertises the gesture to ordinary users.
class _Badge extends StatelessWidget {
  const _Badge({required this.size, required this.copied});

  final double size;
  final bool copied;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: size,
      height: size,
      decoration: ShapeDecoration(
        color: scheme.primary,
        // A soft flower from the SDK's StarBorder, so this file needs no
        // shape package.
        shape: const StarBorder(
          points: 12,
          innerRadiusRatio: 0.8,
          pointRounding: 0.7,
          valleyRounding: 0.3,
        ),
      ),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 200),
        child: Icon(
          copied ? Icons.check_rounded : Icons.priority_high_rounded,
          key: ValueKey<bool>(copied),
          color: scheme.onPrimary,
          size: size * 0.4,
        ),
      ),
    );
  }
}

/// Exception text, shown in debug builds only.
class _DebugText extends StatelessWidget {
  const _DebugText(this.text, {this.maxLines, this.textAlign});

  final String text;
  final int? maxLines;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      maxLines: maxLines,
      textAlign: textAlign,
      overflow: maxLines == null ? TextOverflow.fade : TextOverflow.ellipsis,
      style: TextStyle(
        fontFamily: 'monospace',
        fontFamilyFallback: const ['Menlo', 'Courier'],
        fontSize: 12,
        color: Theme.of(
          context,
        ).colorScheme.onPrimaryContainer.withValues(alpha: 0.6),
      ),
    );
  }
}
```

### Install it

```dart
// target — lib/main.dart, inside main(), after the uncaught handlers
  installUncaughtFailureHandlers();

  // A widget that throws during build is replaced by Flutter's grey box in
  // release, which tells the user nothing. This shows the app's own view and
  // keeps the exception recoverable through a long press.
  ErrorWidget.builder = (details) => LooktaErrorView(details: details);
```

with the import added to `lib/main.dart`:

```dart
import 'shared/widgets/lookta_error_view.dart';
```

Import ordering in this repo is `dart:`, then `package:`, then relative, each
group alphabetical — the `directives_ordering` lint enforces it. The new
relative import sorts after `core/observability/uncaught_failures.dart`.

## Steps

1. Add the two localization keys. In `lib/l10n/app_en.arb`, add:
   `"errorViewTitle": "Something went wrong"` and
   `"errorViewBody": "Restarting the app should fix it."`
   In `lib/l10n/app_ar.arb`, add the same two keys with the Arabic wording.
   Both files are flat JSON maps keyed by string; follow the existing shape.
2. Run `flutter gen-l10n` so `AppLocalizations` picks up both keys.
3. Create `lib/shared/widgets/lookta_error_view.dart` with the file above.
4. Add the import and the `ErrorWidget.builder` assignment to `lib/main.dart`
   as shown.
5. Run `dart format` on both changed Dart files.

## Check it

- `dart analyze` exits clean.
- `grep -c "ErrorWidget.builder" lib/main.dart` → `1`
- `grep -c "LooktaErrorView" lib/main.dart` → `2` (import path and use site).
- `grep -c "class LooktaErrorView" lib/shared/widgets/lookta_error_view.dart`
  → `1`
- `grep -c "errorViewTitle" lib/l10n/app_ar.arb` → `1`
- `grep -c "errorViewTitle" lib/l10n/app_en.arb` → `1`
- `flutter test` passes.
- Manual: temporarily add `throw StateError('x');` at the top of a leaf
  widget's `build`, run the app, confirm the themed view appears and a long
  press copies the exception. Remove the throw afterwards.

## Don't touch

- `installUncaughtFailureHandlers()` and everything in
  `lib/core/observability/`. That path reports errors to Crashlytics; this
  plan only changes what is *drawn* where a widget failed. The two are
  complementary and neither replaces the other.
- `lib/shared/widgets/lookta_state_widgets.dart`. `LooktaInlineError` there is
  for a failed *fetch* that the page can retry — a different situation from a
  widget that could not build.
- The app's theme extensions (`context.shapes`, `context.elevation`). They may
  be unreachable from wherever the error view is built, which is why the file
  uses literal radii.
- No new dependencies.

## STOP if

- `grep -rn "ErrorWidget" lib --include=*.dart` returns anything before you
  start.
- `lib/main.dart` does not contain the `main()` body quoted in "Where".
- `flutter gen-l10n` fails, or reports a key missing from `app_ar.arb`.
- A check fails twice.

## When you're done

A widget that fails to build now shows a themed "Something went wrong" panel in
the app's colors instead of a blank grey box, and a long press on it copies the
exception and stack trace to the clipboard even in a release build. Add a
temporary `throw` inside any screen's `build` to see it.
