Lookta — Product Vision & Development Brief

1. Project Overview

Develop a premium, cross-platform mobile application called Lookta (لقطة), derived from the Arabic expression for a great find or a worthwhile catch, while also playing on the English word "look."

Lookta is a human-curated product discovery platform that showcases interesting, innovative, practical, unusual and trending products from online marketplaces, initially AliExpress, monetized through affiliate links.

This is a passion project developed and operated by a single individual. Profit maximization is not the primary objective. The priority is creating an exceptional, enjoyable, performant and visually distinctive product discovery experience.

Users should want to open Lookta even when they have no intention of purchasing anything.

Lookta is not an e-commerce marketplace, a conventional online store, a dropshipping business or an automated affiliate catalogue. Think of it as an interactive, personalized lifestyle and product discovery magazine.

2. Core Principles

- Human curation over automated product aggregation.
- Quality over quantity.
- Exceptional UI/UX as a primary differentiator.
- Effortless, entertaining and personalized discovery.
- Minimal friction for both users and the curator.
- Fast, responsive and resource-efficient operation.
- Low operational and infrastructure costs.
- Privacy-conscious by design.
- Minimal framework and vendor lock-in.
- Maintainability by a single developer using AI coding agents.

3. Technology Stack

Mobile Frontend

- Flutter and Dart for iOS and Android.
- Riverpod for state management.
- go_router for navigation.
- Drift/SQLite for local persistence and offline caching.
- OpenAPI-generated, type-safe Dart API client.
- Impeller rendering engine on supported platforms.
- Widgetbook for isolated UI component development.
- Native Flutter animation APIs as the foundation of the motion system.
- flutter_animate, animations and Rive where appropriate.

Maintain a single cross-platform codebase while respecting platform-specific interaction conventions.

Backend

Use Go to develop a lightweight, performant and modular backend.

Preferred technologies:

- Chi — HTTP routing.
- Huma — typed REST APIs, validation and OpenAPI specification.
- PostgreSQL — primary database.
- pgx — PostgreSQL connectivity.
- sqlc — type-safe SQL query generation.
- Goose — database migrations.
- River — durable PostgreSQL-backed background jobs.
- PostgreSQL full-text search and pg_trgm — search functionality.
- pgvector — optional future semantic search capabilities.
- slog — structured logging.
- OpenTelemetry — observability where justified.

Prefer standard Go libraries whenever practical. Avoid unnecessary abstractions, heavy frameworks and excessive dependencies.

Administration

Develop a responsive, lightweight web-based administration dashboard. SvelteKit or Flutter Web may be considered based on implementation complexity, performance and maintainability.

Infrastructure

- Self-hosted backend on Unraid.
- Docker-based deployment.
- Cloudflare Tunnel for external connectivity.
- Cloudflare CDN for public cacheable content.
- Local or S3-compatible object storage, with optional Cloudflare R2.
- GitHub Actions for CI/CD.
- Automated database backups and documented restoration procedures.

Avoid Redis, Elasticsearch, Kafka, Kubernetes and microservices unless justified by measured requirements.

4. System Architecture

Adopt a modular monolith architecture with clear domain boundaries.

Suggested backend modules:

- Product catalogue
- Marketplace integrations
- Product imports
- Editorial content management
- Collections
- Discovery feed
- Personalization
- Search
- Price tracking
- User preferences
- Bookmarks
- Notifications
- Analytics
- Background processing

Use a monorepo containing the mobile application, backend, administration dashboard, generated API client, API contracts, infrastructure configuration and project documentation.

Maintain separation between transport, application logic and persistence without introducing unnecessarily elaborate Clean Architecture layers.

The OpenAPI contract should be the source of truth for client-server communication. Automate Dart client generation and API compatibility checks.

5. Visual Identity and Design Philosophy

The application must feel exceptionally polished, sharp, modern, precise and sophisticated.

Draw inspiration from the editorial presentation of premium lifestyle magazines, the visual discipline of Apple and Nothing, the fluid interactions of Airbnb, the precision of Linear and the discovery experience of Pinterest.

Use these references for design principles rather than directly reproducing existing interfaces.

Desired Visual Characteristics

- Strong typographic hierarchy.
- Exceptionally precise alignment.
- Restrained use of color.
- Generous but purposeful whitespace.
- Large, beautiful product imagery.
- Editorial and asymmetric compositions.
- Clean, uncluttered surfaces.
- Subtle layering and depth.
- Consistent, refined iconography.
- Balanced information density.
- Carefully designed light and dark themes.

