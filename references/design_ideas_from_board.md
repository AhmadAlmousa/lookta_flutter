# Design-board features not yet in Lookta

- **Assessment date:** 17 August 2026
- **Source:** the Claude Design project *Material 3 expressive redesign*
  (`references/Material 3 expressive redesign/`, board file
  `Lookta M3 Expressive.dc.html`), five screens: home, product detail,
  explore/search, workspace, product editor.
- **Scope:** discovery only. This document records what the board offers that
  the application does not. No application, database, or Edge Function code was
  changed to produce it.
- **Related work:** the board's *arrangement* has already been applied to all
  five screens — see the 17 August 2026 entry in `plan.md`. What follows is the
  remainder: features and flows, not layout.

## Executive conclusion

Sixteen board affordances have no counterpart in the application. Three of them
need no new data at all — the value is already parsed or already computed and
simply never reaches a screen. Four more are wiring over RPCs that exist. The
rest need product decisions, new read models, or provider permissions Lookta
does not hold.

Two board choices are deliberately **not** worth copying, and are recorded at
the end so the decision is not re-litigated later.

## 1. Already have the data — it is only unshown

The cheapest three. Each is a value the system already holds.

| # | Board affordance | What exists today | What is missing |
| --- | --- | --- | --- |
| 1 | Shipping row "يُشحن من الرياض" | `LiveMarket.shipFromCountry` is parsed at `lib/features/catalog/domain/market_context.dart:98` | The field is rendered **nowhere in the application**. `ProductDeliveryModule` shows the estimate, the freight, and the observation time, and drops the dispatch origin on the floor. |
| 2 | Review queue led by "٢ منتجات تجاوزت مهلة المراجعة" | `AdminProduct.waitingFor`; `ReviewQueueTile` prints `waitingForHours` | Nothing anywhere says *too long*. A wait is stated as a fact, never as a breach. Needs a threshold and a banner, no new data. |
| 3 | Curator card reading "منسّقة إلكترونيات · ٤٨ منتجاً" with a **Follow** button | `EditorialDestination` already carries `productCount` and `isFollowing`; the follow action is live on `/creator/:id` | `CuratorSummary` on the product page carries only `id`, `displayName`, `avatarUrl`. Following is unreachable from the surface where a shopper decides they trust someone. |

## 2. Real flow gaps

Board flows with no equivalent. Effort is in the client except where noted.

4. **Inline approve / return from the review queue.** The board decides on the
   card — اعتماد and إعادة sit on the row. Lookta always opens the full review
   page first. The mutations already exist: bulk approve and return work from
   `/admin/products`. This is wiring, not backend.
5. **Condition filter (new / used).** No `condition` concept exists anywhere in
   the domain. The board makes it a primary filter band above price.
6. **Free-shipping-only filter, with a live match count.** The board shows
   "١٤١ منتجاً مطابقاً" beside the toggle *before* the filter is applied;
   Lookta counts only after. Note this one is **not** purely client work: free
   shipping is live provider data rather than catalogue data, so a server-side
   predicate over it is a real design question, not a new column.
7. **Home category chips that filter in place.** The board's chips re-filter
   the home feed and keep the shopper on it. Lookta's navigate away to a
   category page. This is the clearest flow difference of the five screens.

## 3. Business features that are genuinely absent

8. **Discount as a number.** The board's home hero card carries a "−٣٥٪" badge
   and the product dock shows ١٨٩ ر.س struck through from ٢٩٠ ر.س. Lookta has
   `snapshotPrice` and a five-percent-threshold price-drop badge, but no
   percentage anywhere and no compare-at price on the action dock. The board's
   *editor* carries the other half of this — a "قبل الخصم" field — where
   `CuratorProduct` has a single `price`.
9. **Curator attribution on a card.** "اختارتها منال · ٣٤٢ نقرة اليوم" — who
   chose this, and how much traction it has today. Lookta's cards carry a
   curator *rating* but never the curator's name and never a live click count.
10. **The curator's own trend.** The board leads the workspace with
    "٨٬٤٢٠ · +١٨٪ عن الفترة السابقة" and gives each product its share of the
    total ("٢٨٪"). `CuratorReach` has neither a previous-period figure nor a
    share. Administrator analytics has growth; the curator's own panel does
    not.
11. **Platform pulse.** "الأنشط تصنيفاً — إلكترونيات، ٣٤٪ من النقرات" and
    "الرائج عامّةً — مكنسة سيارة، +٢١٢٪ هذا الأسبوع". Nothing computes a
    most-active category or a rising product for the workspace.
12. **Search within the tools list.** The board's Tools tab opens with a
    "ابحث في الأدوات" field. Lookta puts twenty-six administrator destinations
    behind a drawer with no search at all.
13. **Live affiliate-link verification in the editor.** The board runs an
    ambient "جارٍ التحقّق من رابط الإحالة…" banner while the curator works.
    Lookta validates on ingest and again on submit, and never as running
    feedback in between.
14. **Barcode scan** on the creation menu. Nothing in the application.
15. **Workspace bottom navigation** (العمل / الطابور / الإحصاءات / حسابي). The
    workspace uses a rail and a drawer only, so a curator on a phone has no
    one-tap route between their work, the queue, and their figures.
16. **Workspace content tabs** (نظرة عامة / الأدوات / الطابور). Recorded for
    completeness and already noted in `plan.md` as deliberately skipped:
    Lookta's workspace sections are routes rather than tabs, so the destination
    list remains the navigation surface. Revisit only together with item 15,
    which is the same question asked from the other side.

## 4. Board choices deliberately not copied

Recorded so they are not re-opened as oversights.

- **Trust indicators as a progress card.** The board shows three signals and
  draws positive feedback as a filled card with a bar. Lookta shows four, with
  the marketplace rating fused to its own sample size — an average without the
  number of buyers behind it is the form of that figure that misleads. The
  board's layout would drop a signal and split the pair.
- **The editor's 104-pixel media strip.** Lookta's gallery is a keyboard- and
  screen-reader-operable list carrying hero, hide, crop, and reorder per image.
  The strip expresses none of them.

## Suggested order

Items **1, 2, 3 and 4** first: the highest ratio of flow improvement to effort,
all four being interface over data or mutations that already exist. Item 7 next
if the home feed's flow is the priority, since it changes how the whole first
screen is used. Items 8–11 need read-model or schema work and should be scoped
against `plan.md`'s parity backlog rather than taken piecemeal.
