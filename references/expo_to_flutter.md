# Lookta — Flutter Product, Experience, and Backend Specification

Document purpose: provide a framework-neutral blueprint for rebuilding Lookta in Flutter while preserving the current product behavior, information architecture, backend contracts, trust semantics, and editorial experience.

This is not a source-code porting guide. It describes what the application is, how it behaves, which screens exist, how people move through it, and which backend responsibilities the Flutter application must integrate with.

Implementation snapshot: 23 July 2026.

## Contents

1. [Product definition](#1-product-definition)
2. [Experience principles](#2-experience-principles)
3. [Visual and interaction language](#3-visual-and-interaction-language)
4. [Application shell and entry behavior](#4-application-shell-and-entry-behavior)
5. [Navigation map](#5-navigation-map)
6. [Screen-by-screen shopper journey](#6-screen-by-screen-shopper-journey)
7. [Product detail](#7-product-detail)
8. [Authentication journeys](#8-authentication-journeys)
9. [Curator Studio](#9-curator-studio)
10. [Administrator experience](#10-administrator-experience)
11. [End-to-end user journeys](#11-end-to-end-user-journeys)
12. [Backend architecture](#12-backend-architecture)
13. [Backend operations and external integrations](#13-backend-operations-and-external-integrations)
14. [Scheduled jobs](#14-scheduled-jobs)
15. [Data access patterns for Flutter](#15-data-access-patterns-for-flutter)
16. [Validation and state machines](#16-validation-and-state-machines)
17. [Security and privacy requirements](#17-security-and-privacy-requirements)
18. [Error, loading, and empty-state system](#18-error-loading-and-empty-state-system)
19. [Localization and formatting](#19-localization-and-formatting)
20. [Flutter implementation boundaries](#20-flutter-implementation-boundaries)
21. [Migration and parity requirements](#21-migration-and-parity-requirements)
22. [Acceptance checklist](#22-acceptance-checklist)
23. [Final product rule](#23-final-product-rule)

---

## 1. Product definition

Lookta is a curated product-discovery layer over AliExpress. It is not a marketplace, shopping cart, payment processor, or order-management system.

The application has three audiences:

1. **Shoppers** discover a smaller, editorially selected catalog, save products, follow curators, compare signals, and leave Lookta through generated affiliate links when they choose to buy.
2. **Curators** bring candidate products into Lookta from AliExpress, select media and variants, rewrite the presentation, complete structured specifications, and submit products for moderation.
3. **Administrators** review and publish products, manage discovery structures, operate affiliate and synchronization systems, inspect analytics, manage people, and configure the interface and AI-assisted tools.

Lookta’s product promise is curation and clarity. The interface should feel like a calm editorial gallery rather than a dense marketplace. Price, promotion, delivery, demand, and source-platform feedback are supporting signals; the curator’s explanation of why a product deserves attention is the primary story.

### 1.1 Non-goals

The Flutter application must not introduce:

- An in-app cart or checkout.
- Lookta-hosted payments.
- Lookta order tracking for shoppers.
- User-generated product reviews.
- A claim that Lookta is the seller.
- Hand-built affiliate URLs.
- Source-platform feedback presented as Lookta reviews or star ratings.

### 1.2 Critical vocabulary

These terms are not interchangeable:

| UI label | Meaning | Data source |
|---|---|---|
| Positive feedback | Percentage of positive feedback reported by AliExpress | AliExpress evaluate-rate field |
| Orders · 30 days | Recent source-platform order volume | AliExpress latest-volume field |
| Curator score | Internal Lookta editorial rating from 0 to 5 | Lookta product record |
| Lookta-curated | Product has passed Lookta’s curation and moderation flow | Lookta approval status |
| Buy tap / outbound click | A user chose to open a generated AliExpress destination | Lookta event data |
| Attributed order | An affiliate order associated with a tracked click | Affiliate order feeds |

Never label positive feedback as “reviews,” never draw it as stars, and never combine it with the curator score. Orders over 30 days are a demand signal, not a review count.

---

## 2. Experience principles

### 2.1 Editorial before transactional

The hierarchy on discovery screens is:

1. Hero image and editorial title.
2. Curator framing and use-case relevance.
3. Lookta’s internal evaluation.
4. Price, promotion, and delivery context.
5. Outbound purchase action.

The interface may show commercial signals, but it should not resemble a discount wall. Discount chips are concise accents, not the visual identity of the page.

### 2.2 Honest trust signals

Trust information must be separated into individual, clearly titled blocks:

- Positive feedback percentage.
- Orders during the last 30 days.
- Curator score.
- Seller or shop name.

Missing data should disappear or show an honest unavailable state. Do not substitute one signal for another.

### 2.3 Progressive complexity

Shopper surfaces are visually calm and task-light. Curator surfaces expose structured editing and source data only when needed. Administrator surfaces can be dense, but their actions should remain grouped, labeled, and reversible where practical.

### 2.4 Graceful degradation

Editorial catalog data and live market data have different lifecycles. A product page should remain useful if a live shipping quote, promotion, smart match, or fresh affiliate link cannot be fetched. The application should clearly distinguish current, cached, unavailable, and editorially frozen values.

### 2.5 Localization is structural

Arabic is a first-class catalog language, not a translated overlay. Right-to-left layout affects reading order, navigation placement, alignment, gestures where appropriate, and directional icons. Product translations, specification labels, option values, UI strings, and curator content all require independent localization support.

---

## 3. Visual and interaction language

The design direction is a **Quiet Gallery**: warm, tactile, editorial, and intentionally less mechanical than a conventional shopping application.

### 3.1 Color roles

- Warm paper or ivory background in light mode.
- Near-black background in dark mode.
- Coral as the primary action and editorial accent.
- Acid-lime as a sparing highlight for selected moments.
- Olive for positive-feedback signals.
- Blue for order-volume signals.
- Terracotta for the internal curator score.
- Muted neutral surfaces for secondary cards and controls.
- Semantic success, warning, danger, and workflow-status colors.

These roles matter more than exact color values. Trust signals must retain distinct colors so users learn that they represent different concepts.

### 3.2 Typography

- Geometric sans-serif voice.
- Extra-bold display typography for editorial headlines.
- Clear medium-weight body text with comfortable line height.
- Compact monospaced or tabular micro-labels for codes, measurements, dates, and operational metadata.
- Prices use tabular numerals where available.

Long Arabic titles require generous line height and should not be forced into overly narrow chips.

### 3.3 Shape and surface

- Product and editorial cards use a generous radius, approximately 22 logical pixels.
- Borders remain visible enough to structure dark surfaces.
- Navigation, sticky actions, and selected overlays may use a restrained translucent or frosted treatment.
- Product imagery is usually square-cropped in grids and allowed more room in detail galleries.
- Gradients are used to protect text over photography, not as decoration on every surface.

### 3.4 Motion and feedback

- Pressed cards use a subtle scale and opacity response.
- Saving, following, and simple buttons use light tactile feedback.
- The outbound-buy action uses stronger tactile feedback.
- Gallery changes feel springy but controlled.
- Skeletons pulse gently and match the final layout.
- Optimistic actions update immediately, then roll back with an inline error if the backend rejects them.
- Repeated taps are prevented while a mutation is in flight.

### 3.5 Accessibility

- Primary touch targets should be at least 44 by 44 logical pixels.
- Icon-only controls need spoken labels.
- Status must never be communicated by color alone.
- Price, feedback, order volume, and score need descriptive accessibility text.
- Dialog focus should remain inside the dialog until dismissed.
- Codes and URLs shown for operational use should be selectable.
- Text scaling should preserve meaning even if editorial grids need to reflow.

### 3.6 Responsive behavior

- Small phones: two-column product grids where practical.
- Medium widths: three columns.
- Wide layouts: four columns and a centered content area capped near 1,100 logical pixels.
- Product detail becomes a gallery-and-content split layout at wide widths.
- Administrator navigation becomes a persistent sidebar on wide screens and a drawer on compact screens.
- Right-to-left mode mirrors sidebar and drawer placement.

---

## 4. Application shell and entry behavior

### 4.1 Startup sequence

The application begins with a short restoration phase:

1. Restore the signed-in session if one exists.
2. Load interface settings and supported languages.
3. Restore device preferences for language, theme, and display currency.
4. Apply right-to-left layout if the selected language requires it.
5. Resolve the requested deep link or shared product URL.
6. Route the user to the relevant public, authentication, curator, or administrator destination.

Avoid briefly showing the wrong language, theme, or signed-out shell while restoration is happening. A neutral branded loading surface is preferable.

### 4.2 Main shopper navigation

Compact devices use five labeled destinations:

1. Home
2. Explore
3. Shortlist
4. You
5. Search

The navigation bar may minimize during downward scrolling and return when the user changes direction or reaches a meaningful boundary. Product detail hides this bar because it has its own fixed outbound-action area.

Wide layouts use a global top header. Public destinations remain visible, while curator and administrator destinations appear only for permitted roles. At narrower desktop widths, the header condenses into a menu.

### 4.3 Role gates

- Public catalog screens remain accessible without an account.
- Shopper-owned data surfaces request sign-in when server ownership is required.
- Curator screens require a curator or administrator role.
- Administrator screens require an administrator role.
- If a role changes or an account is disabled, the backend remains authoritative even if an old client cached a menu item.

### 4.4 Deep links

Supported internal links include products, categories, collections, campaigns, curators, notifications, watchlists, saved searches, and permitted operational pages. Notification and broadcast links must be validated as internal application paths before navigation.

### 4.5 Sharing an AliExpress URL into Lookta

This is an important curator entry journey:

1. The operating system passes a shared AliExpress URL to Lookta.
2. If the person is signed in with curator permissions, Lookta opens **New product** with the URL filled and starts the fetch automatically.
3. If the person is signed out, Lookta opens **Sign in** while retaining the shared URL.
4. After successful sign-in, the application resumes the **New product** journey and starts the fetch.

Do not lose the URL during authentication, process recreation, or language changes.

---

## 5. Navigation map

Paths below describe user-facing destinations, not a required Flutter routing package.

### 5.1 Public and account destinations

| Destination | Suggested path | Access |
|---|---|---|
| Home | / | Everyone |
| Explore | /browse | Everyone |
| Search | /search | Everyone |
| Shortlist | /shortlist | Everyone; local for guests |
| Profile | /profile | Everyone |
| Product detail | /product/:slug | Approved products |
| Category | /category/:slug | Everyone |
| Collection | /collection/:slug | Everyone |
| Campaign | /campaign/:slug | Everyone |
| Curator profile | /creator/:id | Everyone |
| Notifications | /notifications | Signed-in users |
| Saved searches | /saved-searches | Signed-in users |
| Watchlists | /watchlists | Signed-in for full use |

### 5.2 Authentication destinations

| Destination | Suggested path |
|---|---|
| Sign in | /login |
| Create account | /register |
| Forgot password | /forgot-password |
| Set new password | /reset-password |

### 5.3 Curator destinations

| Destination | Suggested path |
|---|---|
| Studio dashboard | /curator |
| New product | /curator/new |
| My products | /curator/products |
| Edit product | /curator/edit/:id |
| Discover products | /curator/discover |
| Compare products | /curator/compare |
| Campaigns | /curator/campaigns |
| Promotion calendar | /curator/promotion-calendar |

### 5.4 Administrator destinations

| Group | Destinations |
|---|---|
| Overview | Dashboard |
| Catalog | Products, product review, media health, categories, source-category mapping, templates, template detail, tags, collections, homepage sections |
| Intelligence | Product analytics, product history, shop analytics, promotion calendar, snapshot drift |
| People | Users, curator metrics |
| Money and moderation | Earnings, affiliate alerts, usage statistics, broadcasts, scheduled reports |
| Settings | Interface and localization, AI services |

---

## 6. Screen-by-screen shopper journey

### 6.1 Home

#### Purpose

Introduce Lookta’s editorial voice, give immediate access to search and discovery, and surface a compact set of curated products without overwhelming the user.

#### Entry

- Default destination after normal startup.
- Return destination after successful sign-in unless another journey is being resumed.
- May be opened from the global logo or Home navigation item.

#### Screen structure

1. **Top utility row**
   - Lookta wordmark.
   - Large search pill labeled “Search the edit.”
   - Filter affordance inside or adjacent to search.
   - Notification bell for signed-in users, with an unread dot when needed.
   - Account/profile affordance for guests or when space allows.

2. **Feature hero**
   - Large editorial photograph.
   - Protective dark gradient behind text.
   - Small label such as “The Lookta edit.”
   - Feature title.
   - Brief editorial explanation.
   - High-contrast action such as “View the find.”

3. **Browse by mood**
   - Horizontal circular category rail.
   - Each item uses an image, emoji, or category icon.
   - “All” is the default active item.
   - Selection should feel lightweight and immediately understandable.

4. **New in the edit**
   - Editorial grid of newly surfaced items.
   - On compact screens, one leading card may be visually larger than two supporting cards.
   - Wide layouts may use equal-weight cards.

5. **Curated for you**
   - A small, focused recommendation group, normally two products.

6. **From creators you follow**
   - Horizontal product rail.
   - Only appears when the signed-in user follows at least one curator and the feed has content.

7. **Role shortcuts**
   - Curator Studio for curators and administrators.
   - Administrator console for administrators.
   - These are secondary to the shopper experience.

#### States and behavior

- Initial content uses layout-matched skeletons.
- Pull to refresh invalidates the short-lived read cache and requests fresh content.
- Errors appear as an inline retryable card without replacing the entire shell.
- Empty sections are omitted when that produces a cleaner page.
- The configured homepage-section system supplies content pools and ordering. The visible editorial labels may remain fixed rather than mirroring every administrator-entered section title one-to-one.
- If no active homepage sections are configured, the backend currently provides a trending fallback. This must be kept consistent with the administrator empty-state wording.

#### Product-card anatomy

- Square image with crop-safe composition.
- Optional discount, price-drop, or coupon chip.
- Save control.
- Product title, normally limited to two readable lines.
- “Lookta-curated” label.
- Converted current price and, when meaningful, an original price.
- One secondary signal: prefer curator score; otherwise show Orders · 30 days.
- Fresh shipping or delivery badge only when there is current market data.

The card must never show AliExpress positive feedback as a star score.

#### Exit paths

- Search pill → Search.
- Category → Category.
- Product → Product detail.
- Followed creator identity → Curator profile where shown.
- Bell → Notifications.
- Role shortcut → relevant protected dashboard.

---

### 6.2 Explore

#### Purpose

Provide broad browsing and explain what is gaining attention within Lookta.

#### Screen structure

1. **Category tiles**
   - Two-column layout on phones.
   - Image, emoji, or icon plus category name.
   - Strong enough tap area that the artwork and title behave as one control.

2. **Trending**
   - Product grid.
   - Supporting copy should be honest: “Most tapped through to buy right now.”
   - This ranking describes outbound interest, not total sales or product quality.

#### States

- When trending is empty, explain that it fills as shoppers tap through to buy.
- Loading and retry patterns match Home.

#### Exit paths

- Category tile → Category.
- Product card → Product detail.
- Search entry in the global shell → Search.

---

### 6.3 Search

#### Purpose

Support quick keyword discovery and progressively reveal rich catalog filters.

#### Screen structure

1. Rounded search field with clear control.
2. Filter toggle showing the number of active filters.
3. Recent searches when the query is empty.
4. Results count and active-filter summary.
5. Responsive product grid.
6. Filter panel, inline on wide screens and collapsible or modal on compact screens.

#### Search behavior

- Begin querying after approximately 300 milliseconds without typing.
- Keep up to eight recent searches on the device.
- Show recent items as tappable chips with a Clear action.
- Fetch results in pages and load more as the user approaches the end.
- Reset pagination whenever the query, language, currency, or a filter changes.

#### Filter groups

- Category and subcategory.
- Sort: Trending, Newest, Price low to high, Price high to low, Curator rating.
- Display-currency price range with slider and optional minimum/maximum fields.
- Minimum curator score: 3, 4, or 4.5.
- Dynamic template facets:
  - Enumerated specification values with counts.
  - Numeric ranges where the specification is filterable.
- Tags.

Price inputs are entered in the selected display currency and converted to the catalog’s stored currency for querying. Clear the entered price range when the display currency changes; silently reusing the same numerals would change the user’s intended budget.

The word “Rating” on this screen always means Lookta’s internal curator score.

#### States

- Skeleton grid while the first result page loads.
- Inline pagination indicator when loading more.
- Empty result state repeats the meaningful query/filter context and offers a filter reset.
- Error state preserves entered search text and filters.

#### Migration nuance

Product tag chips currently target Explore with a tag parameter. The Flutter implementation should make that intent complete by reading the incoming tag parameter and applying it to the filter state.

---

### 6.4 Category

#### Purpose

Present all approved products within an editorial category while exposing category-relevant structured filters.

#### Screen structure

1. Back navigation and compact “Category” eyebrow.
2. Category name.
3. Product count.
4. Filter controls.
5. Product grid with paged loading.

#### Responsive filter behavior

- Wide layout: filters remain visible alongside the grid.
- Compact layout: a filter button opens the filter surface and displays an active-filter count.
- Specification facets are derived from the category’s active template fields rather than hard-coded globally.

#### Behavior

- Category visits are logged as page events.
- Pull to refresh bypasses the short read cache.
- An unknown or hidden category shows a not-found state.
- A valid category with no products shows an editorial empty state.
- A valid category with products but no matches shows a filter-specific empty state and reset action.

---

### 6.5 Collection

#### Purpose

Present a manually assembled editorial group.

#### Screen structure

- Back control.
- Localized collection title.
- Optional localized description.
- Paginated approved-product grid.

Only active collections and approved members are public. Hidden collections and non-approved members must not leak through direct identifiers.

#### Empty state

Explain that the collection currently has no published products and offer a return to Explore.

---

### 6.6 Public campaign

#### Purpose

Present an approved promotional or editorial campaign with trackable product membership.

#### Screen structure

- Campaign title.
- Optional description.
- Active product grid.
- Normal product-card trust and price semantics.

#### Behavior

- Only publicly visible campaign states and approved products are returned.
- Opening a product carries campaign context into Product detail.
- The outbound click includes the campaign identifier for attribution.
- Missing, inactive, or expired campaigns show a clear unavailable state rather than an empty white screen.

---

### 6.7 Public curator profile

#### Purpose

Show the person behind a selection and let shoppers follow their future work.

#### Screen structure

1. Avatar or generated initial.
2. Curator display name.
3. Approved product count.
4. Follow or Following action.
5. Approved-product grid.

#### Behavior

- The profile visit is logged.
- Follow updates optimistically and rolls back on failure.
- A guest who taps Follow is sent to Sign in, with enough context to return.
- The public grid never exposes drafts, pending products, or rejected products.

#### Empty state

Explain that the curator has no published finds yet.

---

### 6.8 Shortlist

#### Purpose

Give the user a personal, low-friction place to keep interesting products.

#### Screen structure

- Editorial eyebrow such as “Your edit.”
- “Shortlist” title.
- Bookmark emblem.
- Saved-product grid.

#### Guest behavior

Guest saves are stored locally. The interface should not block a save behind immediate authentication. When the guest later signs in, local saves are merged into the account without duplicating existing server saves.

#### Signed-in behavior

Account saves synchronize across devices. Saving and unsaving are optimistic, with rollback and a concise message if synchronization fails.

#### States

- Pull to refresh for signed-in data.
- Empty state explains how to use the bookmark on any product.

---

### 6.9 Profile / You

#### Purpose

Combine identity, role entry points, preferences, and the saved catalog.

#### Guest sections

1. Sign-in card explaining cross-device saves and account features.
2. Language preference.
3. Theme preference: System, Light, Dark.
4. Display currency.
5. Locally saved product grid.

Preferences remain available without an account.

#### Signed-in sections

1. Account header
   - Avatar or initial.
   - Display name.
   - Role icon and role label.
   - Sign-out action.

2. Role destinations
   - Curator Studio when permitted.
   - Administrator console when permitted.

3. Account tools
   - Saved searches.
   - Watchlists.
   - Notifications when useful as a shortcut.

4. Preferences
   - Supported language.
   - System, Light, or Dark appearance.
   - Display currency.

5. Saved products

#### UI nuance

Preference changes apply immediately. Language changes may rebuild navigation and directional layout, so preserve the current destination and unsaved local form state where possible.

---

### 6.10 Notifications

#### Purpose

Provide a durable in-app inbox for product, monitoring, campaign, report, and administrative messages.

#### Entry behavior

Opening the screen marks visible in-app notifications as read on a best-effort basis. The Home bell’s unread dot should clear when the backend confirms the read state.

#### Screen structure

- Latest notifications, currently capped at 50.
- Kind-specific icon.
- Title.
- Body.
- Relative time.
- Unread border treatment and red dot.

Notification kinds include:

- New product.
- Price drop.
- Campaign update.
- Saved-search result.
- Watchlist change.
- Analytics report.
- Affiliate alert.
- General message or broadcast.

Tapping a notification opens its validated internal destination. If the destination is no longer available, keep the notification readable and show a concise unavailable message.

#### Empty state

Explain that product and monitoring updates will appear here.

---

### 6.11 Saved searches

#### Purpose

Turn a search definition into a recurring discovery monitor.

#### Creation form

- Name.
- Optional search query.
- Current market country.
- Current display currency.
- Default sort of Newest.
- Digest interval, based on the administrator-configured default.
- In-app delivery enabled.
- Optional device notification delivery.

#### List item

- Saved-search name.
- Query or “All products.”
- Market and currency.
- Active or Paused status.
- Delete action.

#### Behavior

- A scheduled backend evaluator checks active searches.
- Only newly matching approved products produce deliveries.
- Each delivery is deduplicated.
- Device notifications require both user opt-in and a current device token.

---

### 6.12 Watchlists

#### Purpose

Monitor selected products and categories for meaningful catalog or market changes.

#### Guest state

A sign-in explanation and action are shown. Local watchlists are not implied if they are not implemented.

#### Screen structure

1. Create-list form with list name.
2. List tabs with item counts.
3. Selected-list summary:
   - Name.
   - Active or Paused.
   - Last checked time, or a message that the hourly check has not run yet.
   - Delete action.
4. Watched items:
   - Product item or category item.
   - Tap product items to open Product detail.
   - Remove action.
5. Add-category chips.
6. Add-product results with Watch or Watching status.

#### Monitoring behavior

Watchlists detect:

- Price changes.
- Promotion changes.
- Availability changes.
- Newly approved products in watched categories.

The current evaluator runs hourly. Delivery is deduplicated so an unchanged condition does not create repeated alerts.

#### UI nuance

Pausing a list must look different from deleting it. Delete is destructive and should require confirmation in the Flutter application even if a prior surface allowed a one-tap delete.

---

## 7. Product detail

Product detail is the most important shopper screen. It must balance editorial storytelling, current market context, transparent trust signals, and a clear outbound purchase action.

### 7.1 Entry and page shell

Entry sources include Home, Explore, Search, Category, Collection, Campaign, Shortlist, a curator profile, a notification, a watchlist, or a shared deep link.

At entry:

1. Load the approved localized product record.
2. Carry source placement, campaign, market country, and display currency.
3. Log the view with appropriate deduplication.
4. Request current market data independently from the core product record.

The visual shell uses a full-screen editorial “field note” treatment:

- The active gallery image produces a soft blurred ambient backdrop.
- A top bar contains Back and Share.
- The large logo fades as the page scrolls.
- A compact sticky title and price fade in after the main title leaves the viewport.
- The global bottom navigation is hidden.

### 7.2 Content order

#### A. Breadcrumb

Home → Category → Product, with truncation that keeps the current product title readable.

#### B. Gallery

- Stacked-card carousel treatment.
- Swipe between images.
- Current-image counter.
- Optional media label.
- Position dots.
- Previous/next controls where useful.
- Tap to inspect at full size.
- Video items appear as explicit external video pills rather than pretending to be local images.
- Changing the active image also changes the ambient backdrop.

The gallery order follows curator-defined media order. The hero image is explicit; if none is set, the first active gallery item is the visual fallback.

#### C. Product identity

- Localized title.
- Current converted price.
- Original price only when it communicates a real comparison.
- Curator-authored description.
- Curator identity linking to the public profile.
- Optional price-drop pill when the current value is at least five percent below the relevant curated snapshot.
- Current promotion or coupon, including code and end time when valid.

#### D. Trust and demand signals

Display as separate cards:

1. Positive feedback — percentage.
2. Orders · 30 days — integer volume.
3. Curator score — internal 0–5 evaluation.

The shop name may appear as “Sold by [shop].”

Do not:

- Turn positive feedback into stars.
- Call order volume reviews.
- average the three values.
- imply that the curator score is an AliExpress rating.

#### E. Why it made the edit

Tag chips express editorial themes and reasons for inclusion. Tapping a tag should open filtered discovery.

#### F. Market movement

If the most recent live price is lower than a prior relevant observation, show a compact price-change comparison. Keep it factual and avoid fake urgency.

#### G. Highlights

Prefer up to three curator-authored use cases. If use cases are unavailable, show up to three pros.

#### H. Delivery

- Horizontal country picker labeled clearly as the ship-to destination.
- Loading state while checking.
- Estimated days or range.
- Shipping amount or Free shipping.
- Local market quote when available.
- Honest unavailable state if the source cannot quote the destination.

The ship-to country and display currency are independent settings. Country affects availability, delivery, promotions, and generated affiliate destinations. Currency controls display and quote denomination.

#### I. Offers for the selected country

Show up to three applicable promotion or coupon offers, each with eligibility and expiry when known.

#### J. Owner and administrator actions

- Curator owner or administrator: Edit.
- Administrator: add to an existing collection or create a collection.
- Administrator: remove product using a two-step confirmation.

Approved products are locked for normal curator editing; administrators retain moderation authority.

#### K. Pros and cons

Two clearly separated groups. Absence of cons should not be reframed as “No downsides.”

#### L. Options and variants

- Horizontal option cards.
- Variant image where available.
- Human-readable option label.
- Variant price when known.
- A small note that exact option availability and price may vary by destination.

#### M. Specifications

- Ordered by the category template.
- Alternating subtle row surfaces.
- Localized field labels and enumerated values.
- Boolean values shown as localized Yes/No.
- Units remain attached to numeric values where defined.

#### N. Related curated products

Horizontal rail of approved Lookta products. These open internal Product detail pages.

#### O. Smart Match

Comparable AliExpress candidates may appear from the selected market’s affiliate data. These are external alternatives, not Lookta-curated catalog records. Visually distinguish them and say that opening one leaves Lookta.

### 7.3 Sticky outbound action

A translucent bottom action area remains available after the user has enough context:

- Save/bookmark.
- Primary action: “Open deal on AliExpress” or a shorter localized equivalent.
- Concise affiliate-commission disclosure.

On tap:

1. Prevent duplicate taps while resolving.
2. Log the contextual click with product, placement, campaign, country, and currency.
3. Ask the backend for a current generated affiliate link.
4. Open the validated AliExpress destination externally.
5. If generation fails, fall back only to a previously validated safe destination.

The application never constructs an affiliate URL locally.

### 7.4 Sharing

Share logs a share event and produces a shareable product or approved affiliate destination. The shared text must not claim a discount or shipping promise that is not in the returned market data.

### 7.5 Loading, refresh, and failure

- Use a detail-shaped skeleton rather than a generic spinner.
- Pull to refresh updates the core product and market modules.
- If live modules fail, retain the editorial product and show localized unavailable states inside those modules.
- If the product is no longer approved, show an unavailable page and remove cached public content.
- Network retry must not double-log a buy tap.

---

## 8. Authentication journeys

### 8.1 Sign in

#### Screen structure

- Welcome title and short benefit copy.
- Email.
- Password.
- Inline validation and authentication errors.
- Primary sign-in action with busy state.
- Forgot-password link.
- Create-account link.

#### Success routing

- Normal sign-in → Home.
- Sign-in started by a protected deep link → original permitted destination.
- Sign-in started by sharing an AliExpress URL → New product with the URL retained and fetch started.

Avoid showing role-specific content until the fresh profile and permissions are loaded.

### 8.2 Create account

#### Fields

- Display name.
- Email.
- Password, minimum six characters under the current policy.

#### Success states

- If the backend creates an immediately usable session, continue to Home or the retained destination.
- If email confirmation is required, show a neutral “Check your email” state.

Errors appear in a stable message card so the form does not jump vertically.

### 8.3 Forgot password

- Email field.
- Send-reset-link action.
- Neutral success message that does not disclose whether an account exists.
- Return-to-sign-in link.

### 8.4 Set new password

The screen first restores a valid password-recovery session.

States:

1. Restoring recovery session.
2. Valid form with New password and Confirm password.
3. Invalid or expired link with a request-new-link action.
4. Password mismatch or policy error.
5. Success confirmation and Continue action.

On success, the user is signed in when the backend session allows it.

---

## 9. Curator Studio

Curator screens combine editorial authorship with source-platform facts. The interface must make it obvious which values the curator can edit and which are server-supplied evidence.

### 9.1 Curator dashboard

#### Purpose

Give a curator a concise view of workload, catalog health, audience response, and affiliate performance.

#### Header

- Curator greeting and display name.
- Role context.
- Direct access to the primary creation workflow.

#### Primary actions

- New product.
- Discover.
- Compare.
- Campaigns.

#### Catalog status cards

- Total.
- Draft.
- Pending.
- Approved.
- Rejected.

Each status is tappable and opens My products with the corresponding filter.

#### Engagement summary

- Product views.
- Saves.
- Outbound buy taps.
- Top-clicked product.

#### Affiliate summary

Default period is 30 days:

- Affiliate clicks.
- Attributed orders.
- Conversion rate.
- Attributed order value.
- Estimated commission.
- Settled commission.
- Strongest categories.

Clearly label estimated versus settled money.

#### Catalog-maintenance area

- Products with source-data drift.
- Short explanation that current AliExpress values differ from the frozen editorial snapshot.
- Links to the affected products.

#### Recent products

- Image.
- Title.
- Status badge.
- Last-updated context.
- Edit or view action permitted by status.

An empty dashboard should guide a new curator to New product rather than present only zeroes.

---

### 9.2 New product

#### Purpose

Turn an AliExpress URL or product identifier into a safe, structured Lookta draft.

#### Step 1: source input

- AliExpress URL or product identifier.
- Fetch action.
- Automatic fetch when arriving from the operating-system share journey.

Only allow recognized HTTPS AliExpress hosts and supported link forms. Redirect resolution and product-ID extraction happen on the backend.

#### Step 2: ingest outcome

The result must explicitly communicate one of four combinations:

1. **Metadata and affiliate destination ready** — ideal import.
2. **Metadata available, affiliate destination unavailable** — draft can be prepared, but monetization is not confirmed.
3. **Affiliate destination available, metadata incomplete** — manual editorial completion is required.
4. **Neither available** — the source may be entered manually only within the backend’s safe-link rules.

Do not disguise partial ingest as complete success.

#### Step 3: source preview

- Source title.
- Source image.
- Source price.
- Shop name.
- Source category.
- Positive feedback percentage, if returned.
- Orders · 30 days, if returned.

The last two retain their honest labels.

#### Step 4: media selection

- Selectable source images.
- All valid images selected by default.
- Original order preserved.
- First selected image becomes the initial hero fallback.

At least one image is required when the affiliate ingest returned a product payload.

#### Step 5: variant selection

- Source variants with label, image, and price where available.
- Select only variants relevant to the planned editorial listing.

#### Step 6: editorial category

- Suggested category from source mapping, when available.
- Top-level category chips.
- Subcategory chips after a parent is selected.
- Category choice remains an editorial decision.

A source-category mapping is a suggestion and must never silently overwrite the curator’s chosen Lookta category.

#### Step 7: create draft

The backend:

1. Revalidates the source.
2. Generates or verifies the affiliate link server-side.
3. Creates the product and selected children atomically.
4. Returns the new draft identifier.

The Flutter client never receives a secret and never lets the curator manually compose the affiliate destination.

Creation is blocked without a Lookta category. On success, continue to Edit product.

---

### 9.3 My products

#### Purpose

Manage the curator’s own submission pipeline.

#### Screen structure

- Status-filter chips.
- Product rows or cards:
  - Thumbnail.
  - Title.
  - Price.
  - Workflow status.
  - Last-updated context.
  - Edit or view affordance.

#### Status behavior

- Draft → editable.
- Pending → read-only for curator while awaiting review.
- Approved → public and locked for curator.
- Rejected → editable, with the rejection note shown prominently.

Administrators may have broader access through their own catalog screens.

---

### 9.4 Discover products

#### Purpose

Help curators find promising candidates through official source-platform discovery feeds rather than browsing the full marketplace manually.

#### Shared controls

- Market country.
- Currency.
- Search and threshold controls.
- Results with current source signals.

#### Tab 1: Search

- Keyword.
- Minimum Orders · 30 days.
- Minimum commission.
- Minimum discount.

Tapping a result starts the New product ingest journey.

#### Tab 2: Hot products

- Hot-product feed.
- Same meaningful demand and commission filters where supported.
- Selection mode, maximum ten products.
- Bulk-import action with per-item progress.

Bulk import refetches each selected source record before creating a draft. Final feedback separates:

- Imported.
- Skipped.
- Failed.

If a source category is not mapped, the item is created as unassigned only when the backend permits it and must be resolved before submission.

#### Tab 3: Promotions

- Campaign or promotion cards.
- Commission-only toggle.
- Lookta category and subcategory filters where source mappings permit.

#### Result anatomy

- Image.
- Product title.
- Source price.
- Orders · 30 days.
- Positive feedback percentage.
- Source category.
- Standard commission.
- Market commission.
- Hot-product commission when applicable.

Do not collapse the commission fields into one unexplained percentage.

---

### 9.5 Compare products

#### Purpose

Give a curator a market-aware workspace for comparing up to four owned products before deciding what to promote.

#### Empty state

Explain the value of comparison and offer an Add products action.

#### Workspace

- Up to four comparison cards.
- Add and remove controls.
- Only eligible products owned by the curator, with administrator exceptions where authorized.

Each card includes:

- Current market price.
- Orders · 30 days.
- Effective commission.
- Standard and hot commission where applicable.
- Delivery and shipping.
- Number of current promotions.

#### AI-assisted comparison

Requires at least two products. The result may include:

- Short summary.
- Best-value candidate.
- Demand leader.
- Monetization leader.
- Trade-offs.

This is decision support, not a verified commercial forecast. Keep a visible reminder to check current source data and avoid presenting generated conclusions as facts.

---

### 9.6 Campaign management

#### Purpose

Create a named product group, define its active window, and measure campaign-attributed affiliate activity.

#### Campaign list

- Title.
- Status.
- Date window.
- Product count.
- Select/open affordance.
- New-campaign form with title and optional description.

New campaigns begin as Draft.

#### Draft detail

- Editable title and description.
- Approved-product picker.
- Add and remove campaign members.
- Start and end date/time.
- Save schedule.

Only approved products may be campaign members. Published and scheduled campaigns are locked from casual membership changes.

#### Publishing controls

- Curator may prepare and save the schedule.
- Administrator may approve a schedule or Publish now.
- A scheduled job publishes and archives campaigns at the correct boundaries.

#### Performance

Default period is 30 days:

- Campaign clicks.
- Attributed orders.
- Conversion rate.
- Estimated commission.

Attribution uses the most recent campaign click for the same product within a 30-day window. This should be described as attribution logic, not proof that the campaign was the sole cause of purchase.

#### Promotion calendar

A calendar action opens the shared Promotion calendar, filtered or contextualized when possible.

---

### 9.7 Edit product

This is the largest curator surface and should be organized into clear, collapsible sections on small screens. Unsaved changes must remain obvious.

#### Permission and workflow header

- Product title or draft label.
- Current workflow status.
- Save state.
- Rejection note when applicable.
- Flash and validation messages.

Permissions:

- Curator may edit owned Draft and Rejected products.
- Curator cannot edit Pending or Approved products.
- Administrator may edit any product within moderation policy.

#### A. Content

- Editing-language selector: Arabic, English, or another configured catalog language.
- Title.
- Description.
- Improve-title action.
- Improve-description action.
- Whole-draft generation action.

The primary Arabic catalog content remains explicit. English and additional languages are stored as translations rather than overwriting the Arabic source.

Whole-draft assistance may replace the active language’s content, but it should merge structured specifications and tags without unexpectedly erasing curator-entered values. Field-level assistance changes only the selected field.

#### B. Pros, cons, and use cases

Each group is an ordered dynamic list:

- Add item.
- Remove item.
- Edit item.
- Generate or improve the section.

Use cases should describe concrete situations, not generic marketing adjectives.

#### C. Specifications

Fields come from the selected category’s active template:

- Text.
- Number.
- Boolean Yes/No.
- Enumerated option chips.

Each field may have:

- Localized label.
- Localized placeholder.
- Unit.
- Required marker.
- Filterable marker.
- Critical marker.

Enumerated labels and saved values must remain stable across languages. The interface displays translated options while the backend retains canonical values.

#### D. Variants

- Ordered variant list.
- Variant label.
- Image.
- Price.
- Remove action.

#### E. Internal curator score

- Value from 0 to 5.
- Clearly labeled “Curator score.”
- Visually and semantically separated from Positive feedback.

#### F. AliExpress source data

- Source price and original price.
- Shop.
- Positive feedback percentage.
- Orders · 30 days.
- Drift warning where current data differs materially.
- Server-generated affiliate destination shown as non-editable operational data.

Source values should not be rewritten to make the product appear stronger.

#### G. Tags

- Multi-select existing tags.
- Create reusable global tag if permitted.
- Localized display name with stable slug or identifier.

#### H. Media

Each media card supports:

- Full-size inspection.
- Set or unset Hero.
- Non-destructive crop.
- AI-assisted image edit.
- Drag reorder.
- Remove.
- Add by validated URL.

##### Crop editor

- Sheet or full-screen editing surface.
- Drag and pinch image positioning.
- Zoom control.
- Shape choices: Free, 1:1, 4:5, 16:9.
- Rule-of-thirds guides.
- Shaded area outside crop.
- Remove crop.
- Apply.

Crop data is stored as normalized metadata. The original asset remains intact so another client can reproduce or revise the crop.

##### AI image editor

- Original and generated preview side by side.
- Prompt field.
- Presets such as Studio, Better lighting, Remove clutter, and Extend.
- Generate or Regenerate.
- Visible fidelity warning.
- Replace original reference or Keep both.

Generated media remains staged until the draft is saved. Human review is mandatory; the UI must not imply that generation proves product fidelity.

#### I. Save concurrency

Draft saves include the editor revision last read by the client. If another session has saved a newer revision, the backend rejects the stale save rather than silently overwriting it. The UI then asks the curator to reload and reconcile changes.

#### J. Submit for review

Submission saves first, then evaluates readiness.

Blocking issues:

- Missing title.
- Missing gallery media.

Warnings:

- Missing description.
- No explicit hero image; first image will be used.
- Missing price.
- Missing required specification values.

Blocking issues must be fixed. Warnings open a review dialog with:

- Submit anyway.
- Keep editing.

Curators see Submit for review. Administrators editing directly see Save rather than entering the curator submission loop.

#### K. Delete

Deletion requires confirmation. Curators may delete only Draft or Rejected owned products. Administrators may delete under their broader catalog authority.

---

## 10. Administrator experience

### 10.1 Administrator shell

Wide layouts use a persistent grouped sidebar. Compact layouts use a drawer. Right-to-left mode mirrors the navigation side.

Navigation groups:

1. Overview.
2. Catalog.
3. Intelligence.
4. People.
5. Money and moderation.
6. Settings.

The current destination remains highlighted by shape, color, and label weight. Avoid icon-only administrator navigation; the number and similarity of destinations make labels essential.

---

### 10.2 Administrator dashboard

#### Status overview

- Draft.
- Pending, visually emphasized.
- Approved.
- Rejected.
- Total.

#### Functional groups

- Manage Catalog.
- Product Intelligence.
- People.
- Money and moderation.

Each group contains short destination rows with a title, description, and status/count where useful.

#### Operational jobs

- Recompute discovery scores.
- Synchronize AliExpress product data.
- Pull affiliate orders.

Only one operational job should run from this surface at a time. The initiating action becomes busy, other job actions are disabled, and the result shows counts plus any partial failures.

#### Review queue

Pending products appear with curator, category, and age. Open a row to Product review.

---

### 10.3 Products

#### Controls

- Search by title or curator.
- Workflow-status filter.
- Promoted or pinned indicator.
- Review/edit action.
- Selection mode.

#### Bulk mode

Selected rows reveal a fixed action area:

- Approve.
- Reject.
- Delete.

Bulk actions require explicit confirmation and return per-product results if only part of the batch succeeds.

---

### 10.4 Product review

#### Purpose

Give an administrator enough evidence to approve, reject, or directly correct a submission.

#### Review order

1. Curator, category, submission status, and timestamps.
2. Hero and full gallery.
3. Localized title and description.
4. Missing-content warnings.
5. Price.
6. Pros and cons.
7. Use cases.
8. Structured specifications.
9. Positive feedback and Orders · 30 days.
10. Curator score.
11. Affiliate destination availability.

#### Curator-score override

Administrators may set a valid score from 0 to 5. If this differs from the curator’s submitted value, mark it as administrator-overridden in the review context.

#### Automated policy assistance

AI-assisted checks may flag:

- Potentially unsupported claims.
- Missing critical information.
- Content-policy concerns.
- Image/content mismatch concerns.

Flags are advisory. They can be marked Warning or Block, but the administrator remains the final reviewer.

#### Decisions

- **Approve and publish** — makes the product public atomically.
- **Reject** — requires a curator-facing rejection note.
- **Edit directly** — opens the administrator-capable editor.

Approval must never publish an incomplete partial transaction.

---

### 10.5 Media health

#### Purpose

Find missing or suspicious image references without automatically damaging the catalog.

#### Scan behavior

- Scan approved-product gallery and variant image hosts.
- Work in pages and show progress.
- Probe only approved media hosts using safe redirect rules.
- Prefer lightweight checks, with a bounded ranged download when required.

#### Summary

- Checked.
- Healthy.
- Missing.
- Needs review.

#### Result row

- Preview.
- Source host.
- Health status.
- HTTP status where safe to show.
- Reason.
- Product-review link.
- Selection control.

Missing results may be preselected, but no reference is removed during scanning.

#### Cleanup flow

1. Administrator reviews selected references.
2. First confirmation explains possible product impact.
3. Second confirmation starts cleanup.
4. Backend rechecks every reference.
5. Changed or recovered references are skipped.
6. Remaining gallery order is normalized.
7. Hero is reset if necessary.
8. If an approved product loses its final gallery image, it is rejected/unpublished with an explanatory note.

This two-stage flow is a critical safety requirement.

---

### 10.6 Categories

#### List and hierarchy

- Add category with name, emoji/icon, and optional parent.
- Top-level and subcategory hierarchy shown with indentation.
- Sort order.
- Visible/hidden status.

#### Edit

- Localized names.
- Emoji/icon.
- Slug.
- Sort order.
- Visibility.
- Parent where permitted without creating a cycle.
- Delete.

Slugs are generated from the initial name but remain editable. Deletion must respect products, templates, collections, and child-category dependencies.

---

### 10.7 Templates

#### Template list

- Create with name and category.
- Localized name.
- Category.
- Version.
- Active or archived.
- Field count.
- Edit, archive, or delete actions.

Only the active category template should drive new editor fields and public facets.

#### Template detail: manual field creation

Each field has:

- Stable key.
- Localized label.
- Type: Text, Number, Boolean, or Enum.
- Enumerated options when applicable.
- Localized placeholder.
- Required.
- Filterable.
- Critical.
- Sort order.

#### Template detail: AI-assisted draft

1. Enter one to five AliExpress URLs.
2. Backend fetches allowed product data.
3. Assistant suggests a template name and fields.
4. Suggestions appear in a staged, editable list.
5. Translate suggestions into the default catalog language.
6. Apply the name optionally.
7. Add fields individually or all at once.

Duplicate keys are skipped. Partial URL failures remain visible without discarding successful suggestions. Generated fields do not become active until an administrator reviews and adds them.

#### Existing fields

- Ordered list.
- Edit.
- Delete.
- Clear empty-state guidance.

---

### 10.8 Tags

- Add a tag name; stable slug generated automatically.
- Edit localized names.
- Edit slug with collision validation.
- Delete only according to product-reference policy.

Tags are reusable catalog entities, not arbitrary per-product strings.

---

### 10.9 Collections

#### Collection list

- Create title and optional description.
- Auto-generated slug.
- Active or hidden status.
- Edit and delete.

#### Collection editor

- Localized title and description.
- Slug.
- Visibility.
- Current members.
- Remove member.
- Debounced search over approved products.
- Add product.
- Explicitly show if an existing member has since become non-approved.

Public collection reads still exclude non-approved products even if membership remains in the administrator view.

---

### 10.10 Source-category mapping

#### Purpose

Map AliExpress source taxonomy to Lookta’s editorial taxonomy for import suggestions.

#### Row data

- Source category identifier and label.
- Observation metadata.
- Current Lookta category mapping or Unmapped.
- Mapping selector.

A mapping can suggest a destination during import. It never retroactively changes a curator’s selected editorial category.

---

### 10.11 Homepage sections

#### Section types

- Trending.
- Featured.
- Category.
- Collection.

#### Fields

- Localized title.
- Referenced category or collection where required.
- Product count, default eight.
- Sort order.
- Active or hidden.

#### Behavior

- Create, edit, reorder through sort values, hide, or delete.
- The public Home composition consumes active sections in order.
- The current public backend supplies a trending fallback when none exist; administrator guidance and Flutter behavior must describe that fallback consistently.

---

### 10.12 Product analytics

The screen has four analysis modes and date windows of 30, 90, and 365 days.

#### Mode A: Product rankings

Filters:

- Category.
- Subcategory.
- Price range.
- Minimum Orders · 30 days.
- Minimum growth.
- Commissionable only.
- Product status.
- Sort by Orders · 30 days, weekly movement, monthly movement, yearly movement, estimated value, or price.
- Growth-comparison window.

Summary values separate:

- Lookta tracked activity.
- AliExpress Orders · 30 days.
- Attributed affiliate orders and units.
- Attributed gross merchandise value.

Rows are ranked and exportable as CSV.

#### Mode B: Country popularity

- Based on attributed orders grouped by ship-to country.
- Select a country.
- Show orders, units, and gross merchandise value.
- Show the country’s strongest products.

Do not infer country popularity solely from interface locale.

#### Mode C: Opportunity

- Select market country.
- Rank up to the top 30 candidates.
- Explain a composite opportunity score using:
  - Demand.
  - Momentum.
  - Monetization.
  - Conversion.
  - Market fit.
  - Stability.
  - Confidence.

AI-assisted explanation may summarize strengths and risks but must carry a decision-support caveat.

#### Mode D: Funnel

- Impressions.
- Outbound clicks.
- Click-through rate.
- Attributed orders.
- Settled orders.
- Invalid orders.
- Estimated and settled commission.

Each stage should state its data source and time window.

---

### 10.13 Product history

#### Purpose

Inspect source-data movement for one product without turning data freshness into a quality score.

#### Content

- Product header.
- Snapshot count and confidence/freshness status.
- Stale-data warning where applicable.
- Minimum and maximum observed price.
- Latest Orders · 30 days.
- Last 30 price observations as bars or a compact chart.
- Demand-history list.

This page shows observations and synchronization confidence, not product quality. Empty state explains that history appears after synchronization.

---

### 10.14 Shop analytics

#### Controls

- 30, 90, or 365 days.
- CSV export.

#### Ranked source-shop row

- Shop name.
- Number of Lookta products.
- Average demand.
- Average opportunity.
- Standard, market, and hot commission shown separately.
- Attributed orders and units.
- Strongest product.
- Gross merchandise value.
- Estimated commission.

---

### 10.15 Promotion calendar

#### Views

- Upcoming.
- Expired.
- All.

#### Entries

- Coupon or campaign name.
- Product or campaign relationship.
- End date/time.
- Days remaining, Today, or Expired.
- Coupon code when available.
- Market.
- Color/status treatment.

Entries are sorted by their relevant end time. Tapping opens Product detail or Campaign management as appropriate.

Curators access the same calendar with only their permitted data and actions.

---

### 10.16 Scheduled reports

#### Purpose

Configure recurring affiliate summary notifications.

#### Fields

- Weekly or monthly frequency.
- Active or paused.
- Weekday where applicable.
- Hour from 0 through 23.
- IANA timezone.
- In-app delivery.
- Optional device notification.
- Last-sent time.

The backend evaluates schedules independently of whether the application is running.

---

### 10.17 Affiliate alerts

#### Material alert types

- Price movement of at least five percent.
- Commission movement of at least one percentage point.
- Promotion expiry.
- Confirmed availability change.

Each alert includes its before/after context and links to the relevant product. Avoid alerting on single transient fetch failures; availability requires the backend’s confirmation policy.

---

### 10.18 Users

#### User row

- Display name and email.
- Role.
- Active or disabled.
- Affiliate listing statistics.
- Approval ratio and catalog counts.
- Expandable product list linking to review.

#### Actions

- Edit display name.
- Assign Shopper, Curator, or Administrator.
- Activate or deactivate, except the current administrator.
- Generate a password-recovery link through the backend.

Administrators cannot change their own role from this screen. All permission changes take effect through backend authorization, not just hidden UI.

---

### 10.19 Curator metrics

Each curator card includes:

- Total products.
- Approved.
- Pending.
- Rejected.
- Product views.
- Saves.
- Outbound buy taps.
- Approval ratio.

Approval ratio is Approved divided by Approved plus Rejected. Draft and Pending products are excluded.

---

### 10.20 Usage statistics

Default period is the last 30 days. Rank:

- Most visited products.
- Most buy-clicked products.
- Most shared products.
- Most visited categories.
- Curators generating visits, buy taps, and shares.

Use Lookta event terminology. A buy tap is not an order.

---

### 10.21 Broadcast notifications

#### Composer

- Title.
- Body.
- Optional validated internal link.
- Audience: Everyone, Shoppers, or Curators.
- Delivery: In-app, Device, or Both.

Broadcasts enter a queue and are normally dispatched by the backend within approximately five minutes.

#### History

- Queued or Sent.
- Audience.
- Delivery mode.
- Recipient count.
- Created and sent times.

---

### 10.22 Earnings

#### Date ranges

- 30 days.
- 90 days.
- 365 days.

#### Summary

- Orders.
- Settled orders.
- Invalid orders.
- Paid gross merchandise value.
- Estimated commission.
- Settled commission.

#### Detail

- Monthly rows.
- Top products.
- Top curators.
- Pull-latest-orders operational action.

Estimated, settled, and invalid values require distinct labels and status colors.

---

### 10.23 Snapshot drift

#### Purpose

Let administrators decide whether current AliExpress values should replace a product’s frozen editorial snapshot.

#### Comparison

- Frozen price versus current price.
- Frozen Positive feedback versus current value.
- Frozen Orders · 30 days versus current value.
- Product review link.

#### Decisions

- **Accept update** — updates the frozen snapshot according to policy.
- **Dismiss / keep as-is** — preserves the editorial snapshot.

Dismissal should not erase the historical observation that drift occurred.

---

### 10.24 Interface and localization settings

#### Core settings

- Supported languages.
- Default language.
- Default appearance: System, Light, or Dark.
- Save.

#### Monitoring defaults

- Saved-search digest interval from 1 to 168 hours.

#### Translation operations

- Primary and fallback translation provider status.
- Health status.
- Arabic catalog backfill with progress.
- UI-string generation for supported non-default languages.

Changing supported languages affects editors, translations, and user preferences. Removing a language should not delete already stored translations.

---

### 10.25 AI service settings

Text and image services are configured independently.

#### Text service

Used for:

- Product drafts.
- Field and section rewrites.
- Translation.
- Template suggestions.
- Product comparisons.
- Review assistance.
- Opportunity explanations.

Controls:

- Primary and fallback provider/model.
- Server-side credential.
- Save.
- Test.
- Remove.

#### Image service

- Provider/model.
- Server-side credential.
- Prompt behavior or defaults.
- Save.
- Test.
- Remove.

The screen must state that generated imagery requires human fidelity review and may carry provider provenance metadata. Credentials never appear in the Flutter bundle or ordinary API responses.

---

## 11. End-to-end user journeys

These sequences define the expected screen transitions and important state carried between them.

### 11.1 First-time guest discovery

1. **Startup**
   - Restore language, theme, and currency.
   - No account session exists.

2. **Home**
   - User sees the editorial hero, mood categories, and curated cards.

3. **Category**
   - User chooses a mood/category.
   - Product count and category-specific filters appear.

4. **Product detail**
   - User inspects gallery, curator rationale, distinct trust signals, options, specifications, delivery, and offers.

5. **Shortlist action**
   - User taps Save.
   - Product is stored locally without forcing sign-in.

6. **Outbound action**
   - User taps Open deal on AliExpress.
   - Backend returns a current validated affiliate destination.
   - The external AliExpress application or browser opens.

7. **Return**
   - Lookta remains on Product detail with scroll position preserved where the operating system permits.

There is no cart or checkout step inside Lookta.

### 11.2 Search-led shopper journey

1. Home search pill → **Search**.
2. Type query; results begin after the debounce.
3. Open filters; choose category, price range, curator score, tags, or template facets.
4. View results and load additional pages.
5. Open **Product detail**.
6. Change ship-to country to obtain relevant delivery and offers.
7. Save, share, or open the external deal.
8. Back returns to Search with query, filters, and scroll position retained.

### 11.3 Guest-to-account save journey

1. Guest saves one or more products.
2. Profile → **Sign in** or **Create account**.
3. Authentication succeeds.
4. Local product identifiers are merged into the account’s saved-products set.
5. **Shortlist** shows the union without duplicates.
6. Local pending state is cleared only after the backend confirms the merge.

### 11.4 Follow-curator journey

1. Product detail → curator identity → **Curator profile**.
2. Guest taps Follow.
3. **Sign in** opens with a retained return destination.
4. On success, return to Curator profile.
5. Follow succeeds optimistically and the future followed-creator feed may appear on Home.

If automatic post-auth follow completion is not used, preserve the return and make the Follow action immediately visible.

### 11.5 Saved-search journey

1. Profile → **Saved searches**.
2. Enter a name and optional query.
3. Review inherited country, currency, sort, and digest interval.
4. Choose in-app and optional device delivery.
5. Create.
6. Backend evaluates it on schedule.
7. New matching products create a deduplicated notification.
8. Notification → Product detail or a matching result context.
9. User may pause or delete the saved search.

### 11.6 Watchlist journey

1. Profile → **Watchlists**.
2. Create a named list.
3. Add a product or category.
4. Backend performs hourly checks.
5. A material price, promotion, availability, or new-category-product change creates a notification.
6. Notification → relevant Product detail or watchlist.
7. User may pause the entire list, remove an item, or delete the list.

### 11.7 Notification journey

1. Unread dot appears on Home bell.
2. Bell → **Notifications**.
3. Rows become read best-effort.
4. User taps a row.
5. Validate and open its internal destination.
6. Back returns to the inbox at the prior position.

### 11.8 Shared-link curator ingest journey

1. Curator shares an AliExpress URL to Lookta from another application.
2. If needed, **Sign in** appears and retains the URL.
3. **New product** opens with automatic fetch.
4. Curator reviews ingest completeness.
5. Selects media and variants.
6. Confirms editorial category and subcategory.
7. Creates draft.
8. **Edit product** opens.
9. Curator writes or generates content, completes specs, checks source signals, edits media, and saves.
10. Submission readiness reports blockers and warnings.
11. Curator submits.
12. **My products** shows Pending.

### 11.9 Administrator review journey

1. Administrator dashboard shows a Pending count and queue.
2. Open **Product review**.
3. Review gallery, claims, structured content, trust data, price, score, and affiliate readiness.
4. Optionally open direct Edit.
5. Choose:
   - Approve and publish.
   - Reject with a note.
6. Curator’s My products reflects Approved or Rejected.
7. Approved product becomes available through public reads and discovery according to scoring/configuration.

### 11.10 Rejection and resubmission journey

1. Curator dashboard or My products shows Rejected.
2. Open **Edit product**.
3. Rejection note is displayed before editable content.
4. Curator changes the draft and saves.
5. Submit readiness runs again.
6. Resubmit.
7. Status returns to Pending and the administrator queue is updated.

### 11.11 Curator discovery and bulk import

1. Studio dashboard → **Discover**.
2. Choose Hot products.
3. Set market and commercial thresholds.
4. Select up to ten.
5. Start bulk import.
6. Watch per-item progress.
7. Review Imported, Skipped, and Failed totals.
8. Go to **My products**, filtered to Draft.
9. Open each draft to complete editorial work.

### 11.12 Campaign journey

1. Studio dashboard → **Campaigns**.
2. Create Draft campaign.
3. Add approved products.
4. Enter start/end window.
5. Save schedule.
6. Administrator reviews and approves schedule or publishes immediately.
7. Public Campaign page becomes available.
8. Shopper opens a campaign product and taps through.
9. Click carries campaign context.
10. Affiliate order synchronization may attribute a later order under the defined 30-day rule.
11. Campaign performance shows clicks, attributed orders, conversion, and estimated commission.

### 11.13 Snapshot-drift journey

1. Scheduled synchronization observes new source values.
2. A material difference creates a drift record or flag while preserving the frozen editorial snapshot.
3. Curator dashboard warns affected owners; administrator Snapshot drift shows the comparison.
4. Administrator opens product context.
5. Accept update or keep the frozen values.
6. History retains source observations regardless of the editorial decision.

### 11.14 Media-cleanup journey

1. Administrator opens **Media health** and starts a scan.
2. Results classify references without deleting anything.
3. Administrator reviews selected missing references.
4. Two confirmations explain impact.
5. Backend rechecks each selected reference.
6. Only still-missing, unchanged references are removed.
7. Gallery order and hero state are repaired.
8. Product is automatically rejected/unpublished if no gallery image remains.
9. Result summary lists removed, recovered, changed, skipped, and unpublished items.

---

## 12. Backend architecture

### 12.1 Service boundaries

The production backend is Supabase project bemwjmdmwcxbdoioqsyl. Flutter should connect to the same project and preserve its PostgreSQL, Auth, Storage, database-function, and Edge Function contracts.

The backend consists of:

1. **PostgreSQL database**
   - Catalog, identity-linked profiles, workflow, discovery structures, preferences, events, affiliate data, monitoring, and operational state.

2. **Authentication**
   - Email/password identity.
   - Session and password-recovery flows.
   - Backend authorization based on the current user and Lookta profile role.

3. **Object storage**
   - Product media and generated image outputs.
   - Public read for approved media URLs where required.
   - Authenticated, path-scoped writes for permitted owners and administrators.

4. **Database functions**
   - Localized read models.
   - Atomic workflow mutations.
   - Event logging.
   - Aggregation and analytics.

5. **Backend functions**
   - AliExpress signing and ingestion.
   - Live product, promotion, affiliate-link, and smart-match requests.
   - Synchronization and order ingestion.
   - AI and translation gateways.
   - Notification dispatch.
   - Safe media operations and administrator-only jobs.

6. **Scheduled jobs**
   - Source synchronization.
   - Score recomputation.
   - Affiliate order pull.
   - Notification dispatch.
   - Saved-search and watchlist evaluation.
   - Report delivery.
   - Campaign state transitions.

#### Flutter integration boundary

The Flutter application should use:

- Authenticated database access for RLS-protected reads and simple user-owned records.
- Database functions for stable localized read models, atomic workflow operations, and analytics.
- Backend functions for any operation that needs a secret, external service, service-level authority, network allowlisting, or privileged moderation.

Do not move AliExpress signing, service credentials, AI credentials, translation credentials, unrestricted database access, or administrator job authority into Flutter.

Some legacy HTTP catalog endpoints may remain for older web consumers. They are not the canonical dependency for the Flutter application when an equivalent database function or backend function exists.

---

### 12.2 Authorization model

#### Anonymous

May read only:

- Approved products.
- Visible categories.
- Active collections and approved members.
- Public campaigns.
- Approved curator profiles/catalog summaries.
- Active homepage content.
- Other explicitly public localized read models.

Anonymous clients may request a generated link only for an approved product and within the bounded public affiliate-link contract.

#### Shopper

In addition to public access, a shopper may manage only their own:

- Profile preferences where supported.
- Saved products.
- Follow relationships.
- Notifications.
- Device tokens.
- Saved searches.
- Watchlists.
- Comparison state when exposed.

#### Curator

In addition to shopper access, a curator may:

- Create drafts.
- Edit owned Draft and Rejected products.
- Submit owned drafts.
- View owned workflow and performance data.
- Use permitted discovery, comparison, campaign, AI, translation, and image tools.

A curator cannot modify an Approved product or another curator’s product.

#### Administrator

May perform catalog moderation, role management, configuration, operational jobs, reporting, and other explicitly protected administrator actions.

#### Enforcement rule

Visibility in the user interface is convenience; database row-level security, database functions, and backend function checks are the actual enforcement boundary.

---

### 12.3 Core catalog data

#### Profiles

Stores the application profile linked to authentication:

- Identifier.
- Display name.
- Role: Shopper, Curator, or Administrator.
- Active/disabled state.
- Profile metadata and timestamps.

#### Categories

Hierarchical editorial taxonomy:

- Stable identifier.
- Parent category.
- Default name and localized names.
- Slug.
- Emoji/icon.
- Sort order.
- Visibility.

#### Templates

Category-specific structured specification definitions:

- Template identity.
- Category.
- Localized name.
- Version.
- Active/archive state.

#### Template fields

- Stable key.
- Localized label and placeholder.
- Type.
- Enumerated canonical options plus localized option labels.
- Unit.
- Required.
- Filterable.
- Critical.
- Sort order.

#### Products

The main editorial and workflow record:

- Identity and slug.
- Owner curator.
- Category and subcategory.
- Workflow status.
- Default Arabic title and description.
- Translation maps for additional languages.
- Pros, cons, and use cases.
- Stored/editorial price data.
- AliExpress identifiers and validated affiliate destination.
- Positive feedback percentage.
- Orders · 30 days.
- Internal curator score and optional administrator override context.
- Source shop and source category metadata.
- Discovery score and optional administrator pin.
- Snapshot/drift state.
- Rejection note.
- Editor revision.
- Created, updated, submitted, approved, and rejected timestamps.

#### Product specifications

Values keyed to template fields, preserving canonical values and localized presentation where required.

#### Product media

- Product relationship.
- Media type.
- Source or storage URL.
- Sort order.
- Hero flag.
- Non-destructive normalized crop metadata.
- Generation/provenance metadata where applicable.

#### Product variants

- Stable source identity where known.
- Label and localized label.
- Image.
- Price.
- Sort order.
- Availability/source metadata.

#### Tags and product tags

Reusable localized tag entities and their many-to-many product membership.

---

### 12.4 Discovery and editorial structures

#### Collections and collection products

Localized editorial collection metadata plus ordered product membership.

#### Homepage sections

Section type, localized title, optional referenced category/collection, product limit, sort order, and active state.

#### Source-category mappings

Observed AliExpress taxonomy values mapped to optional Lookta categories. This is import assistance, not the public category truth.

#### Curator follows

User-to-curator relationship powering the following feed and follow counts.

#### Saved products

Account-owned product saves. Guest saves live on the device until merged.

---

### 12.5 Market and source observations

#### Frozen product snapshot

Represents the AliExpress facts an editor or administrator accepted for the published product. It is not overwritten automatically by every synchronization.

#### Product observation history

Time-series snapshots of price, positive feedback, Orders · 30 days, availability, and other available source fields.

#### Market snapshots

Country/currency-specific observations such as:

- Current price.
- Shipping.
- Delivery estimate.
- Tax where returned.
- Commission.
- Promotion.
- Availability.
- Observation time.

#### Live-product cache

Short-lived market responses used to avoid unnecessary external calls while preventing stale badges from appearing current.

#### Promotions

Normalized promotion and coupon data with:

- Product or source relationship.
- Market.
- Code.
- Benefit.
- Start/end.
- Eligibility and active state.

#### Availability state

Tracks repeated observations so a single transient source failure does not immediately mark an approved product unavailable.

#### Smart-match cache

Short-lived comparable external candidates by product and market.

---

### 12.6 Affiliate and attribution data

#### Affiliate-link cache

Generated, validated destinations scoped by product, country, currency, and campaign context where appropriate.

#### Click registry

Contextual outbound clicks:

- User or anonymous session.
- Product.
- Placement.
- Campaign.
- Country.
- Currency.
- Click time.
- Safe tracking identifiers.

#### Affiliate orders

Normalized order feed:

- External order identity.
- Product/source identity.
- Country.
- Status.
- Units.
- Gross merchandise value.
- Estimated and settled commission.
- Attribution relationship.
- Order and settlement timestamps.

#### Order status history

Append-only status changes used to explain settlement and invalidation.

#### Synchronization state

Cursor and run metadata for safely resuming incremental affiliate-order pulls.

#### Campaign attribution

For the current campaign model, a qualifying order may be attributed to the most recent campaign click for the same product within 30 days.

Attribution should remain auditable: retain click, order, window, and matching identifiers rather than storing only a final campaign total.

---

### 12.7 Engagement and analytics data

#### Product events

Important event types include:

- View.
- Save.
- Unsave.
- Outbound buy tap.
- Share.

View and interaction events are deduplicated by defined session/product/event rules so rapid rebuilds or retries do not inflate counts.

#### Page events

Category and curator visits, plus other page-level discovery signals.

#### Discovery score

Current 0–100 score components:

| Component | Weight | Meaning |
|---|---:|---|
| Momentum | 30% | Recent source demand movement |
| Positive feedback | 20% | Source-platform positive-feedback percentage |
| Freshness | 20% | Time decay, currently around a 30-day half-life |
| Engagement | 15% | Weighted Lookta views, saves, and clicks |
| Click-through rate | 5% | Lookta outbound interest, with a minimum view threshold |
| Curator score | 10% | Internal editorial evaluation |

Engagement currently weights a view as 1, a save as 3, and an outbound click as 5. Click-through rate is considered only after approximately 20 views. An administrator score pin can override normal ranking.

This score is a discovery-ranking mechanism, not a universal quality score. Its Positive feedback component must still never be displayed as reviews.

#### Opportunity score

Separate from discovery score. It combines demand, momentum, monetization, conversion, market fit, stability, and data confidence for administrator decision support. Its configuration is stored independently.

---

### 12.8 Monitoring and messaging data

#### Notifications

User-owned durable in-app messages:

- Kind.
- Title/body.
- Internal destination.
- Read time.
- Delivery metadata.

#### Device tokens

User/device-scoped push tokens with platform, activity, and invalidation metadata.

#### Broadcast campaigns

Administrator-created audience message, requested delivery mode, queue state, send time, and recipient counts.

#### Saved searches and deliveries

- Search definition.
- Market/currency.
- Sort and digest interval.
- Active state.
- Delivery preferences.
- Last evaluation.
- Deduplication record for each delivered match.

#### Product watchlists, items, and deliveries

- Named user-owned list.
- Active state and last check.
- Product/category members.
- Baseline state.
- Deduplicated detected changes.

#### Affiliate data alerts

Material price, commission, promotion, and availability changes for operational review.

#### Analytics report subscriptions

Administrator schedule, timezone, delivery preferences, last run, and delivery history.

---

### 12.9 Campaign and comparison data

#### Product campaigns

- Owner.
- Localized title/description where supported.
- Slug.
- Draft, Scheduled, Published, or Archived status.
- Start/end times.
- Approval/publish metadata.

#### Campaign items

Ordered approved-product membership.

#### Comparison workspaces and items

Curator-owned workspace state and up to four selected products, with market context supplied during reads rather than permanently treating one quote as universal.

---

### 12.10 Configuration and translation data

#### Application settings

- Supported languages.
- Default language.
- Default theme.
- Saved-search default digest.
- Other controlled interface defaults.

#### UI translations

Stable application string keys with values per supported language.

#### Catalog translations

Localized maps or translation records for:

- Product title and description.
- Pros, cons, and use cases.
- Category, template, field, option, tag, collection, campaign, and homepage-section labels.

#### Translation runs

Operational state for bulk translation/backfill jobs:

- Target language.
- Scope.
- Progress.
- Success/failure counts.
- Provider and fallback status.

The canonical Arabic catalog fields and preserved English source content should not be flattened into one lossy string during migration.

---

### 12.11 Physical backend inventory

This inventory is useful when mapping repositories and typed models in Flutter. It supplements the domain descriptions above; table access still depends on row-level security and callers should prefer stable database functions for complex reads and mutations.

#### Core catalog tables

- profiles
- categories
- templates
- template_fields
- products
- product_specs
- product_media
- product_variants
- tags
- product_tags
- collections
- collection_products
- homepage_sections

#### Shopper, social, and event tables

- saved_products
- curator_follows
- notifications
- push_tokens
- product_events
- page_events
- notification_campaigns

#### Source, market, and affiliate tables

- ali_product_snapshots
- ali_market_snapshots
- ali_product_availability_state
- ali_source_categories
- product_live_cache
- affiliate_promotions
- affiliate_link_cache
- affiliate_clicks
- affiliate_tracking_registry
- affiliate_orders
- affiliate_order_status_history
- affiliate_order_sync_state
- affiliate_data_alerts
- smart_match_cache
- opportunity_score_config

#### Monitoring, comparison, and campaign tables

- saved_searches
- saved_search_deliveries
- product_watchlists
- product_watchlist_items
- product_watchlist_deliveries
- comparison_workspaces
- comparison_workspace_items
- product_campaigns
- product_campaign_items
- analytics_report_subscriptions

#### Configuration and translation tables

- app_config
- app_settings
- ui_translations
- translation_runs

#### Object storage

The product-media bucket stores product assets and generated edits. Public rendering and authenticated write policies are distinct. Writes are checked against editable product ownership and safe path rules.

#### Primary database-function contracts

Localized/public reads:

- home_sections_locale
- trending_products_locale
- search_products_locale
- category_facets_locale
- products_by_ids_locale
- product_detail_locale
- curator_public
- following_feed
- market_badges

Atomic catalog and event mutations:

- create_product_draft
- save_product_draft
- submit_product
- review_product
- create_global_tag
- log_product_event
- log_product_event_context
- log_page_event

Curator and administrator read models:

- curator_product_stats
- curator_metrics
- curator_performance
- comparison_workspace_data
- campaign_performance
- admin_analytics_products
- admin_analytics_countries
- admin_product_history
- admin_product_confidence
- admin_stats
- shop_analytics
- affiliate_funnel
- affiliate_earnings
- opportunity_leaderboard
- promotion_expiry_calendar

Scheduled database operations:

- recompute_scores
- process_saved_searches
- process_product_watchlists
- process_product_campaign_schedule
- process_scheduled_analytics_reports
- dispatch_campaigns

#### Edge Function contracts

- ali-ingest — source URL resolution and normalized product ingest.
- ali-create-draft — server-validated draft creation.
- ali-discover — search, hot-product, and promotion discovery.
- ali-live — fresh market product data.
- ali-promotion — current market promotions.
- ali-smartmatch — comparable external candidates.
- affiliate-link — generated outbound destination and click context.
- affiliate-event — bounded contextual affiliate events.
- ali-sync — privileged catalog synchronization.
- ali-orders — privileged affiliate-order synchronization.
- ai-assist — structured text and decision-support tasks.
- translation — provider-routed translations and backfills.
- image-edit — authorized image generation/editing and storage.
- notify — queued device-notification delivery.
- admin-users — privileged identity administration.

Function names are transport contracts, not permission grants. Each function must still validate the authenticated caller, role, target record, and bounded inputs.

---

## 13. Backend operations and external integrations

### 13.1 AliExpress request signing

All signed business-interface requests are created on the backend:

1. Use the business endpoint.
2. Include method, application key, millisecond timestamp, and SHA-256 signing mode.
3. Sort every request parameter by key using ASCII ordering.
4. Concatenate each key directly with its value.
5. Create an HMAC-SHA256 using the application secret.
6. Encode as uppercase hexadecimal.

The secret and signing implementation never ship in Flutter.

### 13.2 Product ingest

Authenticated curator/administrator operation:

1. Validate an allowed HTTPS AliExpress host.
2. Reject credentials in the URL, unexpected ports, and unapproved domains.
3. Resolve supported share redirects with bounded redirects.
4. Parse the product identifier.
5. Fetch product detail and SKU/variant data.
6. Generate or retrieve a valid affiliate destination.
7. Normalize trust, price, category, media, and variant fields.
8. Return a bounded ingest result.

Draft creation then revalidates the important source identity and performs the atomic database mutation.

### 13.3 Discovery feeds

Authenticated curator/administrator operation for:

- Keyword search.
- Hot products.
- Promotions.

It normalizes commission variants and records newly seen source categories for later administrator mapping.

### 13.4 Affiliate-link generation

Bounded public operation for approved products:

1. Validate the product is public.
2. Validate placement and optional campaign membership.
3. Normalize country and currency.
4. Use a valid cached destination where safe.
5. Otherwise call the official affiliate-link generator.
6. Validate the returned destination.
7. Record click context idempotently.
8. Return the destination.

Never interpolate a product ID into a guessed affiliate URL.

### 13.5 Live product data

Public for approved products, with bounded inputs:

- Country.
- Currency.
- Product.

Returns current market price, shipping, delivery, tax when available, commission, promotion, and availability. Responses are cached for approximately 24 hours, with observation timestamps so the UI can decide whether a badge is fresh enough to show.

### 13.6 Promotion data

Fetches and normalizes market-applicable campaigns, coupons, start/end times, codes, and commission details. Expired offers must be excluded from current action messaging even if they remain in historical data.

### 13.7 Smart matches

Returns comparable external products for the current market. Cache is approximately six hours. Every returned external destination must pass the same safe-link validation as other outbound links.

### 13.8 Catalog synchronization

Administrator-triggered or scheduled job:

- Process products in bounded batches.
- Retry external failures with backoff.
- Create daily observations.
- Compare against the frozen snapshot.
- Flag material drift.
- Refresh availability using repeated-confirmation rules.
- Update commission and promotion observations.
- Create operational alerts.
- Preserve per-item errors so one product does not fail the full run.

Automatic synchronization does not silently rewrite frozen editorial truth.

### 13.9 Affiliate order synchronization

Administrator-triggered or scheduled job:

- Pull supported affiliate order streams with a cursor.
- Upsert normalized orders idempotently.
- Append status changes.
- Associate eligible tracked clicks.
- Recalculate relevant summaries.
- Persist cursor/run state only at safe boundaries.

### 13.10 AI assistance

Authenticated, role-checked backend gateway supporting permitted actions:

- Draft product content.
- Improve a field.
- Generate pros, cons, or use cases.
- Suggest template fields.
- Compare products.
- Assist review.
- Explain opportunity.

Inputs and outputs are schema-validated. The client receives structured data, never provider credentials.

### 13.11 Translation

Backend provider routing supports a primary translation provider and a fallback provider. Operations include:

- Field translation.
- Whole-product translation.
- Template and option translation.
- UI-string generation.
- Bulk Arabic backfill.

Failures should record which provider failed and whether fallback succeeded. A partial translation must not overwrite an existing complete value with empty text.

### 13.12 Image editing

Authenticated owner/administrator operation:

1. Authorize access to the draft/product.
2. Validate the input media host.
3. Download with bounded size, time, redirect, and MIME rules.
4. Call the configured image service.
5. Validate output type and size.
6. Store output in product media storage.
7. Return a staged media reference.

Generated output does not automatically replace the original or publish itself.

### 13.13 Safe media probing

Administrator-only:

- Allowlisted Lookta storage and recognized AliExpress media hosts.
- Safe manual redirect handling.
- Lightweight request first.
- Bounded ranged download only when needed.
- No access to private networks, arbitrary hosts, credentials, or nonstandard ports.

### 13.14 User administration

Administrator-only backend action creates password-recovery links and performs identity operations that ordinary clients cannot perform. Returned recovery links should be handled as sensitive, short-lived operational data.

---

## 14. Scheduled jobs

Current operational cadence:

| Approximate schedule | Job |
|---|---|
| Daily 02:30 UTC | Synchronize AliExpress catalog observations |
| Daily 03:10 UTC | Recompute discovery scores |
| Daily 03:50 UTC | Pull affiliate orders |
| Every 5 minutes | Dispatch queued device notifications |
| Every 5 minutes | Dispatch broadcast campaigns |
| Every 5 minutes | Apply scheduled campaign publish/archive transitions |
| Hourly at minute 17 | Evaluate saved searches |
| Hourly at minute 23 | Evaluate watchlists |
| Hourly at minute 27 | Deliver due analytics reports |

Schedules are backend concerns. Flutter may show last-run and next-expected context, but it must not rely on the application being open to run them.

Every job should provide:

- Run identifier.
- Start/end.
- Status.
- Scanned, changed, skipped, and failed counts.
- Bounded error samples.
- Idempotency or cursor state where applicable.

---

## 15. Data access patterns for Flutter

### 15.1 Read models

Prefer stable backend read models over rebuilding complex joins in many screens. Existing logical read models include:

- Localized Home sections.
- Localized search results.
- Localized category products and facets.
- Products by identifier.
- Product detail.
- Trending products.
- Public curator profile and following feed.
- Fresh market badges.
- Comparison workspace.
- Curator performance.
- Administrator analytics.

Each read should accept only meaningful context such as language, category, market, currency, sort, page, and filters. The backend remains responsible for public-status enforcement.

### 15.2 Atomic mutations

Use backend transactions or database functions for:

- Create product draft with media and variants.
- Save draft with expected revision.
- Submit product.
- Review/approve/reject product.
- Create reusable tags.
- Log product/page events with deduplication.
- Multi-record campaign membership changes.
- Media cleanup.

Avoid a Flutter sequence that writes the parent, then loops through child records without a transaction; partial products are difficult to moderate safely.

### 15.3 Pagination

- Product grids use bounded pages.
- Reset when any query-defining context changes.
- Prevent concurrent duplicate page requests.
- Stop when the backend indicates no more rows.
- Preserve scroll and loaded pages when returning from Product detail.

For administrator scans and exports, use cursor or stable ordered pagination rather than offsets when records may change during the operation.

### 15.4 Client cache

Current lightweight catalog reads use a short cache of roughly 45 seconds.

Recommended behavior:

- Cache public and localized reads by all relevant parameters.
- Pull to refresh bypasses or invalidates the key.
- Mutations invalidate affected detail, grids, counts, and owned lists.
- Never treat a cached role or approval status as authorization.
- Do not show a cached live-shipping badge without its observed time.
- Remove cached public product data when the backend reports that it is no longer approved.

### 15.5 Offline and weak-network behavior

- Previously loaded public editorial content may remain readable with a cached indicator.
- Guest shortlist remains usable.
- Account mutations may be queued only if conflict behavior is explicit; otherwise fail locally with a retry action.
- Outbound affiliate generation requires network unless a still-valid, previously validated destination is available.
- Curator draft editing may preserve local unsaved text, but publishing/workflow state requires server confirmation.
- Never claim that a submission, approval, broadcast, or order pull succeeded while offline.

---

## 16. Validation and state machines

### 16.1 Product workflow

Draft → Pending → Approved

Draft → Pending → Rejected → Pending

Administrators may unpublish or delete according to moderation policy.

Rules:

- Public reads include Approved only.
- Curator edits Draft and Rejected owned products.
- Pending is review-locked.
- Approved is curator-locked.
- Rejection requires a note.
- Approval and its public timestamp are atomic.

### 16.2 Campaign workflow

Draft → Scheduled → Published → Archived

Draft → Published → Archived

Rules:

- Only approved products are members.
- Scheduled and Published content is locked from casual membership edits.
- Scheduled transitions are backend-driven.
- Public route exposes only valid public states.

### 16.3 Notification workflow

Queued → In-app created → Device pending, optional → Sent or Failed

In-app read state is independent from whether a device notification was delivered.

### 16.4 Affiliate order workflow

External order statuses are normalized but source history remains available. Estimated commission may later settle or become invalid; the UI must never treat estimated earnings as final.

### 16.5 Validation boundaries

Apply validation at all three relevant layers:

- Flutter: immediate usability and form feedback.
- Database: types, constraints, relationships, and row-level security.
- Backend function: authorization, external input, allowlists, secret-backed operations, and cross-record business rules.

Client validation improves experience but never replaces backend validation.

---

## 17. Security and privacy requirements

### Secrets

Only public configuration belongs in Flutter. Keep the following server-side:

- AliExpress application secret.
- Database service credential.
- Direct database connection string.
- AI provider credentials.
- Translation provider credentials.
- Administrator identity credentials.

### Row-level security

Enable row-level security for exposed application tables. Policies should be narrow and ownership-based. Public product policies always include Approved status.

### External URLs

- HTTPS only.
- Allowlisted AliExpress and media hosts.
- No embedded username/password.
- No unexpected port.
- Bounded redirects with destination revalidation.
- Outbound links validated after they are returned by an external API.

### Service-level authority

Operations using unrestricted database authority must:

- Authenticate caller where required.
- Check active profile and role.
- Validate input.
- Limit affected records.
- Return safe, bounded errors.
- Avoid leaking secrets or raw provider responses.

### Media

- Validate MIME type from content, not only file extension.
- Bound download and upload size.
- Prevent private-network access.
- Scope storage writes by product and authorized owner.
- Preserve originals for non-destructive edits.

### Events and attribution

- Use anonymous session identifiers rather than unnecessary personal information.
- Keep device tokens scoped to their owner.
- Do not expose other users’ saved lists, alerts, or notifications.
- Validate all notification deep links.

### Account administration

- Do not let administrators demote themselves accidentally.
- Disabled accounts lose protected access through backend checks.
- Recovery links are sensitive and short-lived.

---

## 18. Error, loading, and empty-state system

### Initial loading

Use skeletons that preserve the eventual composition:

- Product-card rectangles for grids.
- Hero, gallery, price, and text blocks for Product detail.
- Summary-card and row skeletons for dashboards.

### Action loading

Use a local spinner or progress label inside the action that started the work. Disable duplicate submissions without disabling unrelated reading or navigation.

### Inline errors

An error card should include:

- Plain-language summary.
- Whether existing content is still usable.
- Retry action where safe.
- A support/run identifier only on operational screens.

### Form errors

- Place beside the relevant field.
- Keep entered values.
- Focus or scroll to the first blocking error after submission.
- Separate blockers from warnings.

### Empty states

Every empty state should explain:

1. What is empty.
2. Why it might be empty.
3. The most useful next action.

Examples:

- Shortlist: use the bookmark on a product.
- Curator products: import the first product.
- Trending: fills as shoppers tap through.
- Product history: appears after synchronization.
- Review queue: no submissions are waiting.

### Partial success

Bulk import, synchronization, cleanup, translation, and order pull must report successes, skips, and failures separately. Never collapse a partially successful operation into a generic red failure.

---

## 19. Localization and formatting

### Language

- Application language and catalog-content language are related but distinct.
- Use the best available requested translation.
- Fall back to the default Arabic content, then a preserved English source where appropriate.
- Keep unsupported or missing translations explicit in editing tools.

### Right-to-left

Mirror:

- Page flow.
- Text alignment.
- Navigation drawers and persistent sidebar.
- Directional arrows.
- Breadcrumb direction.
- Media-row controls where their meaning is directional.

Do not mirror:

- Product imagery.
- Numbers.
- Coupon codes.
- URLs.
- Universal media playback symbols.

### Currency

- Use the user-selected display currency.
- Use locale-aware grouping and decimal rules.
- Preserve the currency code where symbols are ambiguous.
- Do not assume selected currency identifies the ship-to country.

### Dates and time

- Shopper relative times use the selected language.
- Operational pages may show precise date/time with timezone.
- Scheduled reports store an IANA timezone.
- Promotion end times distinguish Today, upcoming days, and Expired.

### Units

Store canonical values and units. Localize labels and formatting without converting blindly when the template or product does not define a safe conversion.

---

## 20. Flutter implementation boundaries

This section intentionally defines architecture responsibilities without referring to the source application’s framework.

### Presentation layer

- Screen widgets and responsive composition.
- Design tokens and reusable visual primitives.
- Accessibility semantics.
- Local form state and animation.

### Application layer

- Session restoration.
- Role-aware navigation.
- Screen view models/controllers.
- Pagination and filter state.
- Optimistic mutations with rollback.
- Deep-link and shared-URL orchestration.
- Preference changes and guest-save merge.

### Domain layer

- Product, category, collection, campaign, curator, notification, watchlist, saved-search, analytics, and workflow models.
- Explicit value types for:
  - PositiveFeedbackPercentage.
  - ThirtyDayOrderCount.
  - CuratorScore.
  - Money.
  - CountryCode.
  - CurrencyCode.
  - ProductStatus.

Distinct types reduce the risk of displaying feedback as a rating or mixing market contexts.

### Data layer

- Authentication repository.
- Catalog repository.
- Curator workflow repository.
- Administrator repository.
- Affiliate and live-market repository.
- Notification/monitoring repository.
- Preferences and local shortlist storage.
- Typed backend-function client.
- Database read-model client.
- Cache and connectivity policy.

### Environment configuration

Flutter may receive public backend URL/key and non-secret feature flags through environment-specific configuration. Server secrets remain absent from build artifacts, logs, crash reports, and analytics.

### Model generation

Generate or maintain typed JSON/database-function models from stable contracts where practical. Unknown enum values should degrade safely instead of crashing an old client after a backend addition.

---

## 21. Migration and parity requirements

### 21.1 Preserve backend identities

- Reuse authentication users and profile identifiers.
- Reuse product, category, collection, campaign, tag, and notification identifiers.
- Do not generate new slugs unless a record is being intentionally changed.
- Preserve editor revisions and workflow timestamps.

### 21.2 Preserve deep links

Existing public product, category, collection, campaign, and curator links should continue to resolve. If the Flutter shell uses a new internal route shape, map old external URLs at the link boundary.

### 21.3 Preserve local behavior deliberately

Guest preferences, recent searches, and shortlist data are device-local. A migration plan must decide whether an in-place application upgrade can read and transform the old local records. If not, disclose the reset risk before release.

### 21.4 Preserve trust semantics

Release is blocked if any migrated surface:

- Shows positive feedback as stars.
- Calls Orders · 30 days reviews.
- Blends source feedback with curator score.
- Claims a buy tap is an order.
- Shows estimated commission as settled.

### 21.5 Preserve localization

- Arabic layout and content must be tested on every primary journey.
- Mixed Arabic/English titles and codes must remain readable.
- Existing translation maps must not be lost during model conversion.
- Supported-language configuration remains backend-driven.

### 21.6 Preserve market context

Country, currency, campaign, and placement must survive:

- Product-card → Product detail.
- Campaign → Product detail → outbound click.
- Notification → Product detail.
- Search/filter → Product detail → Back.

### 21.7 Preserve server authority

Do not replace existing database functions with a set of uncoordinated client writes. Do not copy signing code or service credentials into the application. Do not relax row-level security to simplify a Flutter query.

### 21.8 Recommended rollout

1. Validate authentication and role gates.
2. Ship read-only public catalog parity internally.
3. Validate localization, RTL, currency, and ship-to context.
4. Add shortlist, follows, notifications, saved searches, and watchlists.
5. Validate outbound affiliate generation and event deduplication.
6. Add curator ingest and editing with revision conflicts.
7. Add administrator moderation and safety-critical media tools.
8. Add analytics and operational surfaces.
9. Run dual-client parity checks against the same backend records.
10. Release gradually while watching authentication errors, function failures, outbound-link generation, and workflow status mismatches.

---

## 22. Acceptance checklist

### Product identity

- [ ] Lookta is described as curated discovery, not a store.
- [ ] There is no in-app cart or checkout.
- [ ] Every purchase action clearly opens AliExpress.
- [ ] Affiliate disclosure is visible near the outbound action.

### Trust

- [ ] Positive feedback is a percentage and never stars.
- [ ] Orders · 30 days is never labeled reviews.
- [ ] Curator score is separately labeled and styled.
- [ ] Estimated and settled affiliate values are separate.

### Shopper

- [ ] Home, Explore, Search, Category, Collection, Campaign, Curator, Product detail, Shortlist, Profile, Notifications, Saved searches, and Watchlists match the described states.
- [ ] Guest saves work without forced sign-in.
- [ ] Guest saves merge after sign-in.
- [ ] Search state and scroll position survive a Product detail round trip.
- [ ] Product detail remains useful if live modules fail.
- [ ] Ship-to country and currency are independent.

### Authentication

- [ ] Shared AliExpress URL survives sign-in.
- [ ] Protected deep link resumes after sign-in.
- [ ] Recovery handles loading, expiry, validation, and success.
- [ ] Role menus appear only after a fresh authorized profile is known.

### Curator

- [ ] Ingest accepts only safe source URLs.
- [ ] Affiliate destinations are generated or validated on the backend.
- [ ] Draft create is atomic.
- [ ] Editor revision prevents silent overwrite.
- [ ] Pending and Approved products are locked for curator edits.
- [ ] Submission blockers and warnings are distinct.
- [ ] Crop edits preserve original media.
- [ ] Generated content and images require review.

### Administrator

- [ ] Approval/rejection is atomic and role-protected.
- [ ] Rejection note reaches the curator.
- [ ] Bulk destructive actions require confirmation.
- [ ] Media health scan never deletes during discovery.
- [ ] Cleanup rechecks references and uses two confirmations.
- [ ] Removing the final image unpublishes/rejects the product safely.
- [ ] Self-role change and self-deactivation are blocked.
- [ ] Operational jobs report partial results.

### Backend

- [ ] RLS is enabled and tested for anonymous, shopper, curator, and administrator access.
- [ ] Public reads return Approved products only.
- [ ] No server secret exists in the Flutter package.
- [ ] External URLs and redirects are allowlisted and revalidated.
- [ ] Event writes are idempotent or deduplicated.
- [ ] Scheduled jobs operate without an active client.
- [ ] Cached market data includes freshness context.
- [ ] Frozen snapshots are not silently overwritten.

### Localization and UX

- [ ] Arabic and right-to-left navigation are complete.
- [ ] Touch targets and spoken labels are accessible.
- [ ] Skeletons match final layouts.
- [ ] Empty states provide a next action.
- [ ] Optimistic actions roll back on failure.
- [ ] Destructive actions communicate impact.
- [ ] Wide and compact navigation patterns are both tested.

---

## 23. Final product rule

Every screen should answer three questions clearly:

1. **Why is this product or tool here?**
2. **Which information is Lookta’s editorial judgment, and which came from AliExpress?**
3. **What will happen when the user takes the primary action?**

If the interface preserves those distinctions, Lookta remains a trustworthy curated discovery product across the Flutter rebuild.