Consider a warm monochromatic palette with a distinctive energetic accent, such as coral or tangerine. Treat this as an initial direction rather than a mandatory final palette.

Avoid:

- Generic Material Design appearance.
- Conventional e-commerce templates.
- Excessive gradients and shadows.
- Excessive rounded rectangles and pill-shaped containers.
- Unnecessary badges and decorative text.
- Overused glassmorphism.
- Aggressive sales banners.
- Visual clutter.
- Fake urgency and manipulative purchasing patterns.

The interface should feel intentionally designed rather than assembled from standard framework widgets.

6. Custom Design System

Develop a dedicated, reusable Lookta design system rather than relying on the default appearance of Flutter Material components.

Use Material and Cupertino primitives where appropriate, with extensive customization.

Establish centralized design tokens covering:

- Semantic color roles
- Typography
- Font weights and line heights
- Spacing
- Layout grids
- Border radii
- Elevation
- Iconography
- Animation durations
- Easing curves
- Spring physics
- Haptic feedback

Consider Geist, Inter or Manrope for Latin typography, with a compatible high-quality Arabic typeface.

Use a consistent spacing scale based on a 4-point grid.

All application screens must consume the shared design system. Avoid arbitrary, screen-specific styling decisions.

Build reusable components for product cards, collection tiles, navigation, filtering, editorial sections, buttons, loading states, empty states and error states.

Develop and review these components independently using Widgetbook.

Support localization, RTL layouts, dynamic text sizing, accessible contrast and reduced-motion preferences from the architectural level.

7. Motion and Interaction Design

Motion design is a first-class requirement, not an afterthought.

Develop a coherent motion language that feels natural, responsive, tactile and precise.

Motion Principles

- Motion should communicate spatial relationships and state changes.
- Transitions must feel continuous rather than disconnected.
- Gestures should remain responsive and interruptible.
- Animations should never unnecessarily delay user actions.
- Use carefully calibrated springs and easing curves.
- Favor subtle, intentional microinteractions over excessive decoration.
- Respect accessibility and reduced-motion settings.

Signature Interactions

Implement and refine the following experiences:

1. Shared-element product transitions, where a product image expands seamlessly from its card into the detail screen and returns to its original position when navigating back.
2. Gesture-responsive product cards with subtle press compression.
3. Animated bookmark interactions with restrained spring motion and appropriate haptic feedback.
4. Smooth category and filter selection transitions.
5. A custom navigation bar with fluid selection indicators.
6. Gesture-aware bottom sheets with natural settling behavior.
7. Scroll-driven header expansion and collapse.
8. Restrained parallax effects in selected editorial sections.
9. Image loading transitions without abrupt layout changes.
10. Animated empty states and selective branded animations.
11. Fluid swipe-based product discovery.

Initial Motion Tokens

Interaction| Suggested duration
Press feedback| 70–100 ms
Selection changes| 150–200 ms
Bookmark animation| 160–220 ms
Image reveal| 180–250 ms
Tab transition| 200–250 ms
Bottom sheet| 280–350 ms
Shared-element transition| 300–400 ms

These are starting points and must be refined through testing.

Use native Flutter animation primitives for regular UI interactions. Use Rive selectively for complex interactive vector animations, branded moments and illustrations.

8. Application Navigation

Initially organize the application around four primary destinations:

Discover

The main personalized, editorial discovery feed.

Support configurable sections such as:

- Find of the day
- New arrivals
- Editor's picks
- Trending this week
- Hidden gems
- Budget finds
- Personalized recommendations
- Themed collections
- Recently discovered products

Avoid a monotonous, continuous grid.

Support different predefined presentation formats:

- Full-width editorial features
- Asymmetric masonry grids
- Horizontal product carousels
- Mixed-size product grids
- Collection previews
- Compact product lists

Allow the backend to configure feed sections, ordering and content without requiring an application update.

Explore

Provide discovery through:

- Categories
- Tags
- Collections
- Search
- Price ranges
- Product attributes
- Popular and trending finds

Categories should reflect users' interests rather than formal retail classifications.

Saved

Provide:

- Bookmarked products
- Personal collections
- Recently viewed products
- Optional price-drop alerts
- Shareable collections in later releases

You

Provide:

- Interest preferences
- Country and currency settings
- Notification preferences
- Appearance settings
- Optional account management

