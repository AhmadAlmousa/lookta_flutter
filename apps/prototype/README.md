# Lookta prototype

One complete issue on a phone, to judge the new look before the real app moves
to it. It uses `packages/lookta_ui` and shares no code with `lib/`.

**Everything in it is invented:** products, prices, ratings, orders, editors.
The photographs are stand-ins from Unsplash (`assets/photos/ATTRIBUTION.md`).
It has no network access and no affiliate links, and it forgets everything when
it closes.

```shell
cd apps/prototype
flutter pub get
flutter run                 # a connected Android phone
flutter run -d chrome       # or a browser
flutter test
```

For an iPhone, run `flutter create --platforms=ios .` here first, on a Mac.

On the web, `?lang=en&theme=dark` opens a given language and theme.

## What to try

- **Discover:** scroll until the headline settles into the bar. Tap a photograph,
  then pull the page down to put it back.
- **A find:** scroll to "The detail that matters". The frame closes on it.
- **Surprise me** (the die, top corner): drag slowly towards a button and watch
  the frame. Every swipe also has a button.
- **You:** switch language, theme and currency, and make the issue old or
  missing to see those states.

Words are written inline in both languages. They move to the ARB files when a
screen moves to the real app.
