# lookta_ui

Lookta's design system, as `upgrade.md` section 11 describes it. Screens use
its tokens and components and add no colours, text styles or springs of their
own.

| Part | Where | What it holds |
|---|---|---|
| Colour | `LooktaPalette` | Paper, ink, one tangerine, and a colour for each trust fact |
| Type | `LooktaType` | Six styles in Alexandria, set separately for Arabic and Latin |
| Space | `Gap`, `Corner` | An 8-point scale and four corner radii |
| Motion | `LooktaSprings`, `LooktaFades` | Five springs. Only `catching` overshoots |
| The frame | `Frame`, `FrameSave`, `FrameNavBar`, `DetailLens` | Lookta's mark, in the five places it may appear |
| Icons | `LooktaIcon` | A small drawn set that mirrors in Arabic where it should |
| Pages | `FindRoute`, `FindFlight`, `PullToReturn`, `PhotoBar` | A photograph that flies into its page and can be pulled back |
| Components | `lib/src/components` | Cards, rows, choices, facts, sheets, empty and error pages |

```dart
MaterialApp(
  theme: LooktaUiTheme.of(Brightness.light, 'ar'),
  darkTheme: LooktaUiTheme.of(Brightness.dark, 'ar'),
);

// Inside a widget:
Text('لقطة', style: context.type.title.tint(context.palette.quiet));
```

Run `flutter test` here. `test/palette_test.dart` recomputes every contrast
figure, so a colour change that breaks one fails.
