// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Lookta';

  @override
  String get home => 'Discover';

  @override
  String get explore => 'Explore';

  @override
  String get likes => 'Saved';

  @override
  String get profile => 'You';

  @override
  String get search => 'Search';

  @override
  String get navigationMenu => 'Primary navigation';

  @override
  String get searchHint => 'Find Lookta';

  @override
  String get heroEyebrow => 'THE LOOKTA EDIT';

  @override
  String get heroTitle => 'Things worth noticing.';

  @override
  String get heroBody =>
      'A smaller, calmer selection of useful objects—chosen with context.';

  @override
  String get exploreEdit => 'Explore the edit';

  @override
  String get todayEdit => 'Today’s edit';

  @override
  String get todayEditBody => 'Four pieces for a softer corner at home.';

  @override
  String get viewAll => 'View all';

  @override
  String positiveFeedback(int value) {
    return '$value% positive feedback';
  }

  @override
  String ordersThirtyDays(int value) {
    return '$value orders · 30 days';
  }

  @override
  String marketplaceRatingWithReviews(String rating, String count) {
    return '$rating / 5 on AliExpress · $count reviews';
  }

  @override
  String marketplaceRatingOnly(String rating) {
    return '$rating / 5 on AliExpress';
  }

  @override
  String marketplaceReviewsOnly(String count) {
    return '$count AliExpress reviews';
  }

  @override
  String curatorRating(String value) {
    return 'Curator rating: $value / 5';
  }

  @override
  String sarPrice(String value) {
    return '$value SAR';
  }

  @override
  String currencyPrice(String value, String currency) {
    return '$value $currency';
  }

  @override
  String priceSemantics(String value) {
    return 'Price: $value';
  }

  @override
  String get priceUnavailable => 'Current price unavailable';

  @override
  String get saved => 'Saved';

  @override
  String get save => 'Save';

  @override
  String get profileGuestTitle => 'Keep Lookta light';

  @override
  String get profileGuestBody =>
      'Browse and save without an account. Sign in when cross-device features matter.';

  @override
  String get profileSignedInTitle => 'You’re signed in';

  @override
  String get signIn => 'Sign in';

  @override
  String get signOut => 'Sign out';

  @override
  String get createAccount => 'Create account';

  @override
  String get language => 'Language';

  @override
  String get theme => 'Appearance';

  @override
  String get arabic => 'Arabic';

  @override
  String get english => 'English';

  @override
  String get systemTheme => 'System';

  @override
  String get lightTheme => 'Light';

  @override
  String get darkTheme => 'Dark';

  @override
  String get buyOnAliExpress => 'View on AliExpress';

  @override
  String get affiliateDisclosure =>
      'Lookta may earn a commission if you buy. Your price is unchanged.';

  @override
  String get editorNote => 'Editor’s note';

  @override
  String get whyItMadeTheEdit => 'Why it made the edit';

  @override
  String get marketSnapshot => 'Market snapshot';

  @override
  String get shippingCalculated =>
      'Shipping is checked before you leave Lookta.';

  @override
  String get productOverviewTab => 'Overview';

  @override
  String get productShippingTab => 'Shipping';

  @override
  String get productTrustTab => 'Trust';

  @override
  String get searchEmpty => 'Try “lamp”, “audio”, “scent”, or “travel”.';

  @override
  String get curatorStudio => 'Curator Studio';

  @override
  String get adminConsole => 'Administrator Console';

  @override
  String get shopperRole => 'Shopper';

  @override
  String get exitAppTitle => 'Leave Lookta?';

  @override
  String get exitAppBody =>
      'You are at the start of the app, so there is nothing further back to go to.';

  @override
  String get exitAppConfirm => 'Leave';

  @override
  String get unavailableTitle => 'This page is not available';

  @override
  String get unavailableBody =>
      'The item may have moved or is no longer part of the public edit.';

  @override
  String get backHome => 'Back home';

  @override
  String get newProduct => 'New product';

  @override
  String get sourceInputTitle => 'Start with the source';

  @override
  String get sourceInputBody =>
      'Paste or share an AliExpress product link. Lookta resolves and validates it on the backend before showing source facts.';

  @override
  String get aliExpressUrl => 'AliExpress URL';

  @override
  String get aliUrlInvalid =>
      'Enter an approved AliExpress HTTPS product link.';

  @override
  String get fetchSource => 'Fetch source';

  @override
  String get sourceFetchFailed => 'The source preview could not be loaded.';

  @override
  String get sourcePreview => 'Source preview';

  @override
  String get sourceTitleMissing =>
      'The provider did not return a source title.';

  @override
  String sourceProductId(String value) {
    return 'Source product ID: $value';
  }

  @override
  String sourceMediaCount(int value) {
    return '$value media candidates';
  }

  @override
  String get humanReviewRequired =>
      'Source data is a starting point. A curator must verify fidelity before submission.';

  @override
  String get retry => 'Retry';

  @override
  String get contentLoading => 'Content is loading';

  @override
  String get imageUnavailable => 'Image unavailable';

  @override
  String get existingContentAvailable =>
      'The rest of this page is still available.';

  @override
  String get catalogLoadFailed => 'The edit could not be refreshed.';

  @override
  String get catalogEmptyTitle => 'No pieces in this edit yet';

  @override
  String get catalogEmptyBody =>
      'Try again later as the curators add new finds.';

  @override
  String get searchNoResultsTitle => 'No approved matches';

  @override
  String get likesLoadFailed => 'Your saved pieces could not be loaded.';

  @override
  String get productLoadFailed => 'This product could not be loaded.';

  @override
  String get browseEditAction => 'Browse the edit';

  @override
  String get browseByMood => 'Browse by mood';

  @override
  String get browseByMoodBody =>
      'A quick way into the edit—choose the feeling, not an endless department.';

  @override
  String get trendingNow => 'Trending in Lookta';

  @override
  String get trendingExplanation =>
      'Most tapped through to buy right now. This reflects outbound interest, not total sales or product quality.';

  @override
  String get trendingEmptyTitle => 'Attention is still gathering';

  @override
  String get trendingEmptyBody =>
      'This view fills as shoppers tap through to buy.';

  @override
  String get promotionEyebrow => 'CURRENT EDITORIAL CAMPAIGN';

  @override
  String get promotionTitle => 'A calmer summer';

  @override
  String get promotionBody =>
      'A bright, breathable group with normal Lookta trust and price semantics.';

  @override
  String get viewCampaign => 'View campaign';

  @override
  String get categories => 'Categories';

  @override
  String get category => 'Category';

  @override
  String get collection => 'Collection';

  @override
  String get campaign => 'Campaign';

  @override
  String get publicCurator => 'Curator';

  @override
  String get all => 'All';

  @override
  String get categoriesEmptyTitle => 'No public categories yet';

  @override
  String get categoriesEmptyBody =>
      'The edit remains available while its category guide is prepared.';

  @override
  String productCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count published products',
      one: '1 published product',
      zero: 'No published products',
    );
    return '$_temp0';
  }

  @override
  String tagFilter(String tag) {
    return 'Tagged: $tag';
  }

  @override
  String get filters => 'Filters';

  @override
  String get clearFilters => 'Clear filters';

  @override
  String get applyFilters => 'Apply filters';

  @override
  String get filterNoResultsBody =>
      'No approved pieces match this filter yet. Clear it to see the full edit.';

  @override
  String get recentSearches => 'Recent searches';

  @override
  String get clear => 'Clear';

  @override
  String get sort => 'Sort';

  @override
  String get sortTrending => 'Trending';

  @override
  String get sortNewest => 'Newest';

  @override
  String get sortPriceLow => 'Price: low to high';

  @override
  String get sortPriceHigh => 'Price: high to low';

  @override
  String get sortCuratorRating => 'Curator rating';

  @override
  String get priceRange => 'Price range';

  @override
  String get minimumPrice => 'Minimum';

  @override
  String get maximumPrice => 'Maximum';

  @override
  String get minimumCuratorRating => 'Minimum Curator rating';

  @override
  String get any => 'Any';

  @override
  String get tag => 'Tag';

  @override
  String queryContext(String query) {
    return 'Query “$query”';
  }

  @override
  String filterContext(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count filters',
      one: '1 filter',
    );
    return '$_temp0';
  }

  @override
  String noResultsFor(String context) {
    return 'No approved pieces match $context. Your text and filters are preserved.';
  }

  @override
  String resultCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count results',
      one: '1 result',
      zero: 'No results',
    );
    return '$_temp0';
  }

  @override
  String get moreResultsFailed => 'More results could not be loaded.';

  @override
  String get loadMore => 'Load more';

  @override
  String get categoryFilters => 'Category filters';

  @override
  String get follow => 'Follow';

  @override
  String get following => 'Following';

  @override
  String get followSyncFailed => 'The follow could not be synchronized.';

  @override
  String get editorialEmptyTitle => 'Nothing published here yet';

  @override
  String get categoryEmptyBody =>
      'This valid category has no published products yet.';

  @override
  String get collectionEmptyBody =>
      'This collection currently has no published products.';

  @override
  String get campaignEmptyBody =>
      'This campaign has no active published products.';

  @override
  String get curatorEmptyBody => 'This curator has no published finds yet.';

  @override
  String get campaignUnavailableBody =>
      'This campaign may not have started, may have ended, or is no longer public.';

  @override
  String get likesSyncFailed =>
      'Your saved change could not be synchronized and was rolled back.';

  @override
  String get shippingCountry => 'Ship to';

  @override
  String get displayCurrency => 'Display currency';

  @override
  String get countrySA => 'Saudi Arabia';

  @override
  String get countryAE => 'United Arab Emirates';

  @override
  String get countryUS => 'United States';

  @override
  String get countryGB => 'United Kingdom';

  @override
  String get roleShopper => 'Shopper';

  @override
  String get roleCurator => 'Curator';

  @override
  String get roleAdministrator => 'Administrator';

  @override
  String get breadcrumbHome => 'Home';

  @override
  String galleryPosition(int index, int total) {
    return 'Image $index of $total';
  }

  @override
  String get galleryInspect => 'View image full screen';

  @override
  String get galleryClose => 'Close image';

  @override
  String get galleryPrevious => 'Previous image';

  @override
  String get galleryNext => 'Next image';

  @override
  String get externalVideo => 'Watch on AliExpress';

  @override
  String get externalVideoNote =>
      'This video plays on AliExpress, not in Lookta.';

  @override
  String soldBy(String shop) {
    return 'Sold by $shop';
  }

  @override
  String get priceDropTitle => 'Lower than when we saved it';

  @override
  String priceDropDetail(String previous, String current) {
    return 'Was $previous, now $current.';
  }

  @override
  String get highlights => 'Highlights';

  @override
  String get prosTitle => 'What works';

  @override
  String get consTitle => 'Worth knowing';

  @override
  String get consAbsent => 'The curator did not record any drawbacks.';

  @override
  String get optionsTitle => 'Options';

  @override
  String get optionsNote =>
      'Exact availability and price can change by destination.';

  @override
  String get optionUnavailable => 'Not available';

  @override
  String get specificationsTitle => 'Specifications';

  @override
  String get specificationYes => 'Yes';

  @override
  String get specificationNo => 'No';

  @override
  String get relatedTitle => 'More from this edit';

  @override
  String get relatedEmpty => 'Nothing else in this category yet.';

  @override
  String get deliveryTitle => 'Delivery';

  @override
  String deliveryChecking(String country) {
    return 'Checking delivery to $country…';
  }

  @override
  String deliveryEstimate(int minimum, int maximum) {
    return '$minimum–$maximum days';
  }

  @override
  String deliveryEstimateSingle(int days) {
    return 'About $days days';
  }

  @override
  String get deliveryFreeShipping => 'Free shipping';

  @override
  String shippingCostBadge(String value, String currency) {
    return '+$value $currency shipping';
  }

  @override
  String deliveryUnavailable(String country) {
    return 'We could not check delivery to $country right now.';
  }

  @override
  String deliveryNotStocked(String country) {
    return 'This item does not ship to $country.';
  }

  @override
  String observedAt(String time) {
    return 'Checked $time';
  }

  @override
  String get offersTitle => 'Current offers';

  @override
  String offersNone(String country) {
    return 'No current offers for $country.';
  }

  @override
  String offersCountryUnsupported(String country) {
    return 'AliExpress does not publish offers for $country.';
  }

  @override
  String offerCode(String code) {
    return 'Code $code';
  }

  @override
  String offerMinimumSpend(String amount) {
    return 'Minimum spend $amount';
  }

  @override
  String offerEnds(String date) {
    return 'Ends $date';
  }

  @override
  String get outboundFailed =>
      'We could not open AliExpress. Please try again.';

  @override
  String get outboundOpening => 'Opening AliExpress…';

  @override
  String get curatorSectionTitle => 'Curated by';

  @override
  String get viewCuratorProfile => 'View profile';

  @override
  String get marketUnavailableTitle => 'Live details unavailable';

  @override
  String get shareProductFailed => 'Sharing is unavailable right now.';

  @override
  String get accessCheckingTitle => 'Checking your access…';

  @override
  String get accessSignInRequiredTitle => 'Sign in to continue';

  @override
  String get accessSignInRequiredBody =>
      'This area is for signed-in Lookta contributors.';

  @override
  String get accessForbiddenTitle => 'You do not have access';

  @override
  String get accessForbiddenBody =>
      'Your account does not have permission for this area.';

  @override
  String get accessDisabledTitle => 'Account disabled';

  @override
  String get accessDisabledBody =>
      'This account has been disabled. Contact support if you think this is a mistake.';

  @override
  String get accessCheckFailed => 'We could not confirm your access.';

  @override
  String get displayNameLabel => 'Display name';

  @override
  String get displayNameRequired => 'Enter a display name.';

  @override
  String get emailLabel => 'Email';

  @override
  String get emailInvalid => 'Enter a valid email.';

  @override
  String get passwordLabel => 'Password';

  @override
  String get passwordTooShort => 'Use at least 6 characters.';

  @override
  String get signInBody =>
      'Return to saved products, creators, and editorial alerts.';

  @override
  String get registerBody =>
      'Create an account for cross-device saves and quiet updates.';

  @override
  String get forgotPasswordTitle => 'Reset your password';

  @override
  String get forgotPasswordBody =>
      'Enter your email. The response stays private either way.';

  @override
  String get forgotPasswordAction => 'Send reset link';

  @override
  String get forgotPasswordLink => 'Forgot password?';

  @override
  String get recoverySent =>
      'If the account exists, a recovery link is on its way.';

  @override
  String get checkYourEmailTitle => 'Check your email';

  @override
  String get checkYourEmailBody =>
      'Confirm your address using the link we sent, then sign in.';

  @override
  String get authErrorUnauthorized =>
      'That email and password do not match an account.';

  @override
  String get authErrorValidation => 'Please check the details you entered.';

  @override
  String get authErrorNetwork =>
      'We could not reach Lookta. Check your connection.';

  @override
  String get authErrorUnknown => 'Something went wrong. Please try again.';

  @override
  String get setPasswordTitle => 'Set a new password';

  @override
  String get setPasswordRestoring => 'Restoring your recovery session…';

  @override
  String get setPasswordNew => 'New password';

  @override
  String get setPasswordConfirm => 'Confirm password';

  @override
  String get setPasswordMismatch => 'Both passwords must match.';

  @override
  String get setPasswordAction => 'Update password';

  @override
  String get setPasswordInvalidTitle => 'This link is no longer valid';

  @override
  String get setPasswordInvalidBody =>
      'Recovery links expire. Request a new one to continue.';

  @override
  String get setPasswordRequestNew => 'Request a new link';

  @override
  String get setPasswordSuccessTitle => 'Password updated';

  @override
  String get setPasswordSuccessBody =>
      'You can continue using Lookta with your new password.';

  @override
  String get continueAction => 'Continue';

  @override
  String get countryQA => 'Qatar';

  @override
  String get countryOM => 'Oman';

  @override
  String get countryBH => 'Bahrain';

  @override
  String get countryKW => 'Kuwait';

  @override
  String get accountTools => 'Account tools';

  @override
  String get workspaces => 'Workspaces';

  @override
  String get notifications => 'Notifications';

  @override
  String get notificationsEmptyTitle => 'Nothing to read yet';

  @override
  String get notificationsEmptyBody =>
      'Product, saved-search, and watchlist updates arrive here.';

  @override
  String get notificationsLoadFailed => 'Notifications could not be loaded.';

  @override
  String get notificationDestinationGone =>
      'That destination is no longer available.';

  @override
  String unreadNotifications(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count unread notifications',
      one: 'One unread notification',
      zero: 'No unread notifications',
    );
    return '$_temp0';
  }

  @override
  String get deviceNotifications => 'Device notifications';

  @override
  String get deviceNotificationsBody =>
      'Receive saved-search and watchlist alerts on this device.';

  @override
  String get deviceNotificationsDenied =>
      'This device refused notification permission.';

  @override
  String get monitoringSignInTitle => 'Sign in to monitor products';

  @override
  String get monitoringSignInBody =>
      'Saved searches, watchlists, and notifications belong to an account, so they follow you between devices.';

  @override
  String get savedSearches => 'Saved searches';

  @override
  String get savedSearchesEmptyTitle => 'No saved searches';

  @override
  String get savedSearchesEmptyBody =>
      'Save a search from the search screen and Lookta will watch it for new products.';

  @override
  String get savedSearchesLoadFailed => 'Saved searches could not be loaded.';

  @override
  String get saveThisSearch => 'Save this search';

  @override
  String get savedSearchNameLabel => 'Search name';

  @override
  String get savedSearchNameRequired => 'Give the search a name.';

  @override
  String get savedSearchAllProducts => 'All products';

  @override
  String get savedSearchSaved => 'The search was saved.';

  @override
  String savedSearchDigest(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: 'Checked every $hours hours',
      one: 'Checked hourly',
    );
    return '$_temp0';
  }

  @override
  String get savedSearchDeleteConfirm =>
      'Delete this saved search? Its delivery history is removed with it.';

  @override
  String get watchlists => 'Watchlists';

  @override
  String get watchlistsEmptyTitle => 'No watchlists';

  @override
  String get watchlistsEmptyBody =>
      'Create a list, then watch products and categories for price, promotion, and availability changes.';

  @override
  String get watchlistsLoadFailed => 'Watchlists could not be loaded.';

  @override
  String get watchlistNameLabel => 'List name';

  @override
  String get watchlistNameRequired => 'Give the list a name.';

  @override
  String get createWatchlist => 'Create list';

  @override
  String get watchlistNeverChecked =>
      'The hourly check has not run for this list yet.';

  @override
  String get watchlistItemsEmpty =>
      'Nothing is being watched in this list yet.';

  @override
  String get watchlistAddCategory => 'Watch a category';

  @override
  String get watchlistDeleteConfirm =>
      'Delete this list? Its watched items and alert history are removed with it.';

  @override
  String get watchlistAlerts => 'Recent changes';

  @override
  String get watchlistAlertsEmpty => 'No changes have been detected yet.';

  @override
  String get watchProduct => 'Watch';

  @override
  String get watchingProduct => 'Watching';

  @override
  String watchProductAdded(String list) {
    return 'Added to $list.';
  }

  @override
  String get watchDefaultListName => 'Watched products';

  @override
  String get changeKeyPrice => 'Price change';

  @override
  String get changeKeyPromotion => 'Promotion change';

  @override
  String get changeKeyAvailability => 'Availability change';

  @override
  String get changeKeyNewProduct => 'New product in a watched category';

  @override
  String get pauseAction => 'Pause';

  @override
  String get resumeAction => 'Resume';

  @override
  String get pausedStatus => 'Paused';

  @override
  String get activeStatus => 'Active';

  @override
  String get relativeJustNow => 'Just now';

  @override
  String relativeMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes ago',
      one: 'A minute ago',
    );
    return '$_temp0';
  }

  @override
  String relativeHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours ago',
      one: 'An hour ago',
    );
    return '$_temp0';
  }

  @override
  String get engagementActionFailed =>
      'That change could not be saved. Please try again.';

  @override
  String get curatorWorkloadTitle => 'Your editorial workload';

  @override
  String get curatorWorkloadBody =>
      'Only the products you own. Administrators decide what gets published.';

  @override
  String get curatorWorkloadFailed => 'Your workload could not be loaded.';

  @override
  String get statusDraft => 'Drafts';

  @override
  String get statusPending => 'Awaiting review';

  @override
  String get statusApproved => 'Published';

  @override
  String get statusRejected => 'Returned to you';

  @override
  String get statusUnpublished => 'Unpublished';

  @override
  String get statusUnknown => 'Other';

  @override
  String get statusAll => 'All';

  @override
  String get myProducts => 'My products';

  @override
  String get myProductsEmptyTitle => 'No products yet';

  @override
  String get myProductsEmptyBody =>
      'Start from an AliExpress link. Lookta validates the source before you write anything.';

  @override
  String get myProductsNoMatch => 'No products match this filter.';

  @override
  String get myProductsLoadFailed => 'Your products could not be loaded.';

  @override
  String get myProductsSearch => 'Search your products';

  @override
  String productRevision(int value) {
    return 'Revision $value';
  }

  @override
  String get administratorFeedback => 'Administrator feedback';

  @override
  String get openEditor => 'Open editor';

  @override
  String get viewPublicPage => 'View public page';

  @override
  String get awaitingReviewNote =>
      'Submitted. Editing reopens only if an administrator returns it.';

  @override
  String get editProduct => 'Edit product';

  @override
  String get editProductLoadFailed => 'This product could not be opened.';

  @override
  String get sourceEvidence => 'Source evidence';

  @override
  String get sourceEvidenceBody =>
      'Provider facts stay exactly as ingested. Editing never overwrites them.';

  @override
  String get revisionHistory => 'Revision history';

  @override
  String get revisionHistoryBody =>
      'Every save and submission is recorded. There is no restore action yet.';

  @override
  String get noRevisions => 'No revisions recorded yet.';

  @override
  String get campaignsTitle => 'Campaigns';

  @override
  String get campaignsBody =>
      'Group already-approved products behind a schedule. A campaign is independent of the product draft workflow.';

  @override
  String get campaignsEmptyTitle => 'No campaigns yet';

  @override
  String get campaignsEmptyBody =>
      'Create one to schedule a set of approved products together.';

  @override
  String get campaignsLoadFailed => 'Your campaigns could not be loaded.';

  @override
  String get newCampaign => 'New campaign';

  @override
  String get campaignTitleLabel => 'Title';

  @override
  String get campaignDescriptionLabel => 'Description';

  @override
  String get campaignLoadFailed => 'This campaign could not be opened.';

  @override
  String get campaignLockedTitle => 'No longer a draft';

  @override
  String get campaignLockedBody =>
      'The title, description, and products of this campaign cannot be edited here anymore.';

  @override
  String get campaignStartsAtLabel => 'Starts';

  @override
  String get campaignEndsAtLabel => 'Ends';

  @override
  String get campaignSaved => 'Campaign saved.';

  @override
  String get campaignStatusUpdated => 'Campaign updated.';

  @override
  String get campaignScheduleRequiresDates =>
      'A start and end date are required before scheduling.';

  @override
  String get scheduleCampaign => 'Schedule';

  @override
  String get cancelCampaignSchedule => 'Back to draft';

  @override
  String get endCampaignEarly => 'End campaign';

  @override
  String get campaignItemsTitle => 'Products in this campaign';

  @override
  String get campaignItemsEmpty => 'No products added yet.';

  @override
  String get curatorPerformanceTitle => 'Affiliate performance';

  @override
  String get curatorPerformanceWindow => '30-day model';

  @override
  String get curatorPerformanceBody =>
      'Clicks are measured. Everything beside them is modelled from the orders AliExpress has reported, and stays an estimate until it settles.';

  @override
  String get curatorPerformanceEmptyTitle => 'Nothing to model yet';

  @override
  String get curatorPerformanceEmptyBody =>
      'Earnings appear here after the next order pull.';

  @override
  String get curatorPerformancePending => 'Awaiting orders';

  @override
  String get curatorPerformanceCategories => 'Strongest categories by clicks';

  @override
  String get statAttributedOrders => 'Attributed orders';

  @override
  String get statConversionRate => 'Conversion rate';

  @override
  String get statAttributedValue => 'Attributed value (modelled)';

  @override
  String get statEstimatedCommission => 'Estimated commission (modelled)';

  @override
  String get statSettledCommission => 'Settled commission';

  @override
  String categoryClicks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count clicks',
      one: '1 click',
    );
    return '$_temp0';
  }

  @override
  String get campaignPerformanceTitle => 'Campaign performance';

  @override
  String get campaignPerformanceAttribution =>
      'Orders use last campaign click for the same product within 30 days.';

  @override
  String get campaignPerformanceEmptyBody =>
      'Campaign earnings appear here after the next order pull.';

  @override
  String get campaignAddProduct => 'Add product';

  @override
  String get campaignRemoveProduct => 'Remove';

  @override
  String get campaignNoEligibleProducts => 'No more approved products to add.';

  @override
  String get campaignStatusDraft => 'Draft';

  @override
  String get campaignStatusScheduled => 'Scheduled';

  @override
  String get campaignStatusPublished => 'Live';

  @override
  String get campaignStatusArchived => 'Archived';

  @override
  String get heroImage => 'Hero image';

  @override
  String get noSourceImages => 'This product has no stored images yet.';

  @override
  String get imageFullFrame => 'Full frame';

  @override
  String get imageCropped => 'Cropped';

  @override
  String get cropImage => 'Crop image';

  @override
  String get productImages => 'Images';

  @override
  String get productImagesBody =>
      'Order the gallery, choose the hero, and add your own photographs. Nothing changes until you save the draft.';

  @override
  String get productImagesReadOnlyBody =>
      'The gallery as it stands. It can be changed again only while the product is a draft.';

  @override
  String imagePosition(int position, int total) {
    return 'Image $position of $total';
  }

  @override
  String get makeHeroImage => 'Make hero image';

  @override
  String get dragImagesToReorder =>
      'Drag an image by its handle to reorder the gallery.';

  @override
  String get dragImageHandle => 'Drag to reorder';

  @override
  String get moveImageEarlier => 'Move earlier';

  @override
  String get moveImageLater => 'Move later';

  @override
  String get hideImage => 'Hide image';

  @override
  String get showImage => 'Show image';

  @override
  String get hiddenImageLabel => 'Hidden';

  @override
  String get productVariantsBody =>
      'Options are imported from the provider listing, so they cannot be written here. Put them in the order a shopper should read them, or remove one that does not belong. Nothing changes until you save the draft.';

  @override
  String get productVariantsReadOnlyBody =>
      'The options as they stand. They can be changed again only while the product is a draft.';

  @override
  String get refreshVariants => 'Re-read options from the source';

  @override
  String get refreshVariantsHelp =>
      'Fetches the options AliExpress lists right now, with their prices and per-option photographs. Your own text is not touched.';

  @override
  String variantsRefreshed(int added, int removed, int withImage) {
    String _temp0 = intl.Intl.pluralLogic(
      added,
      locale: localeName,
      other: '$added options added.',
      one: 'One option added.',
      zero: 'No new options.',
    );
    String _temp1 = intl.Intl.pluralLogic(
      removed,
      locale: localeName,
      other: '$removed options are no longer sold.',
      one: 'One option is no longer sold.',
      zero: '',
    );
    String _temp2 = intl.Intl.pluralLogic(
      withImage,
      locale: localeName,
      other: '$withImage options now have their own photographs.',
      one: 'One option now has its own photograph.',
      zero: 'The seller publishes no photograph for any option.',
    );
    return '$_temp0 $_temp1 $_temp2';
  }

  @override
  String get variantsUnchanged =>
      'The source lists the same options it already had.';

  @override
  String get noProductVariants =>
      'The provider listed no options for this product.';

  @override
  String variantPosition(int position, int total) {
    return 'Option $position of $total';
  }

  @override
  String get moveVariantEarlier => 'Move option earlier';

  @override
  String get moveVariantLater => 'Move option later';

  @override
  String get removeVariant => 'Remove option';

  @override
  String get blockerHeroImage =>
      'Add at least one image; the first becomes the hero.';

  @override
  String get editorialContent => 'Editorial content';

  @override
  String get titleArLabel => 'Title (Arabic)';

  @override
  String get titleArRequired => 'An Arabic title is required.';

  @override
  String get descriptionArLabel => 'Description (Arabic)';

  @override
  String get editorialReasonArLabel => 'Why it made the edit (Arabic)';

  @override
  String get prosLabel => 'Strengths, one per line';

  @override
  String get consLabel => 'Reservations, one per line';

  @override
  String get useCasesLabel => 'Use cases, one per line';

  @override
  String curatorRatingFieldLabel(String value) {
    return 'Curator rating: $value / 5';
  }

  @override
  String get curatorRatingHelp =>
      'An internal Lookta evaluation from 0 to 5. It is never shown as a shopper review.';

  @override
  String get saveDraftAction => 'Save draft';

  @override
  String get draftSaved => 'Draft saved.';

  @override
  String get submitForReview => 'Submit for review';

  @override
  String get submittedForReview => 'Submitted for review.';

  @override
  String get submissionBlockedTitle => 'Not ready to submit';

  @override
  String get blockerDescription => 'Add an Arabic description.';

  @override
  String get blockerEditorialReason => 'Add the Arabic editorial rationale.';

  @override
  String get blockerSpecifications => 'Answer every required specification.';

  @override
  String get specifications => 'Specifications';

  @override
  String get noTemplateFields =>
      'This category has no specification template yet, so there is nothing to fill in.';

  @override
  String get requiredField => 'Required';

  @override
  String get numberFieldInvalid => 'Enter a number.';

  @override
  String get unsupportedFieldType =>
      'This version cannot edit this kind of field yet.';

  @override
  String get answerYes => 'Yes';

  @override
  String get answerNo => 'No';

  @override
  String get editorLockedTitle => 'This product is locked';

  @override
  String get editorLockedBody =>
      'Only a draft or a product an administrator returned can be edited.';

  @override
  String get curatorConflict =>
      'This product changed somewhere else. Reload it before saving again.';

  @override
  String get curatorForbidden =>
      'The backend refused this change for your account.';

  @override
  String get curatorValidation => 'The backend rejected these values.';

  @override
  String get curatorDuplicate =>
      'Something with this address already exists. Give it a different address and try again.';

  @override
  String get curatorInUse =>
      'This is still being used by something else, so it cannot be removed yet.';

  @override
  String get curatorNotFound => 'This product no longer exists.';

  @override
  String get curatorUnavailable => 'The change could not be completed.';

  @override
  String get reloadAction => 'Reload';

  @override
  String get draftCategoryLabel => 'Category';

  @override
  String get draftCategoryRequired => 'Choose a category for this draft.';

  @override
  String get reclassifyHelp =>
      'The category decides which specification template this product answers.';

  @override
  String get reclassifyTitle => 'Move to another category?';

  @override
  String get reclassifyBody =>
      'Unsaved changes are saved first. The specifications recorded against this categorys template are cleared, and the new categorys template takes their place. Everything else — the copy, the gallery, the options and the history — stays.';

  @override
  String get reclassifyConfirm => 'Move product';

  @override
  String get productReclassified =>
      'Product moved. Check the specifications the new category asks for.';

  @override
  String get templateChangedOnSave =>
      'Saved. This category now has a specification template — fill in what it asks for, then submit.';

  @override
  String get createDraftAction => 'Create draft';

  @override
  String get draftCreated => 'Draft created. Continue in the editor.';

  @override
  String get openExistingDraft => 'Open the existing draft';

  @override
  String get draftSourceTitleFallback => 'Untitled source product';

  @override
  String draftSlugPreview(String value) {
    return 'Public slug: $value';
  }

  @override
  String get productTags => 'Tags';

  @override
  String get productTagsBody =>
      'Tags are the shared discovery filters of the catalogue. Choose the ones a shopper would search for; only an administrator can create a new tag.';

  @override
  String get newTagLabel => 'New tag';

  @override
  String get newTagHelp =>
      'Adds it to the catalogue vocabulary for every curator.';

  @override
  String get addTagAction => 'Add tag';

  @override
  String get tagCreated => 'Tag added to the catalogue.';

  @override
  String get noTagsAvailable =>
      'No tags have been created yet, so there is nothing to assign.';

  @override
  String get otherLanguages => 'Other languages';

  @override
  String get otherLanguagesBody =>
      'Arabic is written above and stays the main copy of the product. A language needs a title to be published; leave the title empty and that language is not published.';

  @override
  String translationFor(String language) {
    return 'Copy in $language';
  }

  @override
  String get titleLabel => 'Title';

  @override
  String get descriptionLabel => 'Description';

  @override
  String get editorialReasonLabel => 'Why it made the edit';

  @override
  String get discoverProducts => 'Discover products';

  @override
  String get discoverBody =>
      'Search AliExpress for candidates that ship to your market, ranked by the commission they pay.';

  @override
  String get discoverFeedsUnavailable =>
      'Hot products and promotion feeds are not available to this application key, so discovery searches the product catalogue only.';

  @override
  String get discoverKeywords => 'Keywords';

  @override
  String get discoverSearchAction => 'Search';

  @override
  String get minimumOrders => 'Minimum orders · 30 days';

  @override
  String get minimumCommission => 'Minimum commission %';

  @override
  String get minimumDiscount => 'Minimum discount %';

  @override
  String get includeZeroCommission => 'Include products that pay no commission';

  @override
  String get discoverEmptyTitle => 'No candidates match';

  @override
  String get discoverEmptyBody =>
      'Widen the keywords or lower a threshold. Only this page of provider results is ranked.';

  @override
  String get discoverFailed => 'Discovery could not be completed.';

  @override
  String commissionPercent(String value) {
    return 'Commission $value%';
  }

  @override
  String hotProductCommission(String value) {
    return 'Hot-product rate $value%';
  }

  @override
  String discountPercent(String value) {
    return '$value% off';
  }

  @override
  String currencySubstituted(String requested, String used) {
    return 'AliExpress cannot quote in $requested, so these prices are in $used.';
  }

  @override
  String selectedForImport(int count, int maximum) {
    return '$count of $maximum selected';
  }

  @override
  String get importSelected => 'Import selected';

  @override
  String get alreadyInCatalogue => 'Already in the catalogue';

  @override
  String importProgress(int done, int total) {
    return 'Importing $done of $total';
  }

  @override
  String importTotals(int imported, int skipped, int failed) {
    return 'Imported $imported · Skipped $skipped · Failed $failed';
  }

  @override
  String get previousPage => 'Previous page';

  @override
  String get nextPage => 'Next page';

  @override
  String pageNumber(int value) {
    return 'Page $value';
  }

  @override
  String get cancel => 'Cancel';

  @override
  String get accountSettings => 'Account settings';

  @override
  String get displayNameTitle => 'Your name';

  @override
  String get displayNameBody => 'How you appear to other people on Lookta.';

  @override
  String get displayNameSaved => 'Name saved.';

  @override
  String get changePasswordTitle => 'Password';

  @override
  String get changePasswordBody =>
      'Your current password is required, so a borrowed phone cannot lock you out of your own account.';

  @override
  String get currentPasswordLabel => 'Current password';

  @override
  String get newPasswordLabel => 'New password';

  @override
  String get changePasswordAction => 'Change password';

  @override
  String get passwordChanged => 'Password changed.';

  @override
  String get closeAccountTitle => 'Close account';

  @override
  String get closeAccountBody =>
      'Your saved products, searches and alerts are removed. Anything you curated stays in the catalogue and is handed to another curator.';

  @override
  String get closeAccountAction => 'Close account';

  @override
  String get closeAccountConfirmTitle => 'Close your account?';

  @override
  String get closeAccountConfirmBody =>
      'You will be signed out and this cannot be undone.';

  @override
  String get closeAccountDeleted => 'Your account has been deleted.';

  @override
  String get closeAccountDeactivated =>
      'Your account is closed. An administrator will reassign what you curated.';

  @override
  String get reassignProducts => 'Reassign products';

  @override
  String get reassignBody =>
      'Every product this account owns moves to the curator you choose. The catalogue keeps each entry.';

  @override
  String get reassignConfirm => 'Reassign';

  @override
  String get reassignDone => 'Products reassigned.';

  @override
  String get reassignNoRecipient =>
      'There is no other active curator to receive them.';

  @override
  String get fieldCurator => 'Curator';

  @override
  String get delete => 'Delete';

  @override
  String get edit => 'Edit';

  @override
  String get close => 'Close';

  @override
  String get add => 'Add';

  @override
  String get remove => 'Remove';

  @override
  String get hide => 'Hide';

  @override
  String get show => 'Show';

  @override
  String get hidden => 'Hidden';

  @override
  String get rescan => 'Scan again';

  @override
  String get continueLabel => 'Continue';

  @override
  String get notYetMeasured => 'Not measured yet';

  @override
  String get unnamedAccount => 'Unnamed account';

  @override
  String get thisIsYou => 'This is you';

  @override
  String get accountDisabled => 'Disabled';

  @override
  String get activate => 'Activate';

  @override
  String get deactivate => 'Deactivate';

  @override
  String get navCategories => 'Categories';

  @override
  String get navTemplates => 'Templates';

  @override
  String get navTags => 'Tags';

  @override
  String get navCollections => 'Collections';

  @override
  String get navHomepageSections => 'Homepage sections';

  @override
  String get navSourceMapping => 'Source mapping';

  @override
  String get navMediaHealth => 'Media health';

  @override
  String get navEngagement => 'Engagement';

  @override
  String get engagementBody =>
      'What shoppers did with the catalogue, over a trailing window.';

  @override
  String get navEarnings => 'Earnings';

  @override
  String get earningsBody =>
      'What the catalogue earned, and how far shoppers got towards an order.';

  @override
  String get earningsEmptyTitle => 'No orders recorded yet';

  @override
  String get earningsEmptyBody =>
      'Commissions appear here after the next order pull.';

  @override
  String get earningsOrders => 'Orders';

  @override
  String get earningsSettled => 'Settled';

  @override
  String get earningsInvalid => 'Invalid';

  @override
  String get earningsPaidGmv => 'Paid (GMV)';

  @override
  String get earningsEstimatedCommission => 'Estimated commission';

  @override
  String get earningsSettledCommission => 'Settled commission';

  @override
  String get earningsAwaitingOrders => 'After the next order pull';

  @override
  String get earningsMonthly => 'Monthly';

  @override
  String get earningsMonthlyEmpty =>
      'Each month appears here once it records an order.';

  @override
  String get earningsTopProducts => 'Top products';

  @override
  String get earningsTopProductsEmpty =>
      'Products appear here once an order names one.';

  @override
  String get earningsTopCurators => 'Top curators';

  @override
  String get earningsTopCuratorsEmpty =>
      'Curators appear here once an order names one of their products.';

  @override
  String get earningsUntitledProduct => 'Untitled product';

  @override
  String get earningsUnnamedCurator => 'Unnamed curator';

  @override
  String earningsOrderCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count orders',
      one: '1 order',
      zero: 'No orders',
    );
    return '$_temp0';
  }

  @override
  String get earningsFunnel => 'Funnel';

  @override
  String get earningsImpressions => 'Impressions';

  @override
  String get earningsAffiliateClicks => 'Affiliate clicks';

  @override
  String get earningsClickThroughRate => 'Click-through rate';

  @override
  String get earningsAttributedOrders => 'Attributed orders';

  @override
  String get earningsAttributedCommission => 'Attributed commission';

  @override
  String get earningsAttributionUnavailable =>
      'Not measured: every affiliate link shares one tracking id, so no order can be traced back to a click.';

  @override
  String get earningsEstimatedPaidCommission => 'Estimated paid commission';

  @override
  String get earningsEstimatedFinishedCommission =>
      'Estimated finished commission';

  @override
  String get earningsPullOrders => 'Pull latest orders';

  @override
  String get analyticsWindow => 'Reporting period';

  @override
  String analyticsWindowDays(int days) {
    return 'Last $days days';
  }

  @override
  String get engagementEmptyTitle => 'Nothing recorded yet';

  @override
  String get engagementEmptyBody =>
      'Views, saves, and outbound taps appear here as shoppers browse.';

  @override
  String get statViews => 'Views';

  @override
  String get statSaves => 'Saves';

  @override
  String get statClicks => 'Outbound taps';

  @override
  String get statShares => 'Shares';

  @override
  String get statReach => 'People reached';

  @override
  String get statSignedInShare => 'Signed in';

  @override
  String get statFollowers => 'Followers';

  @override
  String get engagementByCountry => 'Outbound taps by country';

  @override
  String get engagementByPlacement => 'Outbound taps by placement';

  @override
  String get engagementTopProducts => 'Busiest products';

  @override
  String get engagementNoBreakdown => 'Nothing in this window.';

  @override
  String get curatorStatsTitle => 'Your reach';

  @override
  String get curatorStatsBody =>
      'Views, saves, and outbound taps across your approved products.';

  @override
  String get curatorStatsEmpty =>
      'Your products have not been seen yet in this period.';

  @override
  String lastSubmittedAt(String when) {
    return 'Last submitted $when';
  }

  @override
  String get neverSubmitted => 'Never submitted';

  @override
  String get followingFeedTitle => 'From creators you follow';

  @override
  String get followingFeedEmpty =>
      'Follow a curator to see their newest work here.';

  @override
  String get deleteDraft => 'Delete draft';

  @override
  String get deleteDraftConfirm =>
      'This removes the draft and everything staged on it. Approved products are never deletable here.';

  @override
  String get deleteDraftFailed => 'The draft could not be deleted.';

  @override
  String get deleteDraftDone => 'Draft deleted.';

  @override
  String get submitAnywayTitle => 'Submit with these unaddressed?';

  @override
  String get submitAnyway => 'Submit anyway';

  @override
  String get submissionWarningsTitle => 'Worth fixing first';

  @override
  String get warningNoTags =>
      'No tags assigned, so this appears under no tag filter.';

  @override
  String get warningSingleImage =>
      'One image only, so there is nothing to inspect.';

  @override
  String get warningNoTranslation =>
      'Arabic only, so an English reader sees Arabic.';

  @override
  String get addImage => 'Add image';

  @override
  String get imageUrlLabel => 'Image address';

  @override
  String get imageUrlHelp =>
      'A provider image address. Nothing is uploaded — the image is shown from where it already lives.';

  @override
  String get imageUrlNotApproved =>
      'That address is not on an approved provider host.';

  @override
  String get roleActionsAdminTitle => 'You administer this catalogue';

  @override
  String get roleActionsOwnerTitle => 'This entry is yours';

  @override
  String get roleActionsBody => 'Shoppers never see this panel.';

  @override
  String get openInConsole => 'Open in console';

  @override
  String get unpublishConfirmBody =>
      'This removes the product from the public catalogue. It stays in the console and can be published again.';

  @override
  String get unpublishDone => 'Product unpublished.';

  @override
  String get deleteProductConfirmBody =>
      'Deleting is permanent. A product with recorded outbound taps is refused, and should be unpublished instead.';

  @override
  String get sourceDriftTitle => 'The provider listing changed';

  @override
  String sourceDriftBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count of your products no longer match their recorded source. An administrator reviews each change before anything is republished.',
      one:
          'One of your products no longer matches its recorded source. An administrator reviews the change before anything is republished.',
    );
    return '$_temp0';
  }

  @override
  String get navCuratorMetrics => 'Curator metrics';

  @override
  String get navUsers => 'Users';

  @override
  String get navBroadcasts => 'Broadcasts';

  @override
  String get navAudit => 'Audit history';

  @override
  String get navSettings => 'Settings';

  @override
  String get adminDashboardTitle => 'Catalogue overview';

  @override
  String get adminDashboardBody =>
      'Everything waiting on a decision, and every gap that stops the catalogue working as intended.';

  @override
  String get governanceGapsTitle => 'Needs attention';

  @override
  String get governanceGapsNone => 'No governance gaps right now.';

  @override
  String get catalogueShapeTitle => 'Catalogue shape';

  @override
  String get gapCategoryWithoutTemplate => 'Categories with no active template';

  @override
  String get gapApprovedWithoutHero => 'Published products with no hero image';

  @override
  String get gapUnmappedSourceCategories => 'Unmapped source categories';

  @override
  String get gapUnacknowledgedAlerts => 'Unacknowledged affiliate alerts';

  @override
  String get gapDriftedProducts => 'Products whose source values moved';

  @override
  String get gapFailedJobs => 'Failed scheduled runs';

  @override
  String get gapDisabledAccounts => 'Disabled accounts';

  @override
  String oldestPendingWait(int hours) {
    return 'The longest-waiting submission has been pending $hours hours.';
  }

  @override
  String get reviewQueueTitle => 'Review queue';

  @override
  String get reviewQueueBody =>
      'Submissions waiting on a decision, longest wait first.';

  @override
  String get reviewQueueEmptyTitle => 'Nothing to review';

  @override
  String get reviewQueueEmptyBody => 'Every submission has been decided.';

  @override
  String reviewQueueMore(int count) {
    return 'Show $count more';
  }

  @override
  String get jobsSectionTitle => 'Jobs';

  @override
  String get runAliSyncButton => 'Run AliExpress sync';

  @override
  String get runAliOrdersButton => 'Pull affiliate orders';

  @override
  String jobAliSyncOutcome(int scanned, int matched, int changed) {
    return 'Checked $scanned, matched $matched, flagged $changed changed.';
  }

  @override
  String jobAliOrdersOutcome(int scanned, int saved) {
    return 'Pulled $scanned, saved $saved orders.';
  }

  @override
  String get runRecomputeScoresButton => 'Recompute discovery scores';

  @override
  String jobRecomputeScoresOutcome(int scanned, int changed) {
    return 'Scored $scanned, $changed moved.';
  }

  @override
  String jobFailed(int failed, int scanned) {
    return 'Failed: $failed of $scanned rows failed.';
  }

  @override
  String waitingForHours(int hours) {
    return 'waiting ${hours}h';
  }

  @override
  String get productReviewTitle => 'Product review';

  @override
  String reviewRevision(int revision) {
    return 'Revision $revision';
  }

  @override
  String get reviewIdentityTitle => 'Identity and source';

  @override
  String get reviewCurator => 'Curator';

  @override
  String get reviewCategory => 'Category';

  @override
  String get reviewSubmittedAt => 'Submitted';

  @override
  String get reviewApprovedAt => 'Published';

  @override
  String get reviewRejectedAt => 'Returned';

  @override
  String get reviewSlug => 'Slug';

  @override
  String get reviewSourceProduct => 'Source product';

  @override
  String get reviewSeller => 'Seller';

  @override
  String get reviewNoSource => 'No source address';

  @override
  String get reviewLastFeedback => 'Last feedback';

  @override
  String get reviewGalleryTitle => 'Gallery';

  @override
  String get reviewGalleryEmpty => 'This product has no images.';

  @override
  String reviewGalleryImage(int index) {
    return 'Product image $index';
  }

  @override
  String get reviewHeroImage => 'Hero';

  @override
  String get reviewMissingTitle => 'Missing content';

  @override
  String get reviewMissingBody =>
      'Advisory only. The database already refuses a submission missing the description, the rationale, a hero image, or a required specification.';

  @override
  String get missingDescription => 'Description';

  @override
  String get missingEditorialReason => 'Editorial rationale';

  @override
  String get missingMedia => 'Images';

  @override
  String get missingPros => 'Pros';

  @override
  String get missingCons => 'Cons';

  @override
  String get missingUseCases => 'Use cases';

  @override
  String get missingPrice => 'Price';

  @override
  String get missingPositiveFeedback => 'Positive feedback';

  @override
  String get missingOrders => 'Orders · 30 days';

  @override
  String get missingCuratorRating => 'Curator rating';

  @override
  String get reviewEditorialTitle => 'Editorial';

  @override
  String get reviewRationale => 'Why it made the edit';

  @override
  String get reviewPros => 'Pros';

  @override
  String get reviewCons => 'Cons';

  @override
  String get reviewUseCases => 'Use cases';

  @override
  String get reviewSignalsTitle => 'Source signals';

  @override
  String get reviewPrice => 'Price';

  @override
  String get signalPositiveFeedback => 'Positive feedback';

  @override
  String get signalOrders30d => 'Orders · 30 days';

  @override
  String get reviewSpecificationsTitle => 'Specifications';

  @override
  String get reviewRatingTitle => 'Curator rating';

  @override
  String reviewCuratorRating(String value) {
    return 'Curator submitted $value';
  }

  @override
  String get reviewOverriddenBadge => 'Administrator override';

  @override
  String get reviewRationaleLabel => 'Rationale';

  @override
  String get reviewRationaleHelp =>
      'Recorded in the audit history. Required even when clearing an override.';

  @override
  String get reviewSaveOverride => 'Save override';

  @override
  String get reviewClearOverride => 'Clear override';

  @override
  String get reviewOverrideSaved => 'Rating recorded.';

  @override
  String get reviewDecisionsTitle => 'Decision';

  @override
  String get reviewNoteLabel => 'Note to the curator';

  @override
  String get reviewNoteHelp => 'Required when returning a product.';

  @override
  String get reviewNoteRequired =>
      'A note is required before returning a product.';

  @override
  String get reviewApprove => 'Approve and publish';

  @override
  String get reviewApproveConfirm =>
      'This publishes the product to the public catalogue immediately.';

  @override
  String get reviewReject => 'Return to curator';

  @override
  String get reviewRejectConfirm =>
      'The curator sees your note and can repair and resubmit.';

  @override
  String get reviewUnpublish => 'Unpublish';

  @override
  String get reviewUnpublishConfirm =>
      'The product leaves the public catalogue. Nothing is deleted and it can be published again.';

  @override
  String get reviewRepublish => 'Publish again';

  @override
  String get reviewRepublishConfirm =>
      'The product returns to the public catalogue.';

  @override
  String get reviewEditDirectly => 'Edit directly';

  @override
  String get reviewDelete => 'Delete';

  @override
  String get reviewDeleteConfirm =>
      'Deleting is permanent. A product with click history cannot be deleted; unpublish it instead.';

  @override
  String get reviewDecisionRecorded => 'Decision recorded.';

  @override
  String get adminProductsTitle => 'Products';

  @override
  String get adminProductsBody =>
      'Every product in the catalogue, whoever curated it.';

  @override
  String get adminProductsSearch => 'Search by title, curator, or slug';

  @override
  String get adminProductsEmptyTitle => 'No products';

  @override
  String get adminProductsEmptyBody => 'Nothing matches this filter.';

  @override
  String get driftBadge => 'Source values moved';

  @override
  String get pinProduct => 'Pin in discovery';

  @override
  String get unpinProduct => 'Unpin';

  @override
  String bulkSelected(int count) {
    return '$count selected';
  }

  @override
  String bulkCapped(int limit) {
    return 'Only the first $limit will be acted on.';
  }

  @override
  String get bulkNoteHelp =>
      'Used for every product being returned in this batch.';

  @override
  String get bulkClear => 'Clear selection';

  @override
  String bulkConfirmBody(int count) {
    return 'This applies to $count products, one at a time. Anything the server refuses is reported separately.';
  }

  @override
  String get bulkReportTitle => 'Batch result';

  @override
  String bulkTotals(int applied, int refused) {
    return 'Applied $applied · Refused $refused';
  }

  @override
  String get categoriesBody =>
      'The editorial hierarchy every product is filed under.';

  @override
  String get addCategory => 'Add category';

  @override
  String get editCategory => 'Edit category';

  @override
  String get deleteCategory => 'Delete category';

  @override
  String get deleteCategoryConfirm =>
      'The server refuses this while any product, template, or subcategory still depends on it.';

  @override
  String get categoryInUseTitle => 'This category is still in use';

  @override
  String get categoryInUseBody =>
      'A category can only be deleted once nothing points at it any more. Clear the following first, then delete it.';

  @override
  String categoryInUseProducts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count products are filed here. Move them to another category, or delete them.',
      one:
          '1 product is filed here. Move each one to another category, or delete it.',
    );
    return '$_temp0';
  }

  @override
  String categoryInUseTemplates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count specification templates are bound to it. Move them to another category on Templates.',
      one:
          '1 specification template is bound to it. Move the template to another category on Templates.',
    );
    return '$_temp0';
  }

  @override
  String categoryInUseSubcategories(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count subcategories name it as their parent. Give them another parent, or delete them first.',
      one:
          '1 subcategory names it as its parent. Give that subcategory another parent, or delete it first.',
    );
    return '$_temp0';
  }

  @override
  String categoryInUseSections(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count homepage sections compose from it. Point them elsewhere on Homepage sections, or delete them.',
      one:
          '1 homepage section composes from it. Point that section elsewhere on Homepage sections, or delete it.',
    );
    return '$_temp0';
  }

  @override
  String get categoryHideInstead =>
      'If you only want it out of the catalogue, hide it instead — that keeps everything filed under it intact.';

  @override
  String get noParent => 'No parent';

  @override
  String get categoryNameEnglish => 'Name (English)';

  @override
  String get dragToReorderHint =>
      'Drag to reorder. Position is saved automatically.';

  @override
  String get tagsBody =>
      'The shared vocabulary curators assign from but cannot add to.';

  @override
  String get tagsEmptyTitle => 'No tags';

  @override
  String get tagsEmptyBody => 'Curators can only assign tags that exist here.';

  @override
  String get addTag => 'Add tag';

  @override
  String get editTag => 'Edit tag';

  @override
  String get deleteTag => 'Delete tag';

  @override
  String deleteTagConfirm(int count) {
    return 'This removes the tag from $count products as well.';
  }

  @override
  String tagProductCount(int count) {
    return '$count products';
  }

  @override
  String get slugHelp =>
      'A slug is a public filter value; changing it changes a shared URL.';

  @override
  String get slugTaken => 'Another category already uses this address.';

  @override
  String get templatesBody =>
      'One template is live per category, and a draft adopts it automatically. There is no template picker for curators.';

  @override
  String get templatesEmptyTitle => 'No templates';

  @override
  String get templatesEmptyBody =>
      'Without a template a category’s drafts cannot be submitted.';

  @override
  String get addTemplate => 'Add template';

  @override
  String get deleteTemplate => 'Delete template';

  @override
  String get deleteTemplateConfirm =>
      'This deletes its fields too. Archive it instead to keep the history.';

  @override
  String templateVersion(int version) {
    return 'v$version';
  }

  @override
  String templateFieldCount(int count) {
    return '$count fields';
  }

  @override
  String get templateLive => 'Live';

  @override
  String get templateInactive => 'Inactive';

  @override
  String get templateArchived => 'Archived';

  @override
  String get templateActivate => 'Make live';

  @override
  String get templateActivateConfirm =>
      'The category’s current live template stands down. Existing drafts re-adopt this one on their next save.';

  @override
  String get templateArchive => 'Archive';

  @override
  String get templateArchiveConfirm =>
      'New drafts stop adopting it. The category is left with no live template until another is made live.';

  @override
  String get templateFields => 'Fields';

  @override
  String templateFieldsBody(String category) {
    return 'Fields for $category. These are what make two products comparable.';
  }

  @override
  String get templateCoverageTitle => 'Categories with no live template';

  @override
  String get templateCoverageBody =>
      'A draft in one of these can be created but never submitted.';

  @override
  String get addField => 'Add field';

  @override
  String get editField => 'Edit field';

  @override
  String get deleteField => 'Delete field';

  @override
  String get deleteFieldConfirm =>
      'The server refuses this while any product still answers the field.';

  @override
  String get fieldsEmptyTitle => 'No fields yet';

  @override
  String get fieldsEmptyBody =>
      'A template with no fields adds nothing to the editor.';

  @override
  String get fieldName => 'Name';

  @override
  String get fieldTitle => 'Title';

  @override
  String get fieldBody => 'Body';

  @override
  String get fieldSlug => 'Slug';

  @override
  String get editLayout => 'Edit layout';

  @override
  String get editModeTitle => 'Edit mode';

  @override
  String get editModeExit => 'Done';

  @override
  String get editModeUndo => 'Undo';

  @override
  String get editModeRedo => 'Redo';

  @override
  String get editModeSave => 'Save draft';

  @override
  String get editModeSaved => 'Draft saved.';

  @override
  String get editModePublish => 'Publish';

  @override
  String get editModeDiscard => 'Discard changes';

  @override
  String editModeUnsaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count unsaved changes',
      one: '1 unsaved change',
      zero: 'No unsaved changes',
    );
    return '$_temp0';
  }

  @override
  String get editModeViewport => 'Preview at';

  @override
  String get viewportPhone => 'Phone';

  @override
  String get viewportTablet => 'Tablet';

  @override
  String get viewportDesktop => 'Desktop';

  @override
  String get editModeEmptyTitle => 'Nothing on this Home yet';

  @override
  String get editModeEmptyBody =>
      'Add a block to begin composing. Shoppers keep seeing what is published until you publish again.';

  @override
  String get blockAdd => 'Add a block';

  @override
  String get blockAddHere => 'Add here';

  @override
  String get blockDelete => 'Remove block';

  @override
  String get blockDeleteConfirm =>
      'Remove this block from the layout? Shoppers keep seeing the published Home until you publish again.';

  @override
  String get blockSettings => 'Block settings';

  @override
  String get blockDragHandle => 'Drag to move';

  @override
  String get blockResizeHandle => 'Drag to resize';

  @override
  String get blockWidth => 'Width';

  @override
  String get blockHeight => 'Height';

  @override
  String get blockWidthFull => 'Full';

  @override
  String get blockWidthHalf => 'Half';

  @override
  String get blockWidthThird => 'Third';

  @override
  String get blockWidthQuarter => 'Quarter';

  @override
  String get blockIncomplete => 'Needs a source';

  @override
  String blockIncompleteBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count blocks still need the thing they point at. Choose them before publishing.',
      one:
          '1 block still needs the thing it points at. Choose one before publishing.',
    );
    return '$_temp0';
  }

  @override
  String get blockSourceLabel => 'Shows';

  @override
  String get blockLookLabel => 'Style';

  @override
  String get publishConfirmTitle => 'Publish this layout?';

  @override
  String publishSummary(int added, int removed) {
    String _temp0 = intl.Intl.pluralLogic(
      added,
      locale: localeName,
      other: '$added blocks added',
      one: '1 block added',
      zero: 'Nothing added',
    );
    String _temp1 = intl.Intl.pluralLogic(
      removed,
      locale: localeName,
      other: '$removed removed',
      one: '1 removed',
      zero: 'nothing removed',
    );
    return '$_temp0, $_temp1.';
  }

  @override
  String get publishedNotice => 'Home published.';

  @override
  String get sourceCategory => 'Category';

  @override
  String get sourceCollection => 'Collection';

  @override
  String get sourceCampaign => 'Campaign';

  @override
  String get sourceProduct => 'One product';

  @override
  String get sourceCurator => 'Curator';

  @override
  String get sourceTag => 'Tag';

  @override
  String get sourceQuery => 'Automatic';

  @override
  String get sourceStatic => 'Image and link';

  @override
  String get sourceUnknown => 'Unrecognised';

  @override
  String get lookTile => 'Tile';

  @override
  String get lookRail => 'Rail';

  @override
  String get lookGrid => 'Grid';

  @override
  String get lookBanner => 'Banner';

  @override
  String get lookSpotlight => 'Spotlight';

  @override
  String get lookCarousel => 'Carousel';

  @override
  String get lookList => 'List';

  @override
  String get lookMarquee => 'Marquee';

  @override
  String get queryTrending => 'Trending';

  @override
  String get queryNewest => 'Newest';

  @override
  String get queryMostSaved => 'Most saved';

  @override
  String get queryBiggestDiscount => 'Biggest discount';

  @override
  String get blockTargetLabel => 'Points at';

  @override
  String get blockTargetChoose => 'Choose what this shows';

  @override
  String get blockTargetNone => 'Nothing chosen yet';

  @override
  String get blockTargetEmpty => 'There is nothing of this kind to choose yet.';

  @override
  String get blockTitleArabic => 'Title (Arabic)';

  @override
  String get blockTitleEnglish => 'Title (English)';

  @override
  String get blockProductLimit => 'How many products';

  @override
  String get blockSchedule => 'Shows between';

  @override
  String get blockScheduleFrom => 'From';

  @override
  String get blockScheduleUntil => 'Until';

  @override
  String get blockScheduleAlways => 'Always';

  @override
  String get blockStyleSection => 'Appearance';

  @override
  String get styleAccent => 'Accent';

  @override
  String get styleSurface => 'Background';

  @override
  String get styleImage => 'Image';

  @override
  String get styleFocal => 'Focal point';

  @override
  String get styleOverlay => 'Overlay';

  @override
  String get styleTextPlacement => 'Title position';

  @override
  String get styleTextScale => 'Title size';

  @override
  String get styleAspect => 'Shape';

  @override
  String get styleCorner => 'Corners';

  @override
  String get styleEmphasis => 'Depth';

  @override
  String get styleContent => 'What it shows';

  @override
  String get styleOverlayLocked =>
      'A title over an image always keeps a scrim: it is the one contrast the theme cannot guarantee on its own.';

  @override
  String get accentNone => 'None';

  @override
  String get accentCoral => 'Coral';

  @override
  String get accentLime => 'Lime';

  @override
  String get accentOlive => 'Olive';

  @override
  String get accentBlue => 'Blue';

  @override
  String get accentPlum => 'Plum';

  @override
  String get accentTerracotta => 'Terracotta';

  @override
  String get surfacePaper => 'Paper';

  @override
  String get surfaceCard => 'Card';

  @override
  String get surfaceSunk => 'Sunk';

  @override
  String get surfaceAccentWash => 'Accent wash';

  @override
  String get surfaceImage => 'Image only';

  @override
  String get imageArtwork => 'Its own artwork';

  @override
  String get imageFirstProduct => 'First product';

  @override
  String get imageUploaded => 'Uploaded';

  @override
  String get fitCover => 'Fill';

  @override
  String get fitContain => 'Fit';

  @override
  String get overlayNone => 'None';

  @override
  String get overlayScrim => 'Even';

  @override
  String get overlayGradientBottom => 'From the bottom';

  @override
  String get overlayGradientStart => 'From the corner';

  @override
  String get placementBelow => 'Below the image';

  @override
  String get placementOverTop => 'Over the top';

  @override
  String get placementOverBottom => 'Over the bottom';

  @override
  String get placementOverCenter => 'Over the centre';

  @override
  String get scaleSmall => 'Small';

  @override
  String get scaleMedium => 'Medium';

  @override
  String get scaleLarge => 'Large';

  @override
  String get scaleExtraLarge => 'Hero';

  @override
  String get aspectAuto => 'Automatic';

  @override
  String get aspectSquare => 'Square';

  @override
  String get aspectPortrait => 'Portrait';

  @override
  String get aspectLandscape => 'Landscape';

  @override
  String get aspectPanorama => 'Panorama';

  @override
  String get cornerTheme => 'Theme';

  @override
  String get cornerSquare => 'Square';

  @override
  String get cornerRound => 'Round';

  @override
  String get emphasisFlat => 'Flat';

  @override
  String get emphasisLifted => 'Lifted';

  @override
  String get showPrice => 'Price';

  @override
  String get showCurator => 'Curator';

  @override
  String get showCount => 'Product count';

  @override
  String get showViewAll => '\"View all\" link';

  @override
  String get marketLabel => 'Market';

  @override
  String get marketDefault => 'Default (every market)';

  @override
  String get revisionRestore => 'Restore';

  @override
  String get revisionRestored =>
      'Revision copied into the draft. Nothing is published yet.';

  @override
  String revisionPublishedAt(String date) {
    return 'Published $date';
  }

  @override
  String get revisionEmpty => 'No previous revisions yet.';

  @override
  String get homepageEditorMoved =>
      'Home is now composed on the page itself. Open Home as an administrator and choose \"Edit layout\" to arrange blocks, resize them, and publish when the layout is ready.';

  @override
  String get homepageEditorOpen => 'Open Home';

  @override
  String get fieldEmoji => 'Emoji';

  @override
  String get emojiPickerTitle => 'Choose an emoji';

  @override
  String get emojiSuggested => 'Suggested';

  @override
  String get emojiSearchLabel => 'Search emoji';

  @override
  String get emojiNoResults => 'No emoji matches that search.';

  @override
  String get emojiNone => 'None chosen';

  @override
  String get emojiRemove => 'Remove';

  @override
  String get fieldEmojiHelp => 'Shown beside the name in the catalogue.';

  @override
  String get fieldSortOrder => 'Sort order';

  @override
  String get fieldParent => 'Parent category';

  @override
  String get fieldCategory => 'Category';

  @override
  String get fieldCollection => 'Collection';

  @override
  String get fieldLabel => 'Label';

  @override
  String get fieldLabelEnglish => 'Label (English)';

  @override
  String get fieldKey => 'Key';

  @override
  String get fieldKeyHelp =>
      'Stable and lowercase. It cannot change once products answer it.';

  @override
  String get fieldType => 'Type';

  @override
  String get fieldOptions => 'Options';

  @override
  String get fieldOptionsHelp => 'One per line.';

  @override
  String get fieldPlaceholder => 'Placeholder';

  @override
  String get fieldPlaceholderEnglish => 'Placeholder (English)';

  @override
  String get fieldUnit => 'Unit';

  @override
  String get fieldRequired => 'Required';

  @override
  String get fieldRequiredHelp =>
      'Submission is blocked until the curator answers it.';

  @override
  String get fieldFilterable => 'Filterable';

  @override
  String get fieldFilterableHelp =>
      'Shown as a filter shoppers can narrow results by.';

  @override
  String get fieldCritical => 'Critical';

  @override
  String get fieldRole => 'Role';

  @override
  String get fieldProductLimit => 'Product count';

  @override
  String get fieldProductLimitHelp => 'Between 1 and 24.';

  @override
  String get fieldAudience => 'Audience';

  @override
  String get fieldDelivery => 'Delivery';

  @override
  String get fieldInternalPath => 'Internal link';

  @override
  String get fieldInternalPathHelp =>
      'Optional. Must be a path inside Lookta, such as /product/example.';

  @override
  String get fieldInternalPathInvalid => 'Only internal paths are allowed.';

  @override
  String sortOrderShort(int value) {
    return 'order $value';
  }

  @override
  String get collectionsBody =>
      'Editorial groupings a shopper can browse as one destination.';

  @override
  String get collectionsEmptyTitle => 'No collections';

  @override
  String get collectionsEmptyBody =>
      'A collection groups approved products under one public page.';

  @override
  String get addCollection => 'Add collection';

  @override
  String get deleteCollection => 'Delete collection';

  @override
  String deleteCollectionConfirm(int count) {
    return 'This removes $count products from the collection. The products themselves are untouched.';
  }

  @override
  String collectionMemberCount(int count) {
    return '$count products';
  }

  @override
  String get collectionMembersTitle => 'Members';

  @override
  String get collectionNoMembers => 'No products in this collection yet.';

  @override
  String collectionMemberHidden(String status) {
    return 'Not public: $status';
  }

  @override
  String get collectionAddTitle => 'Add a product';

  @override
  String get collectionSearchApproved => 'Search approved products';

  @override
  String get homepageSectionsBody =>
      'The public Home is composed of the active sections below, in order.';

  @override
  String get homepageEmptyTitle => 'No sections';

  @override
  String get homepageEmptyBody =>
      'Add a section to control what the public Home shows.';

  @override
  String get homepageFallbackTitle => 'Trending fallback';

  @override
  String get homepageFallbackBody =>
      'With no active section the public Home falls back to trending products, so it is never empty.';

  @override
  String get addSection => 'Add section';

  @override
  String get editSection => 'Edit section';

  @override
  String get deleteSection => 'Delete section';

  @override
  String get deleteSectionConfirm => 'The public Home stops showing it.';

  @override
  String sectionProductLimit(int count) {
    return '$count products';
  }

  @override
  String get sectionIncomplete => 'missing its reference';

  @override
  String get sourceMappingBody =>
      'A mapping suggests a destination during import. It never changes a category a curator already chose.';

  @override
  String get sourceMappingEmptyTitle => 'Nothing observed yet';

  @override
  String get sourceMappingEmptyBody =>
      'Rows appear here as the importer sees AliExpress categories.';

  @override
  String get mappedTo => 'Mapped to';

  @override
  String get unmapped => 'Unmapped';

  @override
  String lastSeen(String day) {
    return 'last seen $day';
  }

  @override
  String get mediaHealthBody =>
      'Finds broken gallery references. Nothing is removed during a scan, and cleanup re-checks every reference on the server first.';

  @override
  String get mediaScanStart => 'Start scan';

  @override
  String get mediaScanIdleTitle => 'No scan yet';

  @override
  String get mediaScanIdleBody =>
      'A scan probes published products’ images a page at a time.';

  @override
  String get mediaScanSummaryTitle => 'This page';

  @override
  String get mediaChecked => 'Checked';

  @override
  String get mediaHealthy => 'Healthy';

  @override
  String get mediaMissing => 'Missing';

  @override
  String get mediaNeedsReview => 'Needs review';

  @override
  String get mediaCleanupTitle => 'Clean up references';

  @override
  String mediaCleanupSelected(int count) {
    return '$count references selected. Only definitely missing ones can be selected.';
  }

  @override
  String get mediaCleanupStart => 'Clean up';

  @override
  String mediaCleanupImpact(int count) {
    return 'You are about to remove $count image references. A published product that loses its last image is unpublished automatically.';
  }

  @override
  String get mediaCleanupConfirmTitle => 'Start cleanup';

  @override
  String get mediaCleanupConfirmBody =>
      'The server re-checks every reference first and skips any that has recovered.';

  @override
  String get mediaCleanupReportTitle => 'Cleanup result';

  @override
  String mediaCleanupTotals(int removed, int recovered, int products) {
    return 'Removed $removed · Recovered and skipped $recovered · Products changed $products';
  }

  @override
  String mediaCleanupUnpublished(int count) {
    return '$count products lost their last image and were unpublished:';
  }

  @override
  String get curatorMetricsBody =>
      'Product totals and approval ratio per curator.';

  @override
  String get curatorMetricsLimitsTitle => 'What this covers';

  @override
  String get curatorMetricsLimitsBody =>
      'Counted from the product list itself. Views, saves, and outbound taps need the curator statistics functions, which are not built yet.';

  @override
  String get curatorMetricsEmptyTitle => 'No curators yet';

  @override
  String get curatorMetricsEmptyBody =>
      'Metrics appear once a curator owns a product.';

  @override
  String get approvalRatio => 'Approval ratio';

  @override
  String get usersBody =>
      'Roles and account state. Every change is applied by the backend and recorded in the audit history.';

  @override
  String get usersEmptyTitle => 'No accounts';

  @override
  String get usersEmptyBody =>
      'Accounts appear here after their first sign-in.';

  @override
  String get changeRole => 'Change role';

  @override
  String changeRoleConfirm(String name, String role) {
    return '$name becomes $role. This takes effect in the backend, not just in this interface.';
  }

  @override
  String deactivateConfirm(String name) {
    return '$name loses access immediately and their protected navigation is removed.';
  }

  @override
  String activateConfirm(String name) {
    return '$name regains access with their existing role.';
  }

  @override
  String get editDisplayName => 'Edit name';

  @override
  String get recoveryLink => 'Recovery link';

  @override
  String get recoveryLinkHelp =>
      'Single use and short lived. Anyone holding it can set the password.';

  @override
  String get broadcastsBody =>
      'Notifications sent to a whole audience at once.';

  @override
  String get broadcastComposeTitle => 'Compose';

  @override
  String get broadcastQueue => 'Queue broadcast';

  @override
  String get broadcastQueueNote =>
      'Broadcasts enter a queue and are dispatched by the backend.';

  @override
  String broadcastQueueConfirm(String audience) {
    return 'This will be sent to $audience.';
  }

  @override
  String get broadcastQueued => 'Broadcast queued.';

  @override
  String get broadcastHistoryTitle => 'History';

  @override
  String get broadcastHistoryEmpty => 'No broadcasts yet.';

  @override
  String broadcastRecipients(int count) {
    return '$count recipients';
  }

  @override
  String get broadcastNotSent => 'Not sent';

  @override
  String get audienceEveryone => 'Everyone';

  @override
  String get audienceShoppers => 'Shoppers';

  @override
  String get audienceCurators => 'Curators';

  @override
  String get deliveryInApp => 'In-app';

  @override
  String get deliveryDevice => 'Device';

  @override
  String get deliveryBoth => 'Both';

  @override
  String get settingsBody =>
      'Interface and localization defaults for every reader.';

  @override
  String get settingsCoreTitle => 'Core';

  @override
  String get settingsSupportedLanguages => 'Supported languages';

  @override
  String get settingsLanguageRemovalNote =>
      'Removing a language stops the editors offering it. Translations already stored are kept.';

  @override
  String get settingsDefaultLanguage => 'Default language';

  @override
  String get settingsDefaultTheme => 'Default appearance';

  @override
  String get settingsMonitoringTitle => 'Monitoring';

  @override
  String settingsDigestHours(int hours) {
    return 'Saved-search digest every $hours hours';
  }

  @override
  String get settingsSaved => 'Settings saved.';

  @override
  String get settingsProvidersTitle => 'Provider connections';

  @override
  String settingsProviderConnected(String account) {
    return 'Connected as $account';
  }

  @override
  String get settingsProviderNotConnected =>
      'Not connected. Shipping cost, delivery estimates and dispatch country are unavailable until it is.';

  @override
  String settingsProviderExpires(String date) {
    return 'Access ends $date';
  }

  @override
  String get settingsProviderExpired => 'The connection has expired.';

  @override
  String get navTranslations => 'Translations';

  @override
  String get translationsBody =>
      'Catalogue copy that is missing a language, translated in batches and saved product by product.';

  @override
  String get translationsMissingEnglish => 'Missing English';

  @override
  String get translationsMissingArabic => 'Missing Arabic';

  @override
  String get translationsHeuristicNote =>
      'Missing Arabic is found by script rather than by an empty field: every import stores the English title from the provider in the Arabic column, so a product is listed here when its Arabic title carries no Arabic letter. A title of digits or punctuation alone is listed too, and Persian or Urdu text is not.';

  @override
  String get translationsScopeNote =>
      'An administrator may edit a product at any status, so approved products are included. Each translation is saved as its own revision of that product, and a product changed elsewhere meanwhile fails on its own.';

  @override
  String get translationsRun => 'Translate selected';

  @override
  String translationsProgress(int done, int total) {
    return 'Translating $done of $total…';
  }

  @override
  String get translationsEmptyTitle => 'Nothing to translate';

  @override
  String get translationsEmptyEnglish =>
      'Every product in the catalogue already carries an English row.';

  @override
  String get translationsEmptyArabic =>
      'Every Arabic title in the catalogue already carries Arabic letters.';

  @override
  String get translationsFailedTitle => 'The translation service did not run';

  @override
  String grantExpiredTitle(String provider) {
    return '$provider is disconnected';
  }

  @override
  String grantExpiringTitle(String provider, int hours) {
    return '$provider disconnects in $hours hours';
  }

  @override
  String get grantExpiringBody =>
      'Shipping cost, delivery window and dispatch country are unavailable on every product until it is reconnected.';

  @override
  String get settingsProviderOpenAuthorization => 'Open authorization page';

  @override
  String get settingsProviderAuthorizationFailed =>
      'The authorization page could not be opened.';

  @override
  String get settingsProviderCodeLabel => 'Authorization code';

  @override
  String get settingsProviderCodeHelp =>
      'Open the authorization page as the operations account, then paste the code from the address bar.';

  @override
  String get settingsProviderCodeFromLink =>
      'The authorization redirect brought this code back. Check it belongs to the operations account, then connect.';

  @override
  String get settingsProviderConnect => 'Connect';

  @override
  String get settingsProviderReconnect => 'Reconnect';

  @override
  String get settingsProviderConnectedNow => 'Provider connected.';

  @override
  String get aiAssistTitle => 'Assisted drafting';

  @override
  String get aiAssistBody =>
      'The assistant writes into this form and nowhere else. Everything it returns is machine-written, so read it and edit it before you submit. Nothing reaches the catalogue until you save.';

  @override
  String get aiDraftFromSource => 'Draft from source';

  @override
  String get aiImproveField => 'Rewrite with the assistant';

  @override
  String get aiTranslateIntoArabic => 'English → Arabic';

  @override
  String get aiTranslateIntoEnglish => 'Arabic → English';

  @override
  String get aiWorking => 'The assistant is working';

  @override
  String get aiDraftApplied =>
      'The draft was written into the form. Read it before you submit.';

  @override
  String get aiFieldRewritten =>
      'The field was rewritten. Read it before you submit.';

  @override
  String get aiTranslationApplied =>
      'The translation was written into the form. Read it before you submit.';

  @override
  String get aiFieldEmpty =>
      'This field is empty, so there is nothing to rewrite.';

  @override
  String get aiNothingToTranslate =>
      'That side is empty, so there is nothing to translate.';

  @override
  String get aiNothingReturned =>
      'The assistant returned nothing that could be applied.';

  @override
  String aiTagsDropped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count suggested tags are outside the catalogue tag vocabulary and were dropped.',
      one:
          'One suggested tag is outside the catalogue tag vocabulary and was dropped.',
    );
    return '$_temp0';
  }

  @override
  String aiSpecsDropped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count suggested specifications did not match a template field or its options and were dropped.',
      one:
          'One suggested specification did not match a template field or its options and was dropped.',
    );
    return '$_temp0';
  }

  @override
  String get navAiServices => 'AI services';

  @override
  String get aiServicesBody =>
      'Which provider and model each assisted surface calls, and the key it calls with.';

  @override
  String get aiProviderConfigured =>
      'A key is stored. Replace it below, or leave the field blank to keep it.';

  @override
  String get aiProviderNotConfigured =>
      'No key stored. This surface falls back to the deployment secret, and refuses if there is none.';

  @override
  String get aiProviderNameLabel => 'Provider';

  @override
  String get aiProviderNameUnset =>
      'Choose a provider. This service will not run until one is set.';

  @override
  String get aiProviderModelLabel => 'Model';

  @override
  String get aiProviderKeyLabel => 'API key';

  @override
  String get aiProviderKeyHelp =>
      'Paste a key to replace the stored one. A stored key can never be read back, here or anywhere else.';

  @override
  String get aiProviderSaved => 'AI provider updated.';

  @override
  String get aiProviderClear => 'Remove key';

  @override
  String get aiProviderCleared =>
      'Key removed. This surface falls back to the deployment secret.';

  @override
  String get aiAdvisory =>
      'Machine-written and advisory. Nothing is saved or decided until you do it yourself.';

  @override
  String get aiUnavailable => 'AI services are unavailable on this build.';

  @override
  String get aiReviewTitle => 'Assisted review';

  @override
  String get aiReviewRun => 'Check this submission';

  @override
  String get aiReviewRerun => 'Check again';

  @override
  String get aiReviewNothing =>
      'The assistant answered without anything to flag.';

  @override
  String get aiOpportunityTitle => 'Why this ranks here';

  @override
  String get aiOpportunityRun => 'Explain this score';

  @override
  String get aiOpportunityRerun => 'Explain again';

  @override
  String get aiOpportunityNothing =>
      'The assistant answered without an explanation.';

  @override
  String get aiOpportunityStrengths => 'Strengths';

  @override
  String get aiOpportunityRisks => 'Risks';

  @override
  String get aiReviewBlockTitle =>
      'The assistant advises against approving this.';

  @override
  String get aiReviewBlockBody =>
      'Advice only. Every decision below stays open to you.';

  @override
  String get aiSeverityInfo => 'Note';

  @override
  String get aiSeverityWarning => 'Warning';

  @override
  String get aiSeverityError => 'Serious';

  @override
  String get aiDraftTitle => 'Assisted field drafting';

  @override
  String get aiDraftRun => 'Draft fields';

  @override
  String get aiDraftRerun => 'Draft again';

  @override
  String get aiDraftNothing =>
      'The assistant suggested no field this build can author.';

  @override
  String get aiDraftStaged =>
      'Suggested, not saved. Add writes one field through the same path the Add field form uses.';

  @override
  String get aiDraftOptionsMissing =>
      'A select field needs options and none were suggested, so this one cannot be added.';

  @override
  String get aiDraftAdded => 'Field added to the template.';

  @override
  String get aiDraftUrlsLabel => 'AliExpress product URLs';

  @override
  String get aiDraftUrlsHelp =>
      'One per line. Optional — grounds suggestions in real listings instead of the category name alone.';

  @override
  String get aiDraftUrlsFailed =>
      'None of those URLs could be read. Check the links and try again.';

  @override
  String aiDraftUrlsSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count links',
      one: '1 link',
    );
    return '$_temp0 could not be read and were skipped.';
  }

  @override
  String get aiDiscard => 'Discard';

  @override
  String get auditBody =>
      'What the database accepted, written by the workflow functions themselves.';

  @override
  String get auditEmptyTitle => 'Nothing recorded';

  @override
  String get auditEmptyBody =>
      'Administrator actions appear here as they happen.';

  @override
  String get auditUnknownActor => 'Deleted account';

  @override
  String get aiModelCardTitle => 'Editorial model';

  @override
  String get aiModelBody =>
      'Every assisted action in the product editor and the review screens calls this one model, through Firebase AI Logic. There is no key to paste: the app proves itself with App Check.';

  @override
  String get aiModelNoKeyNote =>
      'Authenticated through Firebase AI Logic — no API key is required for this model.';

  @override
  String get aiModelTestFailed => 'The test could not be completed:';

  @override
  String get aiModelLabel => 'Gemini model';

  @override
  String get aiModelListNote =>
      'A listed model is not always a working one — withdrawn models stay in the catalogue and fail on first use. Test before saving.';

  @override
  String get aiModelListFailed => 'The model list could not be read.';

  @override
  String get aiModelReload => 'Reload list';

  @override
  String get aiModelTest => 'Test';

  @override
  String get aiModelTestPassed =>
      'The model answered. Assisted actions will work.';

  @override
  String get aiModelSaved =>
      'Model saved. Assisted actions use it from now on.';

  @override
  String aiModelTokenLimits(int input, int output) {
    return '$input in / $output out';
  }

  @override
  String get navSnapshots => 'Snapshot drift';

  @override
  String get snapshotsBody =>
      'Products whose live AliExpress values have moved away from the frozen editorial snapshot. Accept copies the live values in; Dismiss keeps the snapshot as written.';

  @override
  String get snapshotsEmptyTitle => 'Nothing has drifted';

  @override
  String get snapshotsEmptyBody =>
      'Drift appears here after the next catalogue sync.';

  @override
  String get driftFieldPrice => 'Price';

  @override
  String get driftFieldFeedback => 'Positive feedback';

  @override
  String get driftFieldOrders => 'Orders in 30 days';

  @override
  String driftChangeLine(String field, String from, String to) {
    return '$field: was $from → $to';
  }

  @override
  String driftPercentValue(String value) {
    return '$value%';
  }

  @override
  String get driftValueUnknown => 'not recorded';

  @override
  String driftDetectedAt(String time) {
    return 'Detected $time';
  }

  @override
  String get driftDetectedUnknown => 'Detection time was not recorded';

  @override
  String get driftAccept => 'Accept update';

  @override
  String get driftDismiss => 'Dismiss';

  @override
  String get driftAccepted => 'Snapshot updated from the live values.';

  @override
  String get driftDismissed => 'Kept the editorial snapshot.';

  @override
  String get navPromotionCalendar => 'Promotion calendar';

  @override
  String get promotionCalendarBody =>
      'Coupon and campaign windows about to close, soonest first.';

  @override
  String get promotionScopeAdministrator =>
      'Every campaign and coupon in the catalogue.';

  @override
  String get promotionScopeOwn =>
      'Your own campaigns, and coupons on the products you own.';

  @override
  String get promotionFilterUpcoming => 'Upcoming';

  @override
  String get promotionFilterExpired => 'Expired';

  @override
  String get promotionFilterAll => 'All';

  @override
  String get promotionKindCoupon => 'Coupon';

  @override
  String get promotionKindCampaign => 'Campaign';

  @override
  String get promotionKindUnrecognized => 'Unrecognized entry';

  @override
  String get promotionExpiredBadge => 'Expired';

  @override
  String promotionDaysLeft(int days) {
    return '${days}d';
  }

  @override
  String get promotionNoEndDate => 'No end date';

  @override
  String promotionWindowEnds(String date) {
    return 'Ends $date';
  }

  @override
  String promotionWindowEnded(String date) {
    return 'Ended $date';
  }

  @override
  String get promotionCodeLabel => 'Code';

  @override
  String get promotionCountryMissing => 'No market recorded';

  @override
  String get promotionCurrencyMissing => 'No currency recorded';

  @override
  String promotionTruncated(int limit) {
    return 'Only the first $limit entries are shown.';
  }

  @override
  String get promotionCalendarEmptyTitle => 'Nothing expires yet';

  @override
  String get promotionCalendarEmptyBody =>
      'No campaign carries an end date yet, and no coupon has ever been cached. Coupons are absent for a reason rather than by chance: the AliExpress promotion API supports no Gulf market, so it is never asked about the countries this catalogue sells to. Campaigns you schedule appear here.';

  @override
  String get promotionCalendarNoCoupons =>
      'No coupons here, and none are expected: the AliExpress promotion API supports no Gulf market, so nothing is cached for this audience. This calendar holds campaign windows.';

  @override
  String get promotionFilterEmptyTitle => 'Nothing in this view';

  @override
  String get promotionFilterEmptyBody =>
      'Choose All to see every entry the calendar holds.';

  @override
  String get navAffiliateAlerts => 'Affiliate alerts';

  @override
  String get affiliateAlertsBody =>
      'Material price changes (5%), commission drops (1pp), promotion expiry, and confirmed availability changes.';

  @override
  String get affiliateAlertsEmptyTitle => 'No alerts yet';

  @override
  String get affiliateAlertsEmptyBody =>
      'Alerts appear here after the next catalogue sync.';

  @override
  String get alertTypePrice => 'Price';

  @override
  String get alertTypeCommission => 'Commission';

  @override
  String get alertTypePromotionExpiry => 'Promotion expiry';

  @override
  String get alertTypeAvailability => 'Availability';

  @override
  String get alertTypeUnknown => 'Unrecognized alert';

  @override
  String alertChangeLine(String before, String after) {
    return 'was $before → $after';
  }

  @override
  String get alertValueMissing => 'not recorded';

  @override
  String get navAnalytics => 'Product analytics';

  @override
  String get analyticsBody =>
      'Which products are worth merchandising, and what this database can actually prove.';

  @override
  String get analyticsViewProducts => 'Products';

  @override
  String get analyticsViewCountries => 'Countries';

  @override
  String get analyticsViewOpportunities => 'Opportunities';

  @override
  String get analyticsViewFunnel => 'Funnel';

  @override
  String get analyticsFunnelViews => 'Product views';

  @override
  String get analyticsFunnelTaps => 'Outbound taps';

  @override
  String get analyticsFunnelOrders => 'Orders';

  @override
  String get analyticsFunnelSettled => 'Settled orders';

  @override
  String get analyticsFunnelEmptyTitle => 'Nothing has moved through yet';

  @override
  String get analyticsFunnelEmptyBody =>
      'No product view, outbound tap or order was recorded in this window, so there is no funnel to draw.';

  @override
  String analyticsFunnelFromPrevious(String rate) {
    return '$rate of the step above';
  }

  @override
  String get analyticsFunnelNoRate =>
      'The step above recorded nothing, so this is not a rate.';

  @override
  String get analyticsFunnelUndercount =>
      'This step recorded more than the one above it, so the step above under-counts and the difference cannot be read as a conversion.';

  @override
  String get analyticsFunnelInvalid => 'Invalid orders';

  @override
  String get analyticsFunnelSourceNote =>
      'Views and taps are this application\'s own records; orders and settlement arrive from the AliExpress order pull, so the two halves start and stop independently.';

  @override
  String get analyticsFilters => 'Filters';

  @override
  String get analyticsSort => 'Sort by';

  @override
  String get analyticsSortOrders => 'Orders (30 days)';

  @override
  String get analyticsSortGrowth => 'Growth';

  @override
  String get analyticsSortEstimatedValue => 'Estimated value';

  @override
  String get analyticsSortPriceLow => 'Price, lowest first';

  @override
  String get analyticsSortPriceHigh => 'Price, highest first';

  @override
  String get analyticsGrowthPeriod => 'Compare across';

  @override
  String get analyticsPeriodWeek => 'A week';

  @override
  String get analyticsPeriodMonth => 'A month';

  @override
  String get analyticsPeriodYear => 'A year';

  @override
  String get analyticsMinPrice => 'Min price';

  @override
  String get analyticsMaxPrice => 'Max price';

  @override
  String get analyticsMinOrders => 'Min orders';

  @override
  String get analyticsMinGrowth => 'Min growth %';

  @override
  String get analyticsMinGrowthWarning =>
      'A minimum growth excludes every product whose growth has not been measured, which today is all of them.';

  @override
  String get analyticsClearFilters => 'Clear filters';

  @override
  String get analyticsSummary => 'Across these filters';

  @override
  String get analyticsTrackedProducts => 'Products';

  @override
  String get analyticsOrders30d => 'Orders (30 days)';

  @override
  String get analyticsProductsWithOrders => 'With an order count';

  @override
  String get analyticsObservations => 'Readings';

  @override
  String get analyticsEstimatedValue => 'Estimated value';

  @override
  String get analyticsEstimatedValueNote =>
      'An estimate: the current price multiplied by the order count AliExpress reports. None of this money was settled.';

  @override
  String get analyticsAttributedGmv => 'Attributed sales';

  @override
  String get analyticsAttributionUnavailable =>
      'No order can be traced to the tap that produced it: the affiliate link sends one tracking identifier for every product, so attributed sales are unmeasured rather than zero.';

  @override
  String get analyticsNotMeasured => 'Not measured';

  @override
  String get analyticsNoPrice => 'No price';

  @override
  String get analyticsPrice => 'Price';

  @override
  String get analyticsUntitled => 'Untitled product';

  @override
  String get analyticsPrevious => 'Previous';

  @override
  String get analyticsNext => 'Next';

  @override
  String get analyticsEmptyTitle => 'No products yet';

  @override
  String get analyticsEmptyBody =>
      'The catalogue is empty, so there is nothing to measure.';

  @override
  String get analyticsFilteredEmptyTitle => 'Nothing matches these filters';

  @override
  String get analyticsFilteredEmptyBody =>
      'Widen or clear the filters to see the catalogue again.';

  @override
  String get analyticsGrowthNoObservations =>
      'Growth is unmeasured: the product sync has never run, so this database holds no second reading to compare against.';

  @override
  String get analyticsGrowthInsufficient =>
      'Growth is unmeasured: there is history, but not yet two readings a full period apart.';

  @override
  String get analyticsGrowthUnavailable =>
      'Growth is unmeasured for every product in this view.';

  @override
  String get analyticsGapNoObservations => 'The product sync has never run.';

  @override
  String get analyticsGapInsufficient =>
      'Not enough history to compare against.';

  @override
  String get analyticsGapNoOrderReadings =>
      'No reading recorded an order count.';

  @override
  String get analyticsGapZeroBaseline =>
      'The earlier reading recorded no orders.';

  @override
  String get analyticsGapNotStored =>
      'This value is not stored anywhere in this database.';

  @override
  String get analyticsCountriesEmptyTitle => 'No orders to break down';

  @override
  String get analyticsCountriesEmptyBody =>
      'No affiliate order has been ingested, so there is no ship-to country to group by. This is a job that has not run, not a market that never bought.';

  @override
  String get analyticsCountryTotals => 'Across every country';

  @override
  String get analyticsOrders => 'Orders';

  @override
  String get analyticsUnits => 'Units';

  @override
  String get analyticsProducts => 'Products';

  @override
  String get analyticsGmv => 'Sales';

  @override
  String get analyticsCommission => 'Commission';

  @override
  String get analyticsCountryUnknown => 'No country recorded';

  @override
  String get analyticsOpportunityEmptyTitle => 'Nothing to rank yet';

  @override
  String get analyticsOpportunityEmptyBody =>
      'No product carries a measurable component, so no score can be composed.';

  @override
  String analyticsMeasuredComponents(int measured, int total) {
    return '$measured of $total components measured';
  }

  @override
  String analyticsCountrySubtitle(int orders, int units, int products) {
    return '$orders orders · $units units · $products products';
  }

  @override
  String analyticsOpportunityMarket(String country, String currency) {
    return 'Scored for $country, priced in $currency.';
  }

  @override
  String get analyticsComponentDemand => 'Demand';

  @override
  String get analyticsComponentMomentum => 'Momentum';

  @override
  String get analyticsComponentMonetization => 'Commission';

  @override
  String get analyticsComponentConversion => 'Conversion';

  @override
  String get analyticsComponentMarketFit => 'Market fit';

  @override
  String get analyticsComponentStability => 'Stability';

  @override
  String get analyticsComponentUnknown => 'Unrecognized';

  @override
  String analyticsPageOf(int first, int last, int total) {
    return '$first–$last of $total';
  }

  @override
  String get analyticsHistoryTitle => 'Product history';

  @override
  String get analyticsHistoryBody =>
      'What this database has recorded about one product over time.';

  @override
  String get analyticsHistoryEmptyTitle => 'Nothing recorded yet';

  @override
  String get analyticsHistoryEmptyBody =>
      'No reading has ever been taken for this product, so there is no price or demand history to show.';

  @override
  String get analyticsConfidence => 'History coverage';

  @override
  String get analyticsConfidenceLevel => 'Coverage';

  @override
  String get analyticsConfidenceReadings => 'Readings';

  @override
  String get analyticsConfidenceSpan => 'Spanning';

  @override
  String get analyticsConfidenceMeaning =>
      'This measures how long this database has watched the product. It says nothing about whether the product is any good.';

  @override
  String get analyticsConfidenceStale =>
      'The newest reading is over a week old.';

  @override
  String get analyticsConfidenceNone => 'None';

  @override
  String get analyticsConfidenceLow => 'Low';

  @override
  String get analyticsConfidenceMedium => 'Medium';

  @override
  String get analyticsConfidenceHigh => 'High';

  @override
  String get analyticsReadings => 'Readings';

  @override
  String get analyticsLowestPrice => 'Lowest seen';

  @override
  String get analyticsHighestPrice => 'Highest seen';

  @override
  String analyticsDays(int days) {
    return '$days days';
  }

  @override
  String get navShopAnalytics => 'Shop analytics';

  @override
  String get shopAnalyticsBody =>
      'Which AliExpress shops this catalogue was sourced from, and how they differ.';

  @override
  String get shopCommissionTitle => 'Commission rates';

  @override
  String get shopCommissionStandard => 'Standard rate';

  @override
  String get shopCommissionRelevantMarket => 'Relevant-market rate';

  @override
  String get shopCommissionHotProduct => 'Hot-product rate';

  @override
  String get shopCommissionUnknown => 'Unrecognized rate';

  @override
  String get shopCommissionNotStored => 'Not stored';

  @override
  String get shopCommissionExplanation =>
      'No commission rate is stored anywhere in this database. The market snapshot has a column for one, but the job that fills that table has never written to it, and the frozen source payload carries no commission field at all. These will stay empty until the affiliate permission is granted — this is not a figure a running job will eventually supply.';

  @override
  String get shopCommissionWhyThree =>
      'Three rates rather than one because the provider treats them differently: the relevant-market rate replaces the standard rate in eleven markets, and the hot-product rate is never the effective rate, because the payload never says whether a product is a hot product.';

  @override
  String get shopAnalyticsOverview => 'Across the catalogue';

  @override
  String get shopAnalyticsShops => 'Shops';

  @override
  String get shopAnalyticsWithoutShop => 'Products with no shop';

  @override
  String get shopAnalyticsWithoutShopNote =>
      'These products are counted but not grouped: AliExpress never named a shop for them, and inventing one would be worse than leaving them out of the rows below.';

  @override
  String get shopAnalyticsTruncated => 'Only the busiest shops are shown.';

  @override
  String get shopAnalyticsEmptyTitle => 'No shops to group by';

  @override
  String get shopAnalyticsEmptyBody =>
      'No product records the shop it came from, so there is nothing to group.';

  @override
  String get shopProducts => 'Products';

  @override
  String get shopApproved => 'Approved';

  @override
  String get shopOrders30d => 'Orders (30 days)';

  @override
  String get shopFeedback => 'Positive feedback';

  @override
  String get shopDrift => 'Drifted';

  @override
  String get shopDemandNotMeasured => 'Not measured';

  @override
  String get shopLowestPrice => 'Cheapest';

  @override
  String get shopHighestPrice => 'Dearest';

  @override
  String get shopCatalogueValue => 'Shelf value';

  @override
  String get shopNoPrice => 'No price';

  @override
  String get navReports => 'Scheduled reports';

  @override
  String get reportsBody =>
      'A recurring digest of the catalogue, delivered on a schedule you choose.';

  @override
  String get reportsStatus => 'Your schedule';

  @override
  String get reportsNoneYet =>
      'You have no scheduled report yet. Choose a frequency below to start one.';

  @override
  String get reportsState => 'State';

  @override
  String get reportsActive => 'Running';

  @override
  String get reportsPaused => 'Paused';

  @override
  String get reportsNextSend => 'Next report';

  @override
  String get reportsLastSend => 'Last report';

  @override
  String get reportsNotScheduled => 'Not scheduled';

  @override
  String get reportsNeverSent => 'Not sent yet';

  @override
  String reportsTimezone(String timezone) {
    return 'Times are in $timezone, and are calculated on the server so they stay correct across daylight saving changes.';
  }

  @override
  String get reportsSchedule => 'When to send';

  @override
  String get reportsFrequency => 'How often';

  @override
  String get reportsWeekly => 'Every week';

  @override
  String get reportsMonthly => 'Every month, on the first';

  @override
  String get reportsWeekday => 'Day';

  @override
  String get reportsHour => 'Hour';

  @override
  String get reportsDelivery => 'Deliver to';

  @override
  String get reportsDeliveryInApp => 'Notifications in the app';

  @override
  String get reportsDeliveryDevice => 'This device';

  @override
  String get reportsDeliveryBoth => 'Both';

  @override
  String get reportsSave => 'Save schedule';

  @override
  String get reportsCancel => 'Pause reports';

  @override
  String get reportsContents => 'What the report contains';

  @override
  String get reportsContentsBody =>
      'Catalogue counts: how many products exist, how many are approved, how many are waiting for review, and how many shops they came from.';

  @override
  String get reportsContentsGap =>
      'It does not include earnings. No affiliate order has ever been ingested, so there is nothing measured to report — the digest says so rather than sending a row of zeroes on a schedule.';

  @override
  String get analyticsGapNoDemandCeiling =>
      'No product carries a demand reading to compare against.';

  @override
  String get analyticsGapNoClicks =>
      'Nothing was tapped, so there is no rate to compute.';

  @override
  String get analyticsGapNoMarketSnapshot =>
      'No market snapshot exists for this country and currency.';

  @override
  String get editImageWithAi => 'Edit image with AI';

  @override
  String get editImageWithAiBody =>
      'The edited image is added to the gallery as a new, clearly marked image. The original is untouched, and nothing is saved until you save the draft.';

  @override
  String get editImageInstruction => 'What should change?';

  @override
  String get generateImage => 'Generate';

  @override
  String get generatedImageLabel => 'AI-generated';

  @override
  String get generatedImageCaution =>
      'Check this still shows the product a shopper will receive.';

  @override
  String get imageGeneratedNotice =>
      'Generated image added to the gallery. Save the draft to keep it.';

  @override
  String get imageNotAddressable =>
      'This image has no address to send yet. Save the draft, then try again.';

  @override
  String get warningGeneratedImage =>
      'This gallery contains an AI-generated image. Confirm it still represents the real product before submitting.';

  @override
  String get navJobs => 'Jobs and runs';

  @override
  String get adminJobsBody =>
      'What the backend jobs recorded, and which of them can be started again from here.';

  @override
  String get jobFilterJob => 'Job';

  @override
  String get jobFilterAnyJob => 'Any job';

  @override
  String get jobFilterStatus => 'Status';

  @override
  String get jobFilterAnyStatus => 'Any status';

  @override
  String get jobFilterFailuresOnly => 'Failures only';

  @override
  String get jobNeedsAttention => 'Needs attention';

  @override
  String get jobStatusQueued => 'Queued';

  @override
  String get jobStatusRunning => 'Running';

  @override
  String get jobStatusSucceeded => 'Succeeded';

  @override
  String get jobStatusFailed => 'Failed';

  @override
  String get jobStatusUnknown => 'Unrecognized status';

  @override
  String get jobRunStalled => 'Started but never reported finishing.';

  @override
  String get jobRunDuration => 'Duration';

  @override
  String get jobRunIdempotencyKey => 'Idempotency key';

  @override
  String get jobRunErrors => 'Errors it kept';

  @override
  String get jobRunCursorState => 'What it recorded';

  @override
  String get jobRunsEmptyTitle => 'No runs recorded';

  @override
  String get jobRunsEmptyBody =>
      'No job has ever written a run record. Every job writes one under its own name, but a cron job that never fires also writes nothing — so this list staying empty is not evidence that they ran.';

  @override
  String get jobRunsEmptyFilteredBody =>
      'No run matches these filters. Widen them to see the rest.';

  @override
  String get jobCatalogueTitle => 'Every job';

  @override
  String get jobCatalogueBody =>
      'The jobs this build knows of, and how each one is started. Every one of them now writes its own row here, including the six scheduled processors — but a cron job that never fires at all still leaves nothing, so an absent row means it has not run, not that it ran clean.';

  @override
  String get jobRecordsRuns => 'Records a run here.';

  @override
  String get jobCronRecordsRunsCaveat =>
      'Only when it fires — an absent row means it has not run, not that it ran clean.';

  @override
  String get jobCronOnly => 'Scheduled only — no client may start it.';

  @override
  String get jobNameAliSync => 'Catalogue sync and drift detection';

  @override
  String get jobNameAliOrders => 'Affiliate order pull';

  @override
  String get jobNameRecomputeScores => 'Discovery score recompute';

  @override
  String get jobNameCampaignSchedule => 'Campaign schedule transitions';

  @override
  String get jobNameSavedSearchDeliveries => 'Saved-search deliveries';

  @override
  String get jobNameProductWatchlists => 'Watchlist alerts';

  @override
  String get jobNameFxRefresh => 'Currency rate refresh';

  @override
  String get jobNameProviderGrantAlerts => 'Provider authorization alerts';

  @override
  String get jobNameAnalyticsReports => 'Scheduled report digests';

  @override
  String get jobNameDataRetention => 'Expired cache and run-history cleanup';

  @override
  String jobRunCounts(int scanned, int changed, int skipped, int failed) {
    return 'Scanned $scanned, changed $changed, skipped $skipped, failed $failed.';
  }

  @override
  String jobRunSeconds(int seconds) {
    return '${seconds}s';
  }

  @override
  String get navHealth => 'System health';

  @override
  String get adminHealthBody =>
      'The operational checks phase 9 requires — schema, schedules, data freshness, and provider configuration — run against the live database rather than the files that describe it.';

  @override
  String get healthRefreshTooltip => 'Refresh';

  @override
  String healthWorstStatus(String status) {
    return 'Worst status: $status.';
  }

  @override
  String healthGeneratedAt(String when) {
    return 'Generated $when.';
  }

  @override
  String healthCounts(int ok, int warning, int failed, int unmeasurable) {
    return '$ok ok, $warning warning, $failed failed, $unmeasurable unmeasurable.';
  }

  @override
  String get healthStatusOk => 'OK';

  @override
  String get healthStatusWarning => 'Warning';

  @override
  String get healthStatusFailed => 'Failed';

  @override
  String get healthStatusUnmeasurable => 'Unmeasurable';

  @override
  String healthObserved(int observed) {
    return 'Examined $observed.';
  }

  @override
  String healthItemsTruncated(int shown, int failing) {
    return 'Showing $shown of $failing.';
  }

  @override
  String healthUnknownCheckTitle(String key) {
    return 'Unrecognized check ($key)';
  }

  @override
  String get healthGroupAuthorization => 'Authorization';

  @override
  String get healthGroupSchema => 'Schema';

  @override
  String get healthGroupSchedules => 'Schedules';

  @override
  String get healthGroupData => 'Data';

  @override
  String get healthGroupProviders => 'Providers';

  @override
  String get healthGroupOther => 'Other';

  @override
  String get healthEmptyChecksTitle => 'No checks returned';

  @override
  String get healthEmptyChecksBody =>
      'system_health() answered with none of its thirteen checks. That is a failure to render as one, not an empty catalogue.';

  @override
  String get healthRowLevelSecurityTitle => 'Row-level security';

  @override
  String get healthRowLevelSecurityExplanation =>
      'Confirms row-level security is enabled on every table exposed to PostgREST.';

  @override
  String get healthPolicyWithCheckTitle =>
      'Update policies pair USING with WITH CHECK';

  @override
  String get healthPolicyWithCheckExplanation =>
      'Confirms every update policy pairs a USING clause with a WITH CHECK clause, so a row cannot be updated into a shape its own policy would refuse.';

  @override
  String get healthFunctionSearchPathTitle => 'Function search_path';

  @override
  String get healthFunctionSearchPathExplanation =>
      'Confirms every SECURITY DEFINER function pins an explicit search_path, so it cannot be tricked by a schema earlier on the calling path.';

  @override
  String get healthFunctionExecuteGrantsTitle => 'Function execute grants';

  @override
  String get healthFunctionExecuteGrantsExplanation =>
      'Confirms a function EXECUTE grant is no wider than the role that actually needs it.';

  @override
  String get healthMigrationOrderTitle => 'Migration order';

  @override
  String get healthMigrationOrderExplanation =>
      'Confirms every migration file name sorts into the order it was actually applied, with no gap.';

  @override
  String get healthForeignKeyIndexesTitle => 'Foreign key indexes';

  @override
  String get healthForeignKeyIndexesExplanation =>
      'Confirms every foreign key column carries a supporting index.';

  @override
  String get healthCronSchedulesTitle => 'Cron schedules';

  @override
  String get healthCronSchedulesExplanation =>
      'Confirms every scheduled processor still has a pg_cron entry.';

  @override
  String get healthCronExecutionTitle => 'Cron execution';

  @override
  String get healthCronExecutionExplanation =>
      'Confirms every scheduled processor has actually run inside its expected window.';

  @override
  String get healthJobFailuresTitle => 'Job failures';

  @override
  String get healthJobFailuresExplanation =>
      'Confirms recent job_runs rows are not reporting failures.';

  @override
  String get healthFxFreshnessTitle => 'Currency rate freshness';

  @override
  String get healthFxFreshnessExplanation =>
      'Confirms the currency pegs and the floating rates were refreshed inside their expected window.';

  @override
  String get healthMarketCacheFreshnessTitle => 'Market cache freshness';

  @override
  String get healthMarketCacheFreshnessExplanation =>
      'Confirms cached market snapshots were refreshed inside their expected window.';

  @override
  String get healthProviderGrantTitle => 'Provider authorization';

  @override
  String get healthProviderGrantExplanation =>
      'Confirms no provider authorization is due to expire without a renewal in flight.';

  @override
  String get healthProviderConfigurationTitle => 'Provider configuration';

  @override
  String get healthProviderConfigurationExplanation =>
      'Confirms every enabled provider still has its configuration on file.';

  @override
  String get csvColumnProduct => 'Product';

  @override
  String get csvColumnStatus => 'Status';

  @override
  String get csvColumnCategory => 'Category';

  @override
  String get csvColumnShop => 'Shop';

  @override
  String get csvColumnGrowth => 'Growth %';

  @override
  String get csvColumnCountry => 'Country';

  @override
  String get csvColumnScore => 'Score';

  @override
  String get csvColumnMeasuredComponents => 'Components measured';

  @override
  String get csvColumnClicks => 'Clicks';

  @override
  String get csvColumnLastReading => 'Last reading';

  @override
  String get csvExportPageOnly => 'Exports the rows on this page.';

  @override
  String get csvShareSubjectProductAnalytics => 'Lookta product analytics';

  @override
  String get csvShareSubjectCountryAnalytics => 'Lookta orders by country';

  @override
  String get csvShareSubjectOpportunities => 'Lookta opportunity leaderboard';

  @override
  String get csvExport => 'Export CSV';

  @override
  String get csvExportEmpty => 'Nothing to export yet';

  @override
  String get csvExportFailed => 'The export could not be shared.';

  @override
  String get csvColumnShopName => 'Shop';

  @override
  String get csvColumnName => 'Name';

  @override
  String get csvColumnCommission => 'Commission';

  @override
  String get csvColumnObservedAt => 'Observed at';

  @override
  String get csvColumnAvailability => 'Availability';

  @override
  String get csvShareSubjectShopAnalytics => 'Lookta shop analytics';

  @override
  String get csvShareSubjectEarningsTopProducts => 'Lookta top products';

  @override
  String get csvShareSubjectEarningsTopCurators => 'Lookta top curators';

  @override
  String get csvShareSubjectEarningsFunnel => 'Lookta affiliate funnel';

  @override
  String get csvShareSubjectProductHistory => 'Lookta product history';

  @override
  String get imageStudioTitle => 'Image studio';

  @override
  String get imageStudioOriginal => 'Original';

  @override
  String imageStudioVersion(int index) {
    return 'Version $index';
  }

  @override
  String get imageStudioUseThis => 'Use this version';

  @override
  String imageStudioEditing(String version) {
    return 'Editing: $version';
  }

  @override
  String priceRangeSemantics(String low, String high) {
    return 'Price from $low to $high';
  }

  @override
  String get priceDisplayTitle => 'Which price to show';

  @override
  String get priceDisplayBody =>
      'These options are priced differently, so the catalogue needs to know which figure to show on cards and in filters.';

  @override
  String get priceDisplayRange => 'Range';

  @override
  String get priceDisplayAverage => 'Average';

  @override
  String get priceDisplayVariant => 'One option';

  @override
  String get priceDisplayPinned => 'Option to price from';

  @override
  String findCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count finds',
      one: '1 find',
      zero: 'No finds',
    );
    return '$_temp0';
  }

  @override
  String get exploreByInterest => 'Browse by interest';

  @override
  String get exploreCollections => 'Collections';

  @override
  String get exploreForYou => 'For you';

  @override
  String get exploreForYouNote =>
      'From the interests you chose. Worked out on your phone.';

  @override
  String get exploreForYouChange => 'Change';

  @override
  String get exploreShelf => 'The shelf';

  @override
  String get exploreShelfNote => 'Everything we’ve published';

  @override
  String get shelfTrending => 'Trending';

  @override
  String get shelfNewest => 'Newest';

  @override
  String get shelfCheapest => 'Cheapest';

  @override
  String get shelfTopRated => 'Top rated';

  @override
  String get surpriseMe => 'Surprise me';

  @override
  String get surpriseMeBody =>
      'Five finds, one after another. Keep it or pass.';

  @override
  String get surpriseUndo => 'Undo the last one';

  @override
  String surpriseProgress(int at, int total) {
    return 'Find $at of $total';
  }

  @override
  String get surpriseChoosing => 'Choosing for you';

  @override
  String get surprisePass => 'Pass';

  @override
  String get surpriseLook => 'Look';

  @override
  String get surpriseKeep => 'Keep';

  @override
  String get surpriseDoneFive => 'Those were your five';

  @override
  String get surpriseDoneFew => 'That was your draw';

  @override
  String get surpriseKeptNone =>
      'You kept none. Fair enough, you’re hard to please.';

  @override
  String get surpriseKeptAll => 'You kept them all!';

  @override
  String surpriseKeptSome(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'You kept $count. They’re in Saved.',
      one: 'You kept 1. It’s in Saved.',
    );
    return '$_temp0';
  }

  @override
  String surpriseKeptLabel(String title) {
    return '$title, kept';
  }

  @override
  String get surpriseMoreFive => 'Five more';

  @override
  String get surpriseMoreFew => 'Draw again';

  @override
  String get surpriseEnough => 'That’s enough for today';

  @override
  String get surpriseEmptyTitle => 'Nothing to draw from yet';

  @override
  String get surpriseEmptyBody => 'Try again once the catalogue has loaded.';

  @override
  String get savedTitle => 'My finds';

  @override
  String get savedNone => 'Nothing saved yet';

  @override
  String savedOnPhone(String finds) {
    return '$finds on this phone';
  }

  @override
  String savedOnAccount(String finds) {
    return '$finds in your account';
  }

  @override
  String get savedStartTitle => 'Start with one';

  @override
  String get savedStartBody =>
      'Tap the frame beside anything you like and it stays here.';

  @override
  String get savedOpenHome => 'Open Discover';

  @override
  String get savedPhotos => 'Photos';

  @override
  String get savedList => 'List and notes';

  @override
  String savedMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count saved finds aren’t listed right now.',
      one: '1 saved find isn’t listed right now.',
    );
    return '$_temp0';
  }

  @override
  String get savedHoldHint => 'Hold to add to a board';

  @override
  String get recentlyOpened => 'Recently opened';

  @override
  String get boards => 'Boards';

  @override
  String get boardNew => 'New board';

  @override
  String get boardEmpty => 'Empty';

  @override
  String get boardEmptyTitle => 'This board is empty';

  @override
  String get boardEmptyBody =>
      'Open any find and tap the boards icon at the top.';

  @override
  String get boardGoneTitle => 'This board is gone';

  @override
  String get boardGoneBody =>
      'It was deleted, or it belongs to another account on this phone.';

  @override
  String get boardDelete => 'Delete board';

  @override
  String get boardDeleted => 'Board deleted. Its finds are still saved';

  @override
  String get boardRename => 'Rename board';

  @override
  String get boardName => 'Board name';

  @override
  String get boardCreate => 'Create';

  @override
  String get boardAdd => 'Boards and note';

  @override
  String get boardsOnPhone => 'Boards and notes stay on this phone.';

  @override
  String get boardSaveFailed => 'That didn’t save. Try again.';

  @override
  String get notePrivate => 'A note only you can see';

  @override
  String get noteAdd => 'Add a note';

  @override
  String noteEdit(String note) {
    return 'Your note: $note. Edit';
  }

  @override
  String get doneAction => 'Done';

  @override
  String get undoAction => 'Undo';

  @override
  String get youInterestsTitle => 'What are you into?';

  @override
  String get youInterestsBody =>
      'Tap what you like. It changes “For you” and Surprise Me, nothing else.';

  @override
  String get youReading => 'Reading';

  @override
  String get youQuiet => 'Quiet';

  @override
  String get youPersonal => 'Order “For you” for me';

  @override
  String get youPersonalNote => 'Happens on your phone and stays there';

  @override
  String get youAccount => 'Account';

  @override
  String currencyName(String code) {
    String _temp0 = intl.Intl.selectLogic(code, {
      'SAR': 'Saudi riyal',
      'AED': 'UAE dirham',
      'QAR': 'Qatari riyal',
      'OMR': 'Omani rial',
      'BHD': 'Bahraini dinar',
      'USD': 'US dollar',
      'EUR': 'Euro',
      'GBP': 'British pound',
      'other': '$code',
    });
    return '$_temp0';
  }
}
