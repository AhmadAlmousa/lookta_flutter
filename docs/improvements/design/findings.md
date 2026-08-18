# Design review findings

From a `flutter-improve-design` review of `lib/`. Each finding is a rule the app
does not yet follow. The linked article is the source of the fix; the executable
plan for each lives in `plans/`, named after the last segment of its link.

Scope note: this app targets Android only. There is no `ios/`, `macos/`,
`windows/` or `linux/` directory, and the repository's `web/` folder is a
separate Next.js site rather than a Flutter web target, so the web, desktop and
iOS-specific rules in the catalog were not applicable and are not listed here.

---

**1. Show what's new after an update**

After an update, users open the app and nothing tells them what's new. The bug
you fixed and the feature they asked for go unnoticed. Show them as a list on
first open after an update, and the user who reported that bug or asked for that
feature knows you listened.

Link: https://flutterpro.design/details/md/in-app-changelog

---

**2. Don't let the system navigation bar cover the bottom of scrollable lists**

The last item of scrollable lists gets obscured by the system navigation bar.
Leave space as tall as that bar at the end of the list so the last item has a
breathing room against the bar.

Link: https://flutterpro.design/details/md/safe-area-replacement

---

**3. Make horizontal lists feel scrollable**

A horizontal scrollable list might not always signal that it's scrollable.
Especially when the visible content just fits the view and no item is cut in
half. Fading the edge hints users that there's more and they can scroll it.

Link: https://flutterpro.design/details/md/shader-mask

---

**4. Match text selection to your app's colors**

`MaterialApp` applies default tinted colors for text selection in inputs. Match
them to your brand colors instead.

Link: https://flutterpro.design/details/md/selection-color

---

**5. Preload images and icons so they don't pop in**

Flutter loads images and icons into memory when a widget first asks for them,
and decoding takes time. So they are painted a few frames late. Precache them
during splash view so they are ready when painted.

Link: https://flutterpro.design/details/md/precache-icons

---

**6. Never show "null" on screen**

When a string field comes back `null` or empty from the API and gets displayed
directly, the user sees the word "null" or a blank spot on screen. A bad
experience, and something they should never see. Instead, gate those values to
show "-" or "N/A".

Link: https://flutterpro.design/details/md/never-show-null

---

**7. Add haptic feedback to key moments**

The app feels flat when taps and results happen in silence. A subtle haptic
vibration on a tab switch, a successful submit or an error makes the app feel
responsive in the hand.

Link: https://flutterpro.design/details/md/haptic-feedback

---

**8. Use tabular figures for changing numbers**

Digits have different widths in most fonts, so a timer or counter jumps around
as it changes. Tabular figures make every digit the same width: numbers stay
still and line up.

Link: https://flutterpro.design/details/md/tabular-figures

---

**9. Dismiss the keyboard when the user scrolls**

The user finishes typing and scrolls to see the rest, but the keyboard stays
covering half the screen. Scrolling means they're done with the field, so close
it for them.

Link: https://flutterpro.design/details/md/dismiss-keyboard-on-scroll

---

**10. Scroll to top when the current bottom nav item is tapped again**

Tapping the bottom nav bar item you're already on should scroll that page to the
top. It's muscle memory for native app users, so they'll expect it from your
apps too.

Link: https://flutterpro.design/details/md/bottom-nav-reselect

---

**11. Autofocus the field when the page has only one**

A page that exists to collect one input (OTP, phone number, change email) makes
the user tap the field first before they can type. Focus it on open: the
keyboard is up, they type and move on.

Link: https://flutterpro.design/details/md/autofocus-single-field

---

**12. Show the app version in settings**

When a user reports a bug, the first question is which version they're on, and
the app has no place to answer it.

Link: https://flutterpro.design/details/md/show-app-version

---

**13. Scroll the tapped tab fully into view**

In a tab bar, when the user taps a tab that's only half visible, it should
scroll fully into view.

Link: https://flutterpro.design/details/md/tab-visibility

---

**14. Show scrollbars on vertical scrollables**

A scrollbar shows the user where they are in the list and how much is left.

Link: https://flutterpro.design/details/md/scrollbars

---

**15. Limit text scaling so layouts don't break**

Some users increase their device's text size for accessibility, and at high
scales layouts overflow and break. After the fix, run the app at the capped
scale yourself to confirm nothing breaks.

Link: https://flutterpro.design/details/md/text-scale-factor

---

**16. Let horizontal lists reach the screen edges**

When the page's scrollable has horizontal padding, horizontal lists inside get
clipped at the edges instead of sliding past them. The list should reach the
edges and carry its own padding.

Link: https://flutterpro.design/details/md/horizontal-list-padding

---

**17. Unfocus the text field before opening a modal**

Opening a modal while a text field is focused brings the keyboard back when the
modal closes, even though the user was done typing. Unfocus before opening and
it stays away.

Link: https://flutterpro.design/details/md/unfocus-before-modal

---

**18. Show a friendly view when a widget breaks**

When a widget fails to build, users see an empty grey box in release. Show a
friendly "Something went wrong" in the app's own colors instead.

Link: https://flutterpro.design/details/md/friendly-error-view

---

**19. Give every text field the right keyboard action**

Users should be able to fill a form and submit it with the keyboard's action key
alone: it moves them to the next field, and on the last one, submits. No tapping
each field by hand.

Link: https://flutterpro.design/details/md/text-input-action

---

**20. Make bottom sheets smooth and draggable**

Material's `showModalBottomSheet` opens and closes with a mechanical, soulless
motion. Bottom sheets should respond to drags smoothly.

Link: https://flutterpro.design/details/md/smooth-draggable-bottom-sheets

---

**21. Give full-screen modals the modern sheet look**

Full-screen modals that open from the bottom either use the iOS 13 sheet style,
which looks dated now, or just slide up mechanically. Make them modern and
smooth, closing with a pull down from the top.

Link: https://flutterpro.design/details/md/adaptive-sheet-route