Do not require registration to browse or use basic discovery features.

9. Product Detail Experience

Product details must be editorial rather than a reproduction of marketplace listings.

Include:

- Large, high-quality image gallery
- Clean, human-readable product title
- Indicative price
- Editorial description
- A distinctive “Why we picked it” section
- Relevant product attributes
- Available marketplace rating and sales information
- Bookmark and share actions
- Related finds
- Clear affiliate disclosure
- Prominent marketplace link

Prices and availability must be contextualized by region, currency and last update where necessary.

Clearly distinguish curator recommendations from verified marketplace information. Do not imply that a product was personally tested unless it actually was.

Purchasing takes place on the marketplace, not within Lookta.

Do not implement carts, checkout, payment processing or order management.

10. Discovery and Personalization

Initially implement lightweight, deterministic recommendations rather than expensive AI-powered recommendation services.

Consider signals such as:

- Explicit user interests
- Category preferences
- Product views
- Bookmarks
- Skipped products
- Outbound clicks
- Editorial priority
- Popularity
- Freshness
- Product diversity

Keep ranking weights configurable and prevent the feed from becoming repetitive.

Where practical, maintain personalization data locally to reduce backend overhead and preserve privacy.

Consider semantic search, product embeddings and similarity recommendations in subsequent phases.

Surprise Me

Introduce an optional interactive discovery mode where users can rapidly explore interesting products through gestures.

Users should be able to save, skip or inspect products. The experience should feel playful and fluid without making users perform unnecessary actions.

11. Product Curation and Administration

The curator's workflow is critically important.

The objective is to minimize manual effort required to publish a product, ideally requiring less than 30 seconds of curator interaction for an ordinary listing.

Support the following workflow:

1. Paste or share an AliExpress product URL.
2. Resolve the product through authorized marketplace APIs or supported import mechanisms.
3. Retrieve available product metadata.
4. Detect existing or duplicate listings.
5. Suggest an improved title, concise description, categories and tags.
6. Allow the curator to select images and edit editorial content.
7. Generate or validate the affiliate link.
8. Publish immediately or save as a draft.

Support native Android and iOS share integration so products can be imported directly while browsing AliExpress.

The administration dashboard should also support:

- Product management
- Draft queues
- Scheduled publishing
- Collections
- Categories and tags
- Homepage configuration
- Featured product management
- Product availability monitoring
- Price refresh scheduling
- Affiliate link management
- Basic analytics
- Background job status

Do not automatically publish unreviewed AI-generated listings.

12. Marketplace Integration

AliExpress is the initial marketplace.

Use authorized affiliate APIs wherever available for:

- Product details
- Product metadata
- Affiliate link generation
- Availability
- Prices
- Trending product suggestions
- Product discovery

Confirm API eligibility, affiliate terms, permitted mobile promotion channels and product content usage rights.

Handle API credentials exclusively on the backend.

Implement marketplace-specific integrations behind a clean interface so additional marketplaces can be introduced later without restructuring the core catalogue.

Separate editorial products from individual marketplace offers.

13. Data Model

Consider the following core entities:

- Product
- ProductOffer
- Marketplace
- ProductMedia
- Category
- Tag
- Collection
- CollectionItem
- FeedSection
- ImportDraft
- PriceSnapshot
- UserPreference
- SavedProduct
- InteractionEvent
- NotificationSubscription

Account for:

- Multiple marketplace offers per product
- Product variants
- Regional pricing and availability
- Currency
- Affiliate links
- Original editorial content
- Publication status
- Product deduplication
- Media attribution
- Data freshness
- Future localization

Use PostgreSQL-native capabilities where beneficial.

Do not prematurely implement complex data models for speculative features.

14. AI-Assisted Curation

Use AI primarily to improve curator productivity.

Potential applications:

- Cleaning marketplace product titles
- Generating concise descriptions
- Automatic categorization
- Tagging
- Duplicate detection
- Suggesting themed collections
- Summarizing available product reviews
- Translation
- Semantic search
- Similar product detection

Design AI integrations behind replaceable provider interfaces.

Allow future integration with locally hosted models through Ollama on Unraid where hardware permits.

AI-generated content must be reviewable and must not invent product specifications, quality claims or personal testing experiences.

15. Performance Requirements

Performance is a core product requirement.

Target smooth rendering at the device's supported refresh rate, including 120 Hz on capable devices.

Prioritize:

