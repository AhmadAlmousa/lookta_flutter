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
  String get home => 'Home';

  @override
  String get explore => 'Explore';

  @override
  String get likes => 'Likes';

  @override
  String get profile => 'Profile';

  @override
  String get search => 'Search';

  @override
  String get navigationMenu => 'Primary navigation';

  @override
  String get searchHint => 'Search the edit, not the endless aisle';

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
  String get guestLikesTitle => 'Your quiet shortlist';

  @override
  String get guestLikesBody =>
      'Save freely. Sign in later only if you want your list on every device.';

  @override
  String get noLikesTitle => 'Nothing tucked away yet';

  @override
  String get noLikesBody => 'Tap the bookmark on anything you want to revisit.';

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
  String get browseTitle => 'Objects with a point of view';

  @override
  String get browseBody => 'Useful filters, human context, and room to think.';

  @override
  String get searchTitle => 'Find something specific';

  @override
  String get searchBody =>
      'Search approved products, categories, collections, and creators.';

  @override
  String get searchEmpty => 'Try “lamp”, “audio”, “scent”, or “travel”.';

  @override
  String get curatorStudio => 'Curator Studio';

  @override
  String get adminConsole => 'Administrator Console';

  @override
  String get comingInPhase =>
      'This operational surface is wired into routing and arrives with its secured backend phase.';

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
  String activeFilters(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count active filters',
      one: '1 active filter',
    );
    return '$_temp0';
  }

  @override
  String get editFilters => 'Edit filters';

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
  String get yourEdit => 'YOUR EDIT';

  @override
  String get accountLikesBody =>
      'Saved products are synchronized with your account across devices.';

  @override
  String get likesSyncFailed =>
      'Your saved change could not be synchronized and was rolled back.';

  @override
  String get preferences => 'Preferences';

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
  String get savedProducts => 'Saved products';

  @override
  String get savedProductsUnavailableTitle =>
      'These saves are no longer available';

  @override
  String get savedProductsUnavailableBody =>
      'They may have been unpublished since you saved them. Your saved list will stay in sync across signed-in devices.';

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
  String get moveImageEarlier => 'Move earlier';

  @override
  String get moveImageLater => 'Move later';

  @override
  String get removeImage => 'Remove image';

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
  String get createDraftAction => 'Create draft';

  @override
  String get draftCreated => 'Draft created. Continue in the editor.';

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
}