- Local-first feed loading
- Fast cold starts
- Immediate visual feedback
- Appropriately sized image decoding
- Image caching
- Lazy list and grid rendering
- Cursor-based pagination
- Selective prefetching
- Optimistic bookmarking
- Efficient widget rebuilds
- CDN-based asset delivery
- Stable layout during image loading
- Offline access to previously cached products

Use Flutter DevTools to profile CPU usage, memory, frame rendering and animation performance.

Test on physical midrange devices in addition to flagship devices.

Avoid performance claims based solely on debug-mode behavior or theoretical benchmarks.

16. Infrastructure Resilience

The backend will initially run on an Unraid home server.

Design the public discovery experience to remain functional during temporary backend outages where practical.

Consider publishing versioned, pre-generated public feed snapshots to Cloudflare R2 or another CDN-backed storage service.

The application should:

- Serve cached content immediately.
- Refresh content asynchronously.
- Handle temporary server unavailability gracefully.
- Preserve local bookmarks.
- Display stale data transparently.
- Avoid blocking the interface on nonessential network requests.

Dynamic user-specific services may require backend availability, but basic product discovery should be as resilient as possible.

17. Security, Privacy and Compliance

Implement:

- Secure administrative authentication.
- Appropriate authorization boundaries.
- Input validation.
- API rate limiting.
- Secure secrets management.
- Safe marketplace URL import and validation.
- Protection against server-side request forgery.
- Database backups.
- Minimal and privacy-conscious analytics.
- Optional consumer authentication.

Ensure the application provides genuine independent utility and original editorial value beyond affiliate referrals.

Review Apple App Store and Google Play requirements concerning affiliate applications, minimum functionality, third-party content and disclosures.

18. Development Methodology

Do not immediately begin by implementing every feature.

Follow an incremental development approach.

Phase 1 — Design System and UI Prototype

- Establish the visual identity.
- Build the custom design system.
- Set up Widgetbook.
- Develop reusable UI components.
- Implement all main screens using realistic mock data.
- Refine animations, transitions, loading states and gestures.
- Validate the visual experience on physical mobile devices.

The prototype must be fully navigable before backend integration.

Phase 2 — Backend Foundation

- Establish the Go project and modular architecture.
- Configure PostgreSQL and migrations.
- Implement typed APIs and OpenAPI generation.
- Generate the Dart API client.
- Develop the core catalogue, collections and discovery APIs.
- Implement the administration dashboard.
- Establish Docker deployment and CI/CD.

Phase 3 — Functional MVP

- Integrate the Flutter application with the backend.
- Implement the product import and publishing workflow.
- Implement affiliate links.
- Enable search, categories, collections and bookmarks.
- Implement offline caching.
- Establish CDN delivery.

Phase 4 — Retention and Intelligence

- Personalized discovery.
- Daily featured products.
- Surprise Me.
- Mobile share-based imports.
- AI-assisted enrichment.
- Notifications.
- Background product updates.

Phase 5 — Future Enhancements

- Price history.
- Price-drop alerts.
- Semantic search.
- Similar products.
- Community submissions.
- Additional marketplaces.
- Shareable public collections.

19. Engineering Standards

Maintain:

- Clear, idiomatic Go and Dart code.
- Consistent project conventions.
- Strong typing.
- Explicit API contracts.
- Automated unit and integration tests.
- Flutter widget and golden tests.
- Database migration tests.
- Performance regression testing where feasible.
- Reproducible development environments.
- Minimal unnecessary dependencies.
- Documented architecture decisions.

Create and maintain an AGENTS.md file that captures project conventions, architectural constraints, design standards and expectations for future AI coding agents.

Prefer straightforward solutions. Avoid speculative abstractions and premature optimization.

20. Initial Assignment

Before implementing the application:

1. Review this brief and identify architectural gaps, contradictions and potential risks.
2. Propose a refined technical architecture and repository structure.
3. Select suitable dependencies and justify major technology decisions.
4. Define the initial design system and motion language.
5. Outline the primary screens and user journeys.
6. Propose an incremental implementation roadmap.
7. Identify decisions that require my approval.
8. Document the agreed project vision and requirements in PROJECT.md.

Prioritize the interactive UI prototype as the first major deliverable.

The final product should not look or feel like a typical AI-generated Flutter application. It should demonstrate exceptional attention to typography, spacing, visual consistency, interaction design, motion quality and performance.

Above all, make Lookta an application that is genuinely enjoyable to explore.
