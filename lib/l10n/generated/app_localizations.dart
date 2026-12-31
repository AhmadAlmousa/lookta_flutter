import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// The product name.
  ///
  /// In en, this message translates to:
  /// **'Lookta'**
  String get appName;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Discover'**
  String get home;

  /// No description provided for @explore.
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get explore;

  /// No description provided for @likes.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get likes;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get profile;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @navigationMenu.
  ///
  /// In en, this message translates to:
  /// **'Primary navigation'**
  String get navigationMenu;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Find Lookta'**
  String get searchHint;

  /// No description provided for @heroEyebrow.
  ///
  /// In en, this message translates to:
  /// **'THE LOOKTA EDIT'**
  String get heroEyebrow;

  /// No description provided for @heroTitle.
  ///
  /// In en, this message translates to:
  /// **'Things worth noticing.'**
  String get heroTitle;

  /// No description provided for @heroBody.
  ///
  /// In en, this message translates to:
  /// **'A smaller, calmer selection of useful objects—chosen with context.'**
  String get heroBody;

  /// No description provided for @exploreEdit.
  ///
  /// In en, this message translates to:
  /// **'Explore the edit'**
  String get exploreEdit;

  /// No description provided for @todayEdit.
  ///
  /// In en, this message translates to:
  /// **'Today’s edit'**
  String get todayEdit;

  /// No description provided for @todayEditBody.
  ///
  /// In en, this message translates to:
  /// **'Four pieces for a softer corner at home.'**
  String get todayEditBody;

  /// No description provided for @viewAll.
  ///
  /// In en, this message translates to:
  /// **'View all'**
  String get viewAll;

  /// No description provided for @positiveFeedback.
  ///
  /// In en, this message translates to:
  /// **'{value}% positive feedback'**
  String positiveFeedback(int value);

  /// No description provided for @ordersThirtyDays.
  ///
  /// In en, this message translates to:
  /// **'{value} orders · 30 days'**
  String ordersThirtyDays(int value);

  /// AliExpress shopper rating shown with the number of buyers behind it. Never Lookta's own rating.
  ///
  /// In en, this message translates to:
  /// **'{rating} / 5 on AliExpress · {count} reviews'**
  String marketplaceRatingWithReviews(String rating, String count);

  /// Used only when the provider sent a rating but no review count.
  ///
  /// In en, this message translates to:
  /// **'{rating} / 5 on AliExpress'**
  String marketplaceRatingOnly(String rating);

  /// Used only when the provider sent a review count but no rating.
  ///
  /// In en, this message translates to:
  /// **'{count} AliExpress reviews'**
  String marketplaceReviewsOnly(String count);

  /// No description provided for @curatorRating.
  ///
  /// In en, this message translates to:
  /// **'Curator rating: {value} / 5'**
  String curatorRating(String value);

  /// No description provided for @sarPrice.
  ///
  /// In en, this message translates to:
  /// **'{value} SAR'**
  String sarPrice(String value);

  /// No description provided for @currencyPrice.
  ///
  /// In en, this message translates to:
  /// **'{value} {currency}'**
  String currencyPrice(String value, String currency);

  /// No description provided for @priceSemantics.
  ///
  /// In en, this message translates to:
  /// **'Price: {value}'**
  String priceSemantics(String value);

  /// No description provided for @priceUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Current price unavailable'**
  String get priceUnavailable;

  /// No description provided for @saved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get saved;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @profileGuestTitle.
  ///
  /// In en, this message translates to:
  /// **'Keep Lookta light'**
  String get profileGuestTitle;

  /// No description provided for @profileGuestBody.
  ///
  /// In en, this message translates to:
  /// **'Browse and save without an account. Sign in when cross-device features matter.'**
  String get profileGuestBody;

  /// No description provided for @profileSignedInTitle.
  ///
  /// In en, this message translates to:
  /// **'You’re signed in'**
  String get profileSignedInTitle;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get createAccount;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get theme;

  /// No description provided for @arabic.
  ///
  /// In en, this message translates to:
  /// **'Arabic'**
  String get arabic;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @systemTheme.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get systemTheme;

  /// No description provided for @lightTheme.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get lightTheme;

  /// No description provided for @darkTheme.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get darkTheme;

  /// No description provided for @buyOnAliExpress.
  ///
  /// In en, this message translates to:
  /// **'View on AliExpress'**
  String get buyOnAliExpress;

  /// No description provided for @affiliateDisclosure.
  ///
  /// In en, this message translates to:
  /// **'Lookta may earn a commission if you buy. Your price is unchanged.'**
  String get affiliateDisclosure;

  /// No description provided for @editorNote.
  ///
  /// In en, this message translates to:
  /// **'Editor’s note'**
  String get editorNote;

  /// No description provided for @whyItMadeTheEdit.
  ///
  /// In en, this message translates to:
  /// **'Why it made the edit'**
  String get whyItMadeTheEdit;

  /// No description provided for @marketSnapshot.
  ///
  /// In en, this message translates to:
  /// **'Market snapshot'**
  String get marketSnapshot;

  /// No description provided for @shippingCalculated.
  ///
  /// In en, this message translates to:
  /// **'Shipping is checked before you leave Lookta.'**
  String get shippingCalculated;

  /// No description provided for @productOverviewTab.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get productOverviewTab;

  /// No description provided for @productShippingTab.
  ///
  /// In en, this message translates to:
  /// **'Shipping'**
  String get productShippingTab;

  /// No description provided for @productTrustTab.
  ///
  /// In en, this message translates to:
  /// **'Trust'**
  String get productTrustTab;

  /// No description provided for @searchEmpty.
  ///
  /// In en, this message translates to:
  /// **'Try “lamp”, “audio”, “scent”, or “travel”.'**
  String get searchEmpty;

  /// No description provided for @curatorStudio.
  ///
  /// In en, this message translates to:
  /// **'Curator Studio'**
  String get curatorStudio;

  /// No description provided for @adminConsole.
  ///
  /// In en, this message translates to:
  /// **'Administrator Console'**
  String get adminConsole;

  /// No description provided for @shopperRole.
  ///
  /// In en, this message translates to:
  /// **'Shopper'**
  String get shopperRole;

  /// No description provided for @exitAppTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave Lookta?'**
  String get exitAppTitle;

  /// No description provided for @exitAppBody.
  ///
  /// In en, this message translates to:
  /// **'You are at the start of the app, so there is nothing further back to go to.'**
  String get exitAppBody;

  /// No description provided for @exitAppConfirm.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get exitAppConfirm;

  /// No description provided for @unavailableTitle.
  ///
  /// In en, this message translates to:
  /// **'This page is not available'**
  String get unavailableTitle;

  /// No description provided for @unavailableBody.
  ///
  /// In en, this message translates to:
  /// **'The item may have moved or is no longer part of the public edit.'**
  String get unavailableBody;

  /// No description provided for @backHome.
  ///
  /// In en, this message translates to:
  /// **'Back home'**
  String get backHome;

  /// No description provided for @newProduct.
  ///
  /// In en, this message translates to:
  /// **'New product'**
  String get newProduct;

  /// No description provided for @sourceInputTitle.
  ///
  /// In en, this message translates to:
  /// **'Start with the source'**
  String get sourceInputTitle;

  /// No description provided for @sourceInputBody.
  ///
  /// In en, this message translates to:
  /// **'Paste or share an AliExpress product link. Lookta resolves and validates it on the backend before showing source facts.'**
  String get sourceInputBody;

  /// No description provided for @aliExpressUrl.
  ///
  /// In en, this message translates to:
  /// **'AliExpress URL'**
  String get aliExpressUrl;

  /// No description provided for @aliUrlInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter an approved AliExpress HTTPS product link.'**
  String get aliUrlInvalid;

  /// No description provided for @fetchSource.
  ///
  /// In en, this message translates to:
  /// **'Fetch source'**
  String get fetchSource;

  /// No description provided for @sourceFetchFailed.
  ///
  /// In en, this message translates to:
  /// **'The source preview could not be loaded.'**
  String get sourceFetchFailed;

  /// No description provided for @sourcePreview.
  ///
  /// In en, this message translates to:
  /// **'Source preview'**
  String get sourcePreview;

  /// No description provided for @sourceTitleMissing.
  ///
  /// In en, this message translates to:
  /// **'The provider did not return a source title.'**
  String get sourceTitleMissing;

  /// No description provided for @sourceProductId.
  ///
  /// In en, this message translates to:
  /// **'Source product ID: {value}'**
  String sourceProductId(String value);

  /// No description provided for @sourceMediaCount.
  ///
  /// In en, this message translates to:
  /// **'{value} media candidates'**
  String sourceMediaCount(int value);

  /// No description provided for @humanReviewRequired.
  ///
  /// In en, this message translates to:
  /// **'Source data is a starting point. A curator must verify fidelity before submission.'**
  String get humanReviewRequired;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @contentLoading.
  ///
  /// In en, this message translates to:
  /// **'Content is loading'**
  String get contentLoading;

  /// No description provided for @imageUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Image unavailable'**
  String get imageUnavailable;

  /// No description provided for @existingContentAvailable.
  ///
  /// In en, this message translates to:
  /// **'The rest of this page is still available.'**
  String get existingContentAvailable;

  /// No description provided for @catalogLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'The edit could not be refreshed.'**
  String get catalogLoadFailed;

  /// No description provided for @catalogEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No pieces in this edit yet'**
  String get catalogEmptyTitle;

  /// No description provided for @catalogEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Try again later as the curators add new finds.'**
  String get catalogEmptyBody;

  /// No description provided for @searchNoResultsTitle.
  ///
  /// In en, this message translates to:
  /// **'No approved matches'**
  String get searchNoResultsTitle;

  /// No description provided for @likesLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Your saved pieces could not be loaded.'**
  String get likesLoadFailed;

  /// No description provided for @productLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'This product could not be loaded.'**
  String get productLoadFailed;

  /// No description provided for @browseEditAction.
  ///
  /// In en, this message translates to:
  /// **'Browse the edit'**
  String get browseEditAction;

  /// No description provided for @browseByMood.
  ///
  /// In en, this message translates to:
  /// **'Browse by mood'**
  String get browseByMood;

  /// No description provided for @browseByMoodBody.
  ///
  /// In en, this message translates to:
  /// **'A quick way into the edit—choose the feeling, not an endless department.'**
  String get browseByMoodBody;

  /// No description provided for @trendingNow.
  ///
  /// In en, this message translates to:
  /// **'Trending in Lookta'**
  String get trendingNow;

  /// No description provided for @trendingExplanation.
  ///
  /// In en, this message translates to:
  /// **'Most tapped through to buy right now. This reflects outbound interest, not total sales or product quality.'**
  String get trendingExplanation;

  /// No description provided for @trendingEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Attention is still gathering'**
  String get trendingEmptyTitle;

  /// No description provided for @trendingEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'This view fills as shoppers tap through to buy.'**
  String get trendingEmptyBody;

  /// No description provided for @promotionEyebrow.
  ///
  /// In en, this message translates to:
  /// **'CURRENT EDITORIAL CAMPAIGN'**
  String get promotionEyebrow;

  /// No description provided for @promotionTitle.
  ///
  /// In en, this message translates to:
  /// **'A calmer summer'**
  String get promotionTitle;

  /// No description provided for @promotionBody.
  ///
  /// In en, this message translates to:
  /// **'A bright, breathable group with normal Lookta trust and price semantics.'**
  String get promotionBody;

  /// No description provided for @viewCampaign.
  ///
  /// In en, this message translates to:
  /// **'View campaign'**
  String get viewCampaign;

  /// No description provided for @categories.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get categories;

  /// No description provided for @category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// No description provided for @collection.
  ///
  /// In en, this message translates to:
  /// **'Collection'**
  String get collection;

  /// No description provided for @campaign.
  ///
  /// In en, this message translates to:
  /// **'Campaign'**
  String get campaign;

  /// No description provided for @publicCurator.
  ///
  /// In en, this message translates to:
  /// **'Curator'**
  String get publicCurator;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @categoriesEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No public categories yet'**
  String get categoriesEmptyTitle;

  /// No description provided for @categoriesEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'The edit remains available while its category guide is prepared.'**
  String get categoriesEmptyBody;

  /// No description provided for @productCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No published products} =1{1 published product} other{{count} published products}}'**
  String productCount(int count);

  /// No description provided for @tagFilter.
  ///
  /// In en, this message translates to:
  /// **'Tagged: {tag}'**
  String tagFilter(String tag);

  /// No description provided for @filters.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get filters;

  /// No description provided for @clearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get clearFilters;

  /// No description provided for @applyFilters.
  ///
  /// In en, this message translates to:
  /// **'Apply filters'**
  String get applyFilters;

  /// No description provided for @filterNoResultsBody.
  ///
  /// In en, this message translates to:
  /// **'No approved pieces match this filter yet. Clear it to see the full edit.'**
  String get filterNoResultsBody;

  /// No description provided for @recentSearches.
  ///
  /// In en, this message translates to:
  /// **'Recent searches'**
  String get recentSearches;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @sort.
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get sort;

  /// No description provided for @sortTrending.
  ///
  /// In en, this message translates to:
  /// **'Trending'**
  String get sortTrending;

  /// No description provided for @sortNewest.
  ///
  /// In en, this message translates to:
  /// **'Newest'**
  String get sortNewest;

  /// No description provided for @sortPriceLow.
  ///
  /// In en, this message translates to:
  /// **'Price: low to high'**
  String get sortPriceLow;

  /// No description provided for @sortPriceHigh.
  ///
  /// In en, this message translates to:
  /// **'Price: high to low'**
  String get sortPriceHigh;

  /// No description provided for @sortCuratorRating.
  ///
  /// In en, this message translates to:
  /// **'Curator rating'**
  String get sortCuratorRating;

  /// No description provided for @priceRange.
  ///
  /// In en, this message translates to:
  /// **'Price range'**
  String get priceRange;

  /// No description provided for @minimumPrice.
  ///
  /// In en, this message translates to:
  /// **'Minimum'**
  String get minimumPrice;

  /// No description provided for @maximumPrice.
  ///
  /// In en, this message translates to:
  /// **'Maximum'**
  String get maximumPrice;

  /// No description provided for @minimumCuratorRating.
  ///
  /// In en, this message translates to:
  /// **'Minimum Curator rating'**
  String get minimumCuratorRating;

  /// No description provided for @any.
  ///
  /// In en, this message translates to:
  /// **'Any'**
  String get any;

  /// No description provided for @tag.
  ///
  /// In en, this message translates to:
  /// **'Tag'**
  String get tag;

  /// No description provided for @queryContext.
  ///
  /// In en, this message translates to:
  /// **'Query “{query}”'**
  String queryContext(String query);

  /// No description provided for @filterContext.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 filter} other{{count} filters}}'**
  String filterContext(int count);

  /// No description provided for @noResultsFor.
  ///
  /// In en, this message translates to:
  /// **'No approved pieces match {context}. Your text and filters are preserved.'**
  String noResultsFor(String context);

  /// No description provided for @resultCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No results} =1{1 result} other{{count} results}}'**
  String resultCount(int count);

  /// No description provided for @moreResultsFailed.
  ///
  /// In en, this message translates to:
  /// **'More results could not be loaded.'**
  String get moreResultsFailed;

  /// No description provided for @loadMore.
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get loadMore;

  /// No description provided for @categoryFilters.
  ///
  /// In en, this message translates to:
  /// **'Category filters'**
  String get categoryFilters;

  /// No description provided for @follow.
  ///
  /// In en, this message translates to:
  /// **'Follow'**
  String get follow;

  /// No description provided for @following.
  ///
  /// In en, this message translates to:
  /// **'Following'**
  String get following;

  /// No description provided for @followSyncFailed.
  ///
  /// In en, this message translates to:
  /// **'The follow could not be synchronized.'**
  String get followSyncFailed;

  /// No description provided for @editorialEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing published here yet'**
  String get editorialEmptyTitle;

  /// No description provided for @categoryEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'This valid category has no published products yet.'**
  String get categoryEmptyBody;

  /// No description provided for @collectionEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'This collection currently has no published products.'**
  String get collectionEmptyBody;

  /// No description provided for @campaignEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'This campaign has no active published products.'**
  String get campaignEmptyBody;

  /// No description provided for @curatorEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'This curator has no published finds yet.'**
  String get curatorEmptyBody;

  /// No description provided for @campaignUnavailableBody.
  ///
  /// In en, this message translates to:
  /// **'This campaign may not have started, may have ended, or is no longer public.'**
  String get campaignUnavailableBody;

  /// No description provided for @likesSyncFailed.
  ///
  /// In en, this message translates to:
  /// **'Your saved change could not be synchronized and was rolled back.'**
  String get likesSyncFailed;

  /// No description provided for @shippingCountry.
  ///
  /// In en, this message translates to:
  /// **'Ship to'**
  String get shippingCountry;

  /// No description provided for @displayCurrency.
  ///
  /// In en, this message translates to:
  /// **'Display currency'**
  String get displayCurrency;

  /// No description provided for @countrySA.
  ///
  /// In en, this message translates to:
  /// **'Saudi Arabia'**
  String get countrySA;

  /// No description provided for @countryAE.
  ///
  /// In en, this message translates to:
  /// **'United Arab Emirates'**
  String get countryAE;

  /// No description provided for @countryUS.
  ///
  /// In en, this message translates to:
  /// **'United States'**
  String get countryUS;

  /// No description provided for @countryGB.
  ///
  /// In en, this message translates to:
  /// **'United Kingdom'**
  String get countryGB;

  /// No description provided for @roleShopper.
  ///
  /// In en, this message translates to:
  /// **'Shopper'**
  String get roleShopper;

  /// No description provided for @roleCurator.
  ///
  /// In en, this message translates to:
  /// **'Curator'**
  String get roleCurator;

  /// No description provided for @roleAdministrator.
  ///
  /// In en, this message translates to:
  /// **'Administrator'**
  String get roleAdministrator;

  /// No description provided for @breadcrumbHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get breadcrumbHome;

  /// No description provided for @galleryPosition.
  ///
  /// In en, this message translates to:
  /// **'Image {index} of {total}'**
  String galleryPosition(int index, int total);

  /// No description provided for @galleryInspect.
  ///
  /// In en, this message translates to:
  /// **'View image full screen'**
  String get galleryInspect;

  /// No description provided for @galleryClose.
  ///
  /// In en, this message translates to:
  /// **'Close image'**
  String get galleryClose;

  /// No description provided for @galleryPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous image'**
  String get galleryPrevious;

  /// No description provided for @galleryNext.
  ///
  /// In en, this message translates to:
  /// **'Next image'**
  String get galleryNext;

  /// No description provided for @externalVideo.
  ///
  /// In en, this message translates to:
  /// **'Watch on AliExpress'**
  String get externalVideo;

  /// No description provided for @externalVideoNote.
  ///
  /// In en, this message translates to:
  /// **'This video plays on AliExpress, not in Lookta.'**
  String get externalVideoNote;

  /// No description provided for @soldBy.
  ///
  /// In en, this message translates to:
  /// **'Sold by {shop}'**
  String soldBy(String shop);

  /// No description provided for @priceDropTitle.
  ///
  /// In en, this message translates to:
  /// **'Lower than when we saved it'**
  String get priceDropTitle;

  /// No description provided for @priceDropDetail.
  ///
  /// In en, this message translates to:
  /// **'Was {previous}, now {current}.'**
  String priceDropDetail(String previous, String current);

  /// No description provided for @highlights.
  ///
  /// In en, this message translates to:
  /// **'Highlights'**
  String get highlights;

  /// No description provided for @prosTitle.
  ///
  /// In en, this message translates to:
  /// **'What works'**
  String get prosTitle;

  /// No description provided for @consTitle.
  ///
  /// In en, this message translates to:
  /// **'Worth knowing'**
  String get consTitle;

  /// No description provided for @consAbsent.
  ///
  /// In en, this message translates to:
  /// **'The curator did not record any drawbacks.'**
  String get consAbsent;

  /// No description provided for @optionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Options'**
  String get optionsTitle;

  /// No description provided for @optionsNote.
  ///
  /// In en, this message translates to:
  /// **'Exact availability and price can change by destination.'**
  String get optionsNote;

  /// No description provided for @optionUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Not available'**
  String get optionUnavailable;

  /// No description provided for @specificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Specifications'**
  String get specificationsTitle;

  /// No description provided for @specificationYes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get specificationYes;

  /// No description provided for @specificationNo.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get specificationNo;

  /// No description provided for @relatedTitle.
  ///
  /// In en, this message translates to:
  /// **'More from this edit'**
  String get relatedTitle;

  /// No description provided for @relatedEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing else in this category yet.'**
  String get relatedEmpty;

  /// No description provided for @deliveryTitle.
  ///
  /// In en, this message translates to:
  /// **'Delivery'**
  String get deliveryTitle;

  /// No description provided for @deliveryChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking delivery to {country}…'**
  String deliveryChecking(String country);

  /// No description provided for @deliveryEstimate.
  ///
  /// In en, this message translates to:
  /// **'{minimum}–{maximum} days'**
  String deliveryEstimate(int minimum, int maximum);

  /// No description provided for @deliveryEstimateSingle.
  ///
  /// In en, this message translates to:
  /// **'About {days} days'**
  String deliveryEstimateSingle(int days);

  /// No description provided for @deliveryFreeShipping.
  ///
  /// In en, this message translates to:
  /// **'Free shipping'**
  String get deliveryFreeShipping;

  /// No description provided for @shippingCostBadge.
  ///
  /// In en, this message translates to:
  /// **'+{value} {currency} shipping'**
  String shippingCostBadge(String value, String currency);

  /// No description provided for @deliveryUnavailable.
  ///
  /// In en, this message translates to:
  /// **'We could not check delivery to {country} right now.'**
  String deliveryUnavailable(String country);

  /// No description provided for @deliveryNotStocked.
  ///
  /// In en, this message translates to:
  /// **'This item does not ship to {country}.'**
  String deliveryNotStocked(String country);

  /// No description provided for @observedAt.
  ///
  /// In en, this message translates to:
  /// **'Checked {time}'**
  String observedAt(String time);

  /// No description provided for @offersTitle.
  ///
  /// In en, this message translates to:
  /// **'Current offers'**
  String get offersTitle;

  /// No description provided for @offersNone.
  ///
  /// In en, this message translates to:
  /// **'No current offers for {country}.'**
  String offersNone(String country);

  /// No description provided for @offersCountryUnsupported.
  ///
  /// In en, this message translates to:
  /// **'AliExpress does not publish offers for {country}.'**
  String offersCountryUnsupported(String country);

  /// No description provided for @offerCode.
  ///
  /// In en, this message translates to:
  /// **'Code {code}'**
  String offerCode(String code);

  /// No description provided for @offerMinimumSpend.
  ///
  /// In en, this message translates to:
  /// **'Minimum spend {amount}'**
  String offerMinimumSpend(String amount);

  /// No description provided for @offerEnds.
  ///
  /// In en, this message translates to:
  /// **'Ends {date}'**
  String offerEnds(String date);

  /// No description provided for @outboundFailed.
  ///
  /// In en, this message translates to:
  /// **'We could not open AliExpress. Please try again.'**
  String get outboundFailed;

  /// No description provided for @outboundOpening.
  ///
  /// In en, this message translates to:
  /// **'Opening AliExpress…'**
  String get outboundOpening;

  /// No description provided for @curatorSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Curated by'**
  String get curatorSectionTitle;

  /// No description provided for @viewCuratorProfile.
  ///
  /// In en, this message translates to:
  /// **'View profile'**
  String get viewCuratorProfile;

  /// No description provided for @marketUnavailableTitle.
  ///
  /// In en, this message translates to:
  /// **'Live details unavailable'**
  String get marketUnavailableTitle;

  /// No description provided for @shareProductFailed.
  ///
  /// In en, this message translates to:
  /// **'Sharing is unavailable right now.'**
  String get shareProductFailed;

  /// No description provided for @accessCheckingTitle.
  ///
  /// In en, this message translates to:
  /// **'Checking your access…'**
  String get accessCheckingTitle;

  /// No description provided for @accessSignInRequiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to continue'**
  String get accessSignInRequiredTitle;

  /// No description provided for @accessSignInRequiredBody.
  ///
  /// In en, this message translates to:
  /// **'This area is for signed-in Lookta contributors.'**
  String get accessSignInRequiredBody;

  /// No description provided for @accessForbiddenTitle.
  ///
  /// In en, this message translates to:
  /// **'You do not have access'**
  String get accessForbiddenTitle;

  /// No description provided for @accessForbiddenBody.
  ///
  /// In en, this message translates to:
  /// **'Your account does not have permission for this area.'**
  String get accessForbiddenBody;

  /// No description provided for @accessDisabledTitle.
  ///
  /// In en, this message translates to:
  /// **'Account disabled'**
  String get accessDisabledTitle;

  /// No description provided for @accessDisabledBody.
  ///
  /// In en, this message translates to:
  /// **'This account has been disabled. Contact support if you think this is a mistake.'**
  String get accessDisabledBody;

  /// No description provided for @accessCheckFailed.
  ///
  /// In en, this message translates to:
  /// **'We could not confirm your access.'**
  String get accessCheckFailed;

  /// No description provided for @displayNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Display name'**
  String get displayNameLabel;

  /// No description provided for @displayNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a display name.'**
  String get displayNameRequired;

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get emailLabel;

  /// No description provided for @emailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email.'**
  String get emailInvalid;

  /// No description provided for @passwordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// No description provided for @passwordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Use at least 6 characters.'**
  String get passwordTooShort;

  /// No description provided for @signInBody.
  ///
  /// In en, this message translates to:
  /// **'Return to saved products, creators, and editorial alerts.'**
  String get signInBody;

  /// No description provided for @registerBody.
  ///
  /// In en, this message translates to:
  /// **'Create an account for cross-device saves and quiet updates.'**
  String get registerBody;

  /// No description provided for @forgotPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset your password'**
  String get forgotPasswordTitle;

  /// No description provided for @forgotPasswordBody.
  ///
  /// In en, this message translates to:
  /// **'Enter your email. The response stays private either way.'**
  String get forgotPasswordBody;

  /// No description provided for @forgotPasswordAction.
  ///
  /// In en, this message translates to:
  /// **'Send reset link'**
  String get forgotPasswordAction;

  /// No description provided for @forgotPasswordLink.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get forgotPasswordLink;

  /// No description provided for @recoverySent.
  ///
  /// In en, this message translates to:
  /// **'If the account exists, a recovery link is on its way.'**
  String get recoverySent;

  /// No description provided for @checkYourEmailTitle.
  ///
  /// In en, this message translates to:
  /// **'Check your email'**
  String get checkYourEmailTitle;

  /// No description provided for @checkYourEmailBody.
  ///
  /// In en, this message translates to:
  /// **'Confirm your address using the link we sent, then sign in.'**
  String get checkYourEmailBody;

  /// No description provided for @authErrorUnauthorized.
  ///
  /// In en, this message translates to:
  /// **'That email and password do not match an account.'**
  String get authErrorUnauthorized;

  /// No description provided for @authErrorValidation.
  ///
  /// In en, this message translates to:
  /// **'Please check the details you entered.'**
  String get authErrorValidation;

  /// No description provided for @authErrorNetwork.
  ///
  /// In en, this message translates to:
  /// **'We could not reach Lookta. Check your connection.'**
  String get authErrorNetwork;

  /// No description provided for @authErrorUnknown.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get authErrorUnknown;

  /// No description provided for @setPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Set a new password'**
  String get setPasswordTitle;

  /// No description provided for @setPasswordRestoring.
  ///
  /// In en, this message translates to:
  /// **'Restoring your recovery session…'**
  String get setPasswordRestoring;

  /// No description provided for @setPasswordNew.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get setPasswordNew;

  /// No description provided for @setPasswordConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get setPasswordConfirm;

  /// No description provided for @setPasswordMismatch.
  ///
  /// In en, this message translates to:
  /// **'Both passwords must match.'**
  String get setPasswordMismatch;

  /// No description provided for @setPasswordAction.
  ///
  /// In en, this message translates to:
  /// **'Update password'**
  String get setPasswordAction;

  /// No description provided for @setPasswordInvalidTitle.
  ///
  /// In en, this message translates to:
  /// **'This link is no longer valid'**
  String get setPasswordInvalidTitle;

  /// No description provided for @setPasswordInvalidBody.
  ///
  /// In en, this message translates to:
  /// **'Recovery links expire. Request a new one to continue.'**
  String get setPasswordInvalidBody;

  /// No description provided for @setPasswordRequestNew.
  ///
  /// In en, this message translates to:
  /// **'Request a new link'**
  String get setPasswordRequestNew;

  /// No description provided for @setPasswordSuccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Password updated'**
  String get setPasswordSuccessTitle;

  /// No description provided for @setPasswordSuccessBody.
  ///
  /// In en, this message translates to:
  /// **'You can continue using Lookta with your new password.'**
  String get setPasswordSuccessBody;

  /// No description provided for @continueAction.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueAction;

  /// No description provided for @countryQA.
  ///
  /// In en, this message translates to:
  /// **'Qatar'**
  String get countryQA;

  /// No description provided for @countryOM.
  ///
  /// In en, this message translates to:
  /// **'Oman'**
  String get countryOM;

  /// No description provided for @countryBH.
  ///
  /// In en, this message translates to:
  /// **'Bahrain'**
  String get countryBH;

  /// No description provided for @countryKW.
  ///
  /// In en, this message translates to:
  /// **'Kuwait'**
  String get countryKW;

  /// No description provided for @accountTools.
  ///
  /// In en, this message translates to:
  /// **'Account tools'**
  String get accountTools;

  /// Group label above the curator and administrator console links on Profile.
  ///
  /// In en, this message translates to:
  /// **'Workspaces'**
  String get workspaces;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @notificationsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing to read yet'**
  String get notificationsEmptyTitle;

  /// No description provided for @notificationsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Product, saved-search, and watchlist updates arrive here.'**
  String get notificationsEmptyBody;

  /// No description provided for @notificationsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Notifications could not be loaded.'**
  String get notificationsLoadFailed;

  /// No description provided for @notificationDestinationGone.
  ///
  /// In en, this message translates to:
  /// **'That destination is no longer available.'**
  String get notificationDestinationGone;

  /// No description provided for @unreadNotifications.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No unread notifications} one{One unread notification} other{{count} unread notifications}}'**
  String unreadNotifications(int count);

  /// No description provided for @deviceNotifications.
  ///
  /// In en, this message translates to:
  /// **'Device notifications'**
  String get deviceNotifications;

  /// No description provided for @deviceNotificationsBody.
  ///
  /// In en, this message translates to:
  /// **'Receive saved-search and watchlist alerts on this device.'**
  String get deviceNotificationsBody;

  /// No description provided for @deviceNotificationsDenied.
  ///
  /// In en, this message translates to:
  /// **'This device refused notification permission.'**
  String get deviceNotificationsDenied;

  /// No description provided for @monitoringSignInTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to monitor products'**
  String get monitoringSignInTitle;

  /// No description provided for @monitoringSignInBody.
  ///
  /// In en, this message translates to:
  /// **'Saved searches, watchlists, and notifications belong to an account, so they follow you between devices.'**
  String get monitoringSignInBody;

  /// No description provided for @savedSearches.
  ///
  /// In en, this message translates to:
  /// **'Saved searches'**
  String get savedSearches;

  /// No description provided for @savedSearchesEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No saved searches'**
  String get savedSearchesEmptyTitle;

  /// No description provided for @savedSearchesEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Save a search from the search screen and Lookta will watch it for new products.'**
  String get savedSearchesEmptyBody;

  /// No description provided for @savedSearchesLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Saved searches could not be loaded.'**
  String get savedSearchesLoadFailed;

  /// No description provided for @saveThisSearch.
  ///
  /// In en, this message translates to:
  /// **'Save this search'**
  String get saveThisSearch;

  /// No description provided for @savedSearchNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Search name'**
  String get savedSearchNameLabel;

  /// No description provided for @savedSearchNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Give the search a name.'**
  String get savedSearchNameRequired;

  /// No description provided for @savedSearchAllProducts.
  ///
  /// In en, this message translates to:
  /// **'All products'**
  String get savedSearchAllProducts;

  /// No description provided for @savedSearchSaved.
  ///
  /// In en, this message translates to:
  /// **'The search was saved.'**
  String get savedSearchSaved;

  /// No description provided for @savedSearchDigest.
  ///
  /// In en, this message translates to:
  /// **'{hours, plural, one{Checked hourly} other{Checked every {hours} hours}}'**
  String savedSearchDigest(int hours);

  /// No description provided for @savedSearchDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this saved search? Its delivery history is removed with it.'**
  String get savedSearchDeleteConfirm;

  /// No description provided for @watchlists.
  ///
  /// In en, this message translates to:
  /// **'Watchlists'**
  String get watchlists;

  /// No description provided for @watchlistsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No watchlists'**
  String get watchlistsEmptyTitle;

  /// No description provided for @watchlistsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Create a list, then watch products and categories for price, promotion, and availability changes.'**
  String get watchlistsEmptyBody;

  /// No description provided for @watchlistsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Watchlists could not be loaded.'**
  String get watchlistsLoadFailed;

  /// No description provided for @watchlistNameLabel.
  ///
  /// In en, this message translates to:
  /// **'List name'**
  String get watchlistNameLabel;

  /// No description provided for @watchlistNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Give the list a name.'**
  String get watchlistNameRequired;

  /// No description provided for @createWatchlist.
  ///
  /// In en, this message translates to:
  /// **'Create list'**
  String get createWatchlist;

  /// No description provided for @watchlistNeverChecked.
  ///
  /// In en, this message translates to:
  /// **'The hourly check has not run for this list yet.'**
  String get watchlistNeverChecked;

  /// No description provided for @watchlistItemsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing is being watched in this list yet.'**
  String get watchlistItemsEmpty;

  /// No description provided for @watchlistAddCategory.
  ///
  /// In en, this message translates to:
  /// **'Watch a category'**
  String get watchlistAddCategory;

  /// No description provided for @watchlistDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this list? Its watched items and alert history are removed with it.'**
  String get watchlistDeleteConfirm;

  /// No description provided for @watchlistAlerts.
  ///
  /// In en, this message translates to:
  /// **'Recent changes'**
  String get watchlistAlerts;

  /// No description provided for @watchlistAlertsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No changes have been detected yet.'**
  String get watchlistAlertsEmpty;

  /// No description provided for @watchProduct.
  ///
  /// In en, this message translates to:
  /// **'Watch'**
  String get watchProduct;

  /// No description provided for @watchingProduct.
  ///
  /// In en, this message translates to:
  /// **'Watching'**
  String get watchingProduct;

  /// No description provided for @watchProductAdded.
  ///
  /// In en, this message translates to:
  /// **'Added to {list}.'**
  String watchProductAdded(String list);

  /// No description provided for @watchDefaultListName.
  ///
  /// In en, this message translates to:
  /// **'Watched products'**
  String get watchDefaultListName;

  /// No description provided for @changeKeyPrice.
  ///
  /// In en, this message translates to:
  /// **'Price change'**
  String get changeKeyPrice;

  /// No description provided for @changeKeyPromotion.
  ///
  /// In en, this message translates to:
  /// **'Promotion change'**
  String get changeKeyPromotion;

  /// No description provided for @changeKeyAvailability.
  ///
  /// In en, this message translates to:
  /// **'Availability change'**
  String get changeKeyAvailability;

  /// No description provided for @changeKeyNewProduct.
  ///
  /// In en, this message translates to:
  /// **'New product in a watched category'**
  String get changeKeyNewProduct;

  /// No description provided for @pauseAction.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pauseAction;

  /// No description provided for @resumeAction.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get resumeAction;

  /// No description provided for @pausedStatus.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get pausedStatus;

  /// No description provided for @activeStatus.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get activeStatus;

  /// No description provided for @relativeJustNow.
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get relativeJustNow;

  /// No description provided for @relativeMinutesAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{A minute ago} other{{count} minutes ago}}'**
  String relativeMinutesAgo(int count);

  /// No description provided for @relativeHoursAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{An hour ago} other{{count} hours ago}}'**
  String relativeHoursAgo(int count);

  /// No description provided for @engagementActionFailed.
  ///
  /// In en, this message translates to:
  /// **'That change could not be saved. Please try again.'**
  String get engagementActionFailed;

  /// No description provided for @curatorWorkloadTitle.
  ///
  /// In en, this message translates to:
  /// **'Your editorial workload'**
  String get curatorWorkloadTitle;

  /// No description provided for @curatorWorkloadBody.
  ///
  /// In en, this message translates to:
  /// **'Only the products you own. Administrators decide what gets published.'**
  String get curatorWorkloadBody;

  /// No description provided for @curatorWorkloadFailed.
  ///
  /// In en, this message translates to:
  /// **'Your workload could not be loaded.'**
  String get curatorWorkloadFailed;

  /// No description provided for @statusDraft.
  ///
  /// In en, this message translates to:
  /// **'Drafts'**
  String get statusDraft;

  /// No description provided for @statusPending.
  ///
  /// In en, this message translates to:
  /// **'Awaiting review'**
  String get statusPending;

  /// No description provided for @statusApproved.
  ///
  /// In en, this message translates to:
  /// **'Published'**
  String get statusApproved;

  /// No description provided for @statusRejected.
  ///
  /// In en, this message translates to:
  /// **'Returned to you'**
  String get statusRejected;

  /// No description provided for @statusUnpublished.
  ///
  /// In en, this message translates to:
  /// **'Unpublished'**
  String get statusUnpublished;

  /// No description provided for @statusUnknown.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get statusUnknown;

  /// No description provided for @statusAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get statusAll;

  /// No description provided for @myProducts.
  ///
  /// In en, this message translates to:
  /// **'My products'**
  String get myProducts;

  /// No description provided for @myProductsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No products yet'**
  String get myProductsEmptyTitle;

  /// No description provided for @myProductsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Start from an AliExpress link. Lookta validates the source before you write anything.'**
  String get myProductsEmptyBody;

  /// No description provided for @myProductsNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No products match this filter.'**
  String get myProductsNoMatch;

  /// No description provided for @myProductsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Your products could not be loaded.'**
  String get myProductsLoadFailed;

  /// No description provided for @myProductsSearch.
  ///
  /// In en, this message translates to:
  /// **'Search your products'**
  String get myProductsSearch;

  /// No description provided for @productRevision.
  ///
  /// In en, this message translates to:
  /// **'Revision {value}'**
  String productRevision(int value);

  /// No description provided for @administratorFeedback.
  ///
  /// In en, this message translates to:
  /// **'Administrator feedback'**
  String get administratorFeedback;

  /// No description provided for @openEditor.
  ///
  /// In en, this message translates to:
  /// **'Open editor'**
  String get openEditor;

  /// No description provided for @viewPublicPage.
  ///
  /// In en, this message translates to:
  /// **'View public page'**
  String get viewPublicPage;

  /// No description provided for @awaitingReviewNote.
  ///
  /// In en, this message translates to:
  /// **'Submitted. Editing reopens only if an administrator returns it.'**
  String get awaitingReviewNote;

  /// No description provided for @editProduct.
  ///
  /// In en, this message translates to:
  /// **'Edit product'**
  String get editProduct;

  /// No description provided for @editProductLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'This product could not be opened.'**
  String get editProductLoadFailed;

  /// No description provided for @sourceEvidence.
  ///
  /// In en, this message translates to:
  /// **'Source evidence'**
  String get sourceEvidence;

  /// No description provided for @sourceEvidenceBody.
  ///
  /// In en, this message translates to:
  /// **'Provider facts stay exactly as ingested. Editing never overwrites them.'**
  String get sourceEvidenceBody;

  /// No description provided for @revisionHistory.
  ///
  /// In en, this message translates to:
  /// **'Revision history'**
  String get revisionHistory;

  /// No description provided for @revisionHistoryBody.
  ///
  /// In en, this message translates to:
  /// **'Every save and submission is recorded. There is no restore action yet.'**
  String get revisionHistoryBody;

  /// No description provided for @noRevisions.
  ///
  /// In en, this message translates to:
  /// **'No revisions recorded yet.'**
  String get noRevisions;

  /// No description provided for @campaignsTitle.
  ///
  /// In en, this message translates to:
  /// **'Campaigns'**
  String get campaignsTitle;

  /// No description provided for @campaignsBody.
  ///
  /// In en, this message translates to:
  /// **'Group already-approved products behind a schedule. A campaign is independent of the product draft workflow.'**
  String get campaignsBody;

  /// No description provided for @campaignsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No campaigns yet'**
  String get campaignsEmptyTitle;

  /// No description provided for @campaignsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Create one to schedule a set of approved products together.'**
  String get campaignsEmptyBody;

  /// No description provided for @campaignsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Your campaigns could not be loaded.'**
  String get campaignsLoadFailed;

  /// No description provided for @newCampaign.
  ///
  /// In en, this message translates to:
  /// **'New campaign'**
  String get newCampaign;

  /// No description provided for @campaignTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get campaignTitleLabel;

  /// No description provided for @campaignDescriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get campaignDescriptionLabel;

  /// No description provided for @campaignLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'This campaign could not be opened.'**
  String get campaignLoadFailed;

  /// No description provided for @campaignLockedTitle.
  ///
  /// In en, this message translates to:
  /// **'No longer a draft'**
  String get campaignLockedTitle;

  /// No description provided for @campaignLockedBody.
  ///
  /// In en, this message translates to:
  /// **'The title, description, and products of this campaign cannot be edited here anymore.'**
  String get campaignLockedBody;

  /// No description provided for @campaignStartsAtLabel.
  ///
  /// In en, this message translates to:
  /// **'Starts'**
  String get campaignStartsAtLabel;

  /// No description provided for @campaignEndsAtLabel.
  ///
  /// In en, this message translates to:
  /// **'Ends'**
  String get campaignEndsAtLabel;

  /// No description provided for @campaignSaved.
  ///
  /// In en, this message translates to:
  /// **'Campaign saved.'**
  String get campaignSaved;

  /// No description provided for @campaignStatusUpdated.
  ///
  /// In en, this message translates to:
  /// **'Campaign updated.'**
  String get campaignStatusUpdated;

  /// No description provided for @campaignScheduleRequiresDates.
  ///
  /// In en, this message translates to:
  /// **'A start and end date are required before scheduling.'**
  String get campaignScheduleRequiresDates;

  /// No description provided for @scheduleCampaign.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get scheduleCampaign;

  /// No description provided for @cancelCampaignSchedule.
  ///
  /// In en, this message translates to:
  /// **'Back to draft'**
  String get cancelCampaignSchedule;

  /// No description provided for @endCampaignEarly.
  ///
  /// In en, this message translates to:
  /// **'End campaign'**
  String get endCampaignEarly;

  /// No description provided for @campaignItemsTitle.
  ///
  /// In en, this message translates to:
  /// **'Products in this campaign'**
  String get campaignItemsTitle;

  /// No description provided for @campaignItemsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No products added yet.'**
  String get campaignItemsEmpty;

  /// No description provided for @curatorPerformanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Affiliate performance'**
  String get curatorPerformanceTitle;

  /// No description provided for @curatorPerformanceWindow.
  ///
  /// In en, this message translates to:
  /// **'30-day model'**
  String get curatorPerformanceWindow;

  /// No description provided for @curatorPerformanceBody.
  ///
  /// In en, this message translates to:
  /// **'Clicks are measured. Everything beside them is modelled from the orders AliExpress has reported, and stays an estimate until it settles.'**
  String get curatorPerformanceBody;

  /// No description provided for @curatorPerformanceEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing to model yet'**
  String get curatorPerformanceEmptyTitle;

  /// No description provided for @curatorPerformanceEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Earnings appear here after the next order pull.'**
  String get curatorPerformanceEmptyBody;

  /// No description provided for @curatorPerformancePending.
  ///
  /// In en, this message translates to:
  /// **'Awaiting orders'**
  String get curatorPerformancePending;

  /// No description provided for @curatorPerformanceCategories.
  ///
  /// In en, this message translates to:
  /// **'Strongest categories by clicks'**
  String get curatorPerformanceCategories;

  /// No description provided for @statAttributedOrders.
  ///
  /// In en, this message translates to:
  /// **'Attributed orders'**
  String get statAttributedOrders;

  /// No description provided for @statConversionRate.
  ///
  /// In en, this message translates to:
  /// **'Conversion rate'**
  String get statConversionRate;

  /// No description provided for @statAttributedValue.
  ///
  /// In en, this message translates to:
  /// **'Attributed value (modelled)'**
  String get statAttributedValue;

  /// No description provided for @statEstimatedCommission.
  ///
  /// In en, this message translates to:
  /// **'Estimated commission (modelled)'**
  String get statEstimatedCommission;

  /// No description provided for @statSettledCommission.
  ///
  /// In en, this message translates to:
  /// **'Settled commission'**
  String get statSettledCommission;

  /// No description provided for @categoryClicks.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 click} other{{count} clicks}}'**
  String categoryClicks(int count);

  /// No description provided for @campaignPerformanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Campaign performance'**
  String get campaignPerformanceTitle;

  /// No description provided for @campaignPerformanceAttribution.
  ///
  /// In en, this message translates to:
  /// **'Orders use last campaign click for the same product within 30 days.'**
  String get campaignPerformanceAttribution;

  /// No description provided for @campaignPerformanceEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Campaign earnings appear here after the next order pull.'**
  String get campaignPerformanceEmptyBody;

  /// No description provided for @campaignAddProduct.
  ///
  /// In en, this message translates to:
  /// **'Add product'**
  String get campaignAddProduct;

  /// No description provided for @campaignRemoveProduct.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get campaignRemoveProduct;

  /// No description provided for @campaignNoEligibleProducts.
  ///
  /// In en, this message translates to:
  /// **'No more approved products to add.'**
  String get campaignNoEligibleProducts;

  /// No description provided for @campaignStatusDraft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get campaignStatusDraft;

  /// No description provided for @campaignStatusScheduled.
  ///
  /// In en, this message translates to:
  /// **'Scheduled'**
  String get campaignStatusScheduled;

  /// No description provided for @campaignStatusPublished.
  ///
  /// In en, this message translates to:
  /// **'Live'**
  String get campaignStatusPublished;

  /// No description provided for @campaignStatusArchived.
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get campaignStatusArchived;

  /// No description provided for @heroImage.
  ///
  /// In en, this message translates to:
  /// **'Hero image'**
  String get heroImage;

  /// No description provided for @noSourceImages.
  ///
  /// In en, this message translates to:
  /// **'This product has no stored images yet.'**
  String get noSourceImages;

  /// No description provided for @imageFullFrame.
  ///
  /// In en, this message translates to:
  /// **'Full frame'**
  String get imageFullFrame;

  /// No description provided for @imageCropped.
  ///
  /// In en, this message translates to:
  /// **'Cropped'**
  String get imageCropped;

  /// No description provided for @cropImage.
  ///
  /// In en, this message translates to:
  /// **'Crop image'**
  String get cropImage;

  /// No description provided for @productImages.
  ///
  /// In en, this message translates to:
  /// **'Images'**
  String get productImages;

  /// No description provided for @productImagesBody.
  ///
  /// In en, this message translates to:
  /// **'Order the gallery, choose the hero, and add your own photographs. Nothing changes until you save the draft.'**
  String get productImagesBody;

  /// No description provided for @productImagesReadOnlyBody.
  ///
  /// In en, this message translates to:
  /// **'The gallery as it stands. It can be changed again only while the product is a draft.'**
  String get productImagesReadOnlyBody;

  /// No description provided for @imagePosition.
  ///
  /// In en, this message translates to:
  /// **'Image {position} of {total}'**
  String imagePosition(int position, int total);

  /// No description provided for @makeHeroImage.
  ///
  /// In en, this message translates to:
  /// **'Make hero image'**
  String get makeHeroImage;

  /// No description provided for @dragImagesToReorder.
  ///
  /// In en, this message translates to:
  /// **'Drag an image by its handle to reorder the gallery.'**
  String get dragImagesToReorder;

  /// No description provided for @dragImageHandle.
  ///
  /// In en, this message translates to:
  /// **'Drag to reorder'**
  String get dragImageHandle;

  /// No description provided for @moveImageEarlier.
  ///
  /// In en, this message translates to:
  /// **'Move earlier'**
  String get moveImageEarlier;

  /// No description provided for @moveImageLater.
  ///
  /// In en, this message translates to:
  /// **'Move later'**
  String get moveImageLater;

  /// No description provided for @hideImage.
  ///
  /// In en, this message translates to:
  /// **'Hide image'**
  String get hideImage;

  /// No description provided for @showImage.
  ///
  /// In en, this message translates to:
  /// **'Show image'**
  String get showImage;

  /// No description provided for @hiddenImageLabel.
  ///
  /// In en, this message translates to:
  /// **'Hidden'**
  String get hiddenImageLabel;

  /// No description provided for @productVariantsBody.
  ///
  /// In en, this message translates to:
  /// **'Options are imported from the provider listing, so they cannot be written here. Put them in the order a shopper should read them, or remove one that does not belong. Nothing changes until you save the draft.'**
  String get productVariantsBody;

  /// No description provided for @productVariantsReadOnlyBody.
  ///
  /// In en, this message translates to:
  /// **'The options as they stand. They can be changed again only while the product is a draft.'**
  String get productVariantsReadOnlyBody;

  /// No description provided for @refreshVariants.
  ///
  /// In en, this message translates to:
  /// **'Re-read options from the source'**
  String get refreshVariants;

  /// No description provided for @refreshVariantsHelp.
  ///
  /// In en, this message translates to:
  /// **'Fetches the options AliExpress lists right now, with their prices and per-option photographs. Your own text is not touched.'**
  String get refreshVariantsHelp;

  /// No description provided for @variantsRefreshed.
  ///
  /// In en, this message translates to:
  /// **'{added, plural, =0{No new options.} =1{One option added.} other{{added} options added.}} {removed, plural, =0{}=1{One option is no longer sold.} other{{removed} options are no longer sold.}} {withImage, plural, =0{The seller publishes no photograph for any option.} =1{One option now has its own photograph.} other{{withImage} options now have their own photographs.}}'**
  String variantsRefreshed(int added, int removed, int withImage);

  /// No description provided for @variantsUnchanged.
  ///
  /// In en, this message translates to:
  /// **'The source lists the same options it already had.'**
  String get variantsUnchanged;

  /// No description provided for @noProductVariants.
  ///
  /// In en, this message translates to:
  /// **'The provider listed no options for this product.'**
  String get noProductVariants;

  /// No description provided for @variantPosition.
  ///
  /// In en, this message translates to:
  /// **'Option {position} of {total}'**
  String variantPosition(int position, int total);

  /// No description provided for @moveVariantEarlier.
  ///
  /// In en, this message translates to:
  /// **'Move option earlier'**
  String get moveVariantEarlier;

  /// No description provided for @moveVariantLater.
  ///
  /// In en, this message translates to:
  /// **'Move option later'**
  String get moveVariantLater;

  /// No description provided for @removeVariant.
  ///
  /// In en, this message translates to:
  /// **'Remove option'**
  String get removeVariant;

  /// No description provided for @blockerHeroImage.
  ///
  /// In en, this message translates to:
  /// **'Add at least one image; the first becomes the hero.'**
  String get blockerHeroImage;

  /// No description provided for @editorialContent.
  ///
  /// In en, this message translates to:
  /// **'Editorial content'**
  String get editorialContent;

  /// No description provided for @titleArLabel.
  ///
  /// In en, this message translates to:
  /// **'Title (Arabic)'**
  String get titleArLabel;

  /// No description provided for @titleArRequired.
  ///
  /// In en, this message translates to:
  /// **'An Arabic title is required.'**
  String get titleArRequired;

  /// No description provided for @descriptionArLabel.
  ///
  /// In en, this message translates to:
  /// **'Description (Arabic)'**
  String get descriptionArLabel;

  /// No description provided for @editorialReasonArLabel.
  ///
  /// In en, this message translates to:
  /// **'Why it made the edit (Arabic)'**
  String get editorialReasonArLabel;

  /// No description provided for @prosLabel.
  ///
  /// In en, this message translates to:
  /// **'Strengths, one per line'**
  String get prosLabel;

  /// No description provided for @consLabel.
  ///
  /// In en, this message translates to:
  /// **'Reservations, one per line'**
  String get consLabel;

  /// No description provided for @useCasesLabel.
  ///
  /// In en, this message translates to:
  /// **'Use cases, one per line'**
  String get useCasesLabel;

  /// No description provided for @curatorRatingFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Curator rating: {value} / 5'**
  String curatorRatingFieldLabel(String value);

  /// No description provided for @curatorRatingHelp.
  ///
  /// In en, this message translates to:
  /// **'An internal Lookta evaluation from 0 to 5. It is never shown as a shopper review.'**
  String get curatorRatingHelp;

  /// No description provided for @saveDraftAction.
  ///
  /// In en, this message translates to:
  /// **'Save draft'**
  String get saveDraftAction;

  /// No description provided for @draftSaved.
  ///
  /// In en, this message translates to:
  /// **'Draft saved.'**
  String get draftSaved;

  /// No description provided for @submitForReview.
  ///
  /// In en, this message translates to:
  /// **'Submit for review'**
  String get submitForReview;

  /// No description provided for @submittedForReview.
  ///
  /// In en, this message translates to:
  /// **'Submitted for review.'**
  String get submittedForReview;

  /// No description provided for @submissionBlockedTitle.
  ///
  /// In en, this message translates to:
  /// **'Not ready to submit'**
  String get submissionBlockedTitle;

  /// No description provided for @blockerDescription.
  ///
  /// In en, this message translates to:
  /// **'Add an Arabic description.'**
  String get blockerDescription;

  /// No description provided for @blockerEditorialReason.
  ///
  /// In en, this message translates to:
  /// **'Add the Arabic editorial rationale.'**
  String get blockerEditorialReason;

  /// No description provided for @blockerSpecifications.
  ///
  /// In en, this message translates to:
  /// **'Answer every required specification.'**
  String get blockerSpecifications;

  /// No description provided for @specifications.
  ///
  /// In en, this message translates to:
  /// **'Specifications'**
  String get specifications;

  /// No description provided for @noTemplateFields.
  ///
  /// In en, this message translates to:
  /// **'This category has no specification template yet, so there is nothing to fill in.'**
  String get noTemplateFields;

  /// No description provided for @requiredField.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get requiredField;

  /// No description provided for @numberFieldInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a number.'**
  String get numberFieldInvalid;

  /// No description provided for @unsupportedFieldType.
  ///
  /// In en, this message translates to:
  /// **'This version cannot edit this kind of field yet.'**
  String get unsupportedFieldType;

  /// No description provided for @answerYes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get answerYes;

  /// No description provided for @answerNo.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get answerNo;

  /// No description provided for @editorLockedTitle.
  ///
  /// In en, this message translates to:
  /// **'This product is locked'**
  String get editorLockedTitle;

  /// No description provided for @editorLockedBody.
  ///
  /// In en, this message translates to:
  /// **'Only a draft or a product an administrator returned can be edited.'**
  String get editorLockedBody;

  /// No description provided for @curatorConflict.
  ///
  /// In en, this message translates to:
  /// **'This product changed somewhere else. Reload it before saving again.'**
  String get curatorConflict;

  /// No description provided for @curatorForbidden.
  ///
  /// In en, this message translates to:
  /// **'The backend refused this change for your account.'**
  String get curatorForbidden;

  /// No description provided for @curatorValidation.
  ///
  /// In en, this message translates to:
  /// **'The backend rejected these values.'**
  String get curatorValidation;

  /// No description provided for @curatorDuplicate.
  ///
  /// In en, this message translates to:
  /// **'Something with this address already exists. Give it a different address and try again.'**
  String get curatorDuplicate;

  /// No description provided for @curatorInUse.
  ///
  /// In en, this message translates to:
  /// **'This is still being used by something else, so it cannot be removed yet.'**
  String get curatorInUse;

  /// No description provided for @curatorNotFound.
  ///
  /// In en, this message translates to:
  /// **'This product no longer exists.'**
  String get curatorNotFound;

  /// No description provided for @curatorUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The change could not be completed.'**
  String get curatorUnavailable;

  /// No description provided for @reloadAction.
  ///
  /// In en, this message translates to:
  /// **'Reload'**
  String get reloadAction;

  /// No description provided for @draftCategoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get draftCategoryLabel;

  /// No description provided for @draftCategoryRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose a category for this draft.'**
  String get draftCategoryRequired;

  /// No description provided for @reclassifyHelp.
  ///
  /// In en, this message translates to:
  /// **'The category decides which specification template this product answers.'**
  String get reclassifyHelp;

  /// No description provided for @reclassifyTitle.
  ///
  /// In en, this message translates to:
  /// **'Move to another category?'**
  String get reclassifyTitle;

  /// No description provided for @reclassifyBody.
  ///
  /// In en, this message translates to:
  /// **'Unsaved changes are saved first. The specifications recorded against this category\'s template are cleared, and the new category\'s template takes their place. Everything else — the copy, the gallery, the options and the history — stays.'**
  String get reclassifyBody;

  /// No description provided for @reclassifyConfirm.
  ///
  /// In en, this message translates to:
  /// **'Move product'**
  String get reclassifyConfirm;

  /// No description provided for @productReclassified.
  ///
  /// In en, this message translates to:
  /// **'Product moved. Check the specifications the new category asks for.'**
  String get productReclassified;

  /// No description provided for @templateChangedOnSave.
  ///
  /// In en, this message translates to:
  /// **'Saved. This category now has a specification template — fill in what it asks for, then submit.'**
  String get templateChangedOnSave;

  /// No description provided for @createDraftAction.
  ///
  /// In en, this message translates to:
  /// **'Create draft'**
  String get createDraftAction;

  /// No description provided for @draftCreated.
  ///
  /// In en, this message translates to:
  /// **'Draft created. Continue in the editor.'**
  String get draftCreated;

  /// No description provided for @openExistingDraft.
  ///
  /// In en, this message translates to:
  /// **'Open the existing draft'**
  String get openExistingDraft;

  /// No description provided for @draftSourceTitleFallback.
  ///
  /// In en, this message translates to:
  /// **'Untitled source product'**
  String get draftSourceTitleFallback;

  /// No description provided for @draftSlugPreview.
  ///
  /// In en, this message translates to:
  /// **'Public slug: {value}'**
  String draftSlugPreview(String value);

  /// No description provided for @productTags.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get productTags;

  /// No description provided for @productTagsBody.
  ///
  /// In en, this message translates to:
  /// **'Tags are the shared discovery filters of the catalogue. Choose the ones a shopper would search for; only an administrator can create a new tag.'**
  String get productTagsBody;

  /// No description provided for @newTagLabel.
  ///
  /// In en, this message translates to:
  /// **'New tag'**
  String get newTagLabel;

  /// No description provided for @newTagHelp.
  ///
  /// In en, this message translates to:
  /// **'Adds it to the catalogue vocabulary for every curator.'**
  String get newTagHelp;

  /// No description provided for @addTagAction.
  ///
  /// In en, this message translates to:
  /// **'Add tag'**
  String get addTagAction;

  /// No description provided for @tagCreated.
  ///
  /// In en, this message translates to:
  /// **'Tag added to the catalogue.'**
  String get tagCreated;

  /// No description provided for @noTagsAvailable.
  ///
  /// In en, this message translates to:
  /// **'No tags have been created yet, so there is nothing to assign.'**
  String get noTagsAvailable;

  /// No description provided for @otherLanguages.
  ///
  /// In en, this message translates to:
  /// **'Other languages'**
  String get otherLanguages;

  /// No description provided for @otherLanguagesBody.
  ///
  /// In en, this message translates to:
  /// **'Arabic is written above and stays the main copy of the product. A language needs a title to be published; leave the title empty and that language is not published.'**
  String get otherLanguagesBody;

  /// No description provided for @translationFor.
  ///
  /// In en, this message translates to:
  /// **'Copy in {language}'**
  String translationFor(String language);

  /// No description provided for @titleLabel.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get titleLabel;

  /// No description provided for @descriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get descriptionLabel;

  /// No description provided for @editorialReasonLabel.
  ///
  /// In en, this message translates to:
  /// **'Why it made the edit'**
  String get editorialReasonLabel;

  /// No description provided for @discoverProducts.
  ///
  /// In en, this message translates to:
  /// **'Discover products'**
  String get discoverProducts;

  /// No description provided for @discoverBody.
  ///
  /// In en, this message translates to:
  /// **'Search AliExpress for candidates that ship to your market, ranked by the commission they pay.'**
  String get discoverBody;

  /// No description provided for @discoverFeedsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Hot products and promotion feeds are not available to this application key, so discovery searches the product catalogue only.'**
  String get discoverFeedsUnavailable;

  /// No description provided for @discoverKeywords.
  ///
  /// In en, this message translates to:
  /// **'Keywords'**
  String get discoverKeywords;

  /// No description provided for @discoverSearchAction.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get discoverSearchAction;

  /// No description provided for @minimumOrders.
  ///
  /// In en, this message translates to:
  /// **'Minimum orders · 30 days'**
  String get minimumOrders;

  /// No description provided for @minimumCommission.
  ///
  /// In en, this message translates to:
  /// **'Minimum commission %'**
  String get minimumCommission;

  /// No description provided for @minimumDiscount.
  ///
  /// In en, this message translates to:
  /// **'Minimum discount %'**
  String get minimumDiscount;

  /// No description provided for @includeZeroCommission.
  ///
  /// In en, this message translates to:
  /// **'Include products that pay no commission'**
  String get includeZeroCommission;

  /// No description provided for @discoverEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No candidates match'**
  String get discoverEmptyTitle;

  /// No description provided for @discoverEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Widen the keywords or lower a threshold. Only this page of provider results is ranked.'**
  String get discoverEmptyBody;

  /// No description provided for @discoverFailed.
  ///
  /// In en, this message translates to:
  /// **'Discovery could not be completed.'**
  String get discoverFailed;

  /// No description provided for @commissionPercent.
  ///
  /// In en, this message translates to:
  /// **'Commission {value}%'**
  String commissionPercent(String value);

  /// No description provided for @hotProductCommission.
  ///
  /// In en, this message translates to:
  /// **'Hot-product rate {value}%'**
  String hotProductCommission(String value);

  /// No description provided for @discountPercent.
  ///
  /// In en, this message translates to:
  /// **'{value}% off'**
  String discountPercent(String value);

  /// No description provided for @currencySubstituted.
  ///
  /// In en, this message translates to:
  /// **'AliExpress cannot quote in {requested}, so these prices are in {used}.'**
  String currencySubstituted(String requested, String used);

  /// No description provided for @selectedForImport.
  ///
  /// In en, this message translates to:
  /// **'{count} of {maximum} selected'**
  String selectedForImport(int count, int maximum);

  /// No description provided for @importSelected.
  ///
  /// In en, this message translates to:
  /// **'Import selected'**
  String get importSelected;

  /// No description provided for @alreadyInCatalogue.
  ///
  /// In en, this message translates to:
  /// **'Already in the catalogue'**
  String get alreadyInCatalogue;

  /// No description provided for @importProgress.
  ///
  /// In en, this message translates to:
  /// **'Importing {done} of {total}'**
  String importProgress(int done, int total);

  /// No description provided for @importTotals.
  ///
  /// In en, this message translates to:
  /// **'Imported {imported} · Skipped {skipped} · Failed {failed}'**
  String importTotals(int imported, int skipped, int failed);

  /// No description provided for @previousPage.
  ///
  /// In en, this message translates to:
  /// **'Previous page'**
  String get previousPage;

  /// No description provided for @nextPage.
  ///
  /// In en, this message translates to:
  /// **'Next page'**
  String get nextPage;

  /// No description provided for @pageNumber.
  ///
  /// In en, this message translates to:
  /// **'Page {value}'**
  String pageNumber(int value);

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @accountSettings.
  ///
  /// In en, this message translates to:
  /// **'Account settings'**
  String get accountSettings;

  /// No description provided for @displayNameTitle.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get displayNameTitle;

  /// No description provided for @displayNameBody.
  ///
  /// In en, this message translates to:
  /// **'How you appear to other people on Lookta.'**
  String get displayNameBody;

  /// No description provided for @displayNameSaved.
  ///
  /// In en, this message translates to:
  /// **'Name saved.'**
  String get displayNameSaved;

  /// No description provided for @changePasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get changePasswordTitle;

  /// No description provided for @changePasswordBody.
  ///
  /// In en, this message translates to:
  /// **'Your current password is required, so a borrowed phone cannot lock you out of your own account.'**
  String get changePasswordBody;

  /// No description provided for @currentPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get currentPasswordLabel;

  /// No description provided for @newPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get newPasswordLabel;

  /// No description provided for @changePasswordAction.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get changePasswordAction;

  /// No description provided for @passwordChanged.
  ///
  /// In en, this message translates to:
  /// **'Password changed.'**
  String get passwordChanged;

  /// No description provided for @closeAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Close account'**
  String get closeAccountTitle;

  /// No description provided for @closeAccountBody.
  ///
  /// In en, this message translates to:
  /// **'Your saved products, searches and alerts are removed. Anything you curated stays in the catalogue and is handed to another curator.'**
  String get closeAccountBody;

  /// No description provided for @closeAccountAction.
  ///
  /// In en, this message translates to:
  /// **'Close account'**
  String get closeAccountAction;

  /// No description provided for @closeAccountConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Close your account?'**
  String get closeAccountConfirmTitle;

  /// No description provided for @closeAccountConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'You will be signed out and this cannot be undone.'**
  String get closeAccountConfirmBody;

  /// No description provided for @closeAccountDeleted.
  ///
  /// In en, this message translates to:
  /// **'Your account has been deleted.'**
  String get closeAccountDeleted;

  /// No description provided for @closeAccountDeactivated.
  ///
  /// In en, this message translates to:
  /// **'Your account is closed. An administrator will reassign what you curated.'**
  String get closeAccountDeactivated;

  /// No description provided for @reassignProducts.
  ///
  /// In en, this message translates to:
  /// **'Reassign products'**
  String get reassignProducts;

  /// No description provided for @reassignBody.
  ///
  /// In en, this message translates to:
  /// **'Every product this account owns moves to the curator you choose. The catalogue keeps each entry.'**
  String get reassignBody;

  /// No description provided for @reassignConfirm.
  ///
  /// In en, this message translates to:
  /// **'Reassign'**
  String get reassignConfirm;

  /// No description provided for @reassignDone.
  ///
  /// In en, this message translates to:
  /// **'Products reassigned.'**
  String get reassignDone;

  /// No description provided for @reassignNoRecipient.
  ///
  /// In en, this message translates to:
  /// **'There is no other active curator to receive them.'**
  String get reassignNoRecipient;

  /// No description provided for @fieldCurator.
  ///
  /// In en, this message translates to:
  /// **'Curator'**
  String get fieldCurator;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @hide.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get hide;

  /// No description provided for @show.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get show;

  /// No description provided for @hidden.
  ///
  /// In en, this message translates to:
  /// **'Hidden'**
  String get hidden;

  /// No description provided for @rescan.
  ///
  /// In en, this message translates to:
  /// **'Scan again'**
  String get rescan;

  /// No description provided for @continueLabel.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueLabel;

  /// No description provided for @notYetMeasured.
  ///
  /// In en, this message translates to:
  /// **'Not measured yet'**
  String get notYetMeasured;

  /// No description provided for @unnamedAccount.
  ///
  /// In en, this message translates to:
  /// **'Unnamed account'**
  String get unnamedAccount;

  /// No description provided for @thisIsYou.
  ///
  /// In en, this message translates to:
  /// **'This is you'**
  String get thisIsYou;

  /// No description provided for @accountDisabled.
  ///
  /// In en, this message translates to:
  /// **'Disabled'**
  String get accountDisabled;

  /// No description provided for @activate.
  ///
  /// In en, this message translates to:
  /// **'Activate'**
  String get activate;

  /// No description provided for @deactivate.
  ///
  /// In en, this message translates to:
  /// **'Deactivate'**
  String get deactivate;

  /// No description provided for @navCategories.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get navCategories;

  /// No description provided for @navTemplates.
  ///
  /// In en, this message translates to:
  /// **'Templates'**
  String get navTemplates;

  /// No description provided for @navTags.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get navTags;

  /// No description provided for @navCollections.
  ///
  /// In en, this message translates to:
  /// **'Collections'**
  String get navCollections;

  /// No description provided for @navHomepageSections.
  ///
  /// In en, this message translates to:
  /// **'Homepage sections'**
  String get navHomepageSections;

  /// No description provided for @navSourceMapping.
  ///
  /// In en, this message translates to:
  /// **'Source mapping'**
  String get navSourceMapping;

  /// No description provided for @navMediaHealth.
  ///
  /// In en, this message translates to:
  /// **'Media health'**
  String get navMediaHealth;

  /// No description provided for @navEngagement.
  ///
  /// In en, this message translates to:
  /// **'Engagement'**
  String get navEngagement;

  /// No description provided for @engagementBody.
  ///
  /// In en, this message translates to:
  /// **'What shoppers did with the catalogue, over a trailing window.'**
  String get engagementBody;

  /// No description provided for @navEarnings.
  ///
  /// In en, this message translates to:
  /// **'Earnings'**
  String get navEarnings;

  /// No description provided for @earningsBody.
  ///
  /// In en, this message translates to:
  /// **'What the catalogue earned, and how far shoppers got towards an order.'**
  String get earningsBody;

  /// No description provided for @earningsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No orders recorded yet'**
  String get earningsEmptyTitle;

  /// No description provided for @earningsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Commissions appear here after the next order pull.'**
  String get earningsEmptyBody;

  /// No description provided for @earningsOrders.
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get earningsOrders;

  /// No description provided for @earningsSettled.
  ///
  /// In en, this message translates to:
  /// **'Settled'**
  String get earningsSettled;

  /// No description provided for @earningsInvalid.
  ///
  /// In en, this message translates to:
  /// **'Invalid'**
  String get earningsInvalid;

  /// No description provided for @earningsPaidGmv.
  ///
  /// In en, this message translates to:
  /// **'Paid (GMV)'**
  String get earningsPaidGmv;

  /// No description provided for @earningsEstimatedCommission.
  ///
  /// In en, this message translates to:
  /// **'Estimated commission'**
  String get earningsEstimatedCommission;

  /// No description provided for @earningsSettledCommission.
  ///
  /// In en, this message translates to:
  /// **'Settled commission'**
  String get earningsSettledCommission;

  /// No description provided for @earningsAwaitingOrders.
  ///
  /// In en, this message translates to:
  /// **'After the next order pull'**
  String get earningsAwaitingOrders;

  /// No description provided for @earningsMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get earningsMonthly;

  /// No description provided for @earningsMonthlyEmpty.
  ///
  /// In en, this message translates to:
  /// **'Each month appears here once it records an order.'**
  String get earningsMonthlyEmpty;

  /// No description provided for @earningsTopProducts.
  ///
  /// In en, this message translates to:
  /// **'Top products'**
  String get earningsTopProducts;

  /// No description provided for @earningsTopProductsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Products appear here once an order names one.'**
  String get earningsTopProductsEmpty;

  /// No description provided for @earningsTopCurators.
  ///
  /// In en, this message translates to:
  /// **'Top curators'**
  String get earningsTopCurators;

  /// No description provided for @earningsTopCuratorsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Curators appear here once an order names one of their products.'**
  String get earningsTopCuratorsEmpty;

  /// No description provided for @earningsUntitledProduct.
  ///
  /// In en, this message translates to:
  /// **'Untitled product'**
  String get earningsUntitledProduct;

  /// No description provided for @earningsUnnamedCurator.
  ///
  /// In en, this message translates to:
  /// **'Unnamed curator'**
  String get earningsUnnamedCurator;

  /// No description provided for @earningsOrderCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No orders} =1{1 order} other{{count} orders}}'**
  String earningsOrderCount(int count);

  /// No description provided for @earningsFunnel.
  ///
  /// In en, this message translates to:
  /// **'Funnel'**
  String get earningsFunnel;

  /// No description provided for @earningsImpressions.
  ///
  /// In en, this message translates to:
  /// **'Impressions'**
  String get earningsImpressions;

  /// No description provided for @earningsAffiliateClicks.
  ///
  /// In en, this message translates to:
  /// **'Affiliate clicks'**
  String get earningsAffiliateClicks;

  /// No description provided for @earningsClickThroughRate.
  ///
  /// In en, this message translates to:
  /// **'Click-through rate'**
  String get earningsClickThroughRate;

  /// No description provided for @earningsAttributedOrders.
  ///
  /// In en, this message translates to:
  /// **'Attributed orders'**
  String get earningsAttributedOrders;

  /// No description provided for @earningsAttributedCommission.
  ///
  /// In en, this message translates to:
  /// **'Attributed commission'**
  String get earningsAttributedCommission;

  /// No description provided for @earningsAttributionUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Not measured: every affiliate link shares one tracking id, so no order can be traced back to a click.'**
  String get earningsAttributionUnavailable;

  /// No description provided for @earningsEstimatedPaidCommission.
  ///
  /// In en, this message translates to:
  /// **'Estimated paid commission'**
  String get earningsEstimatedPaidCommission;

  /// No description provided for @earningsEstimatedFinishedCommission.
  ///
  /// In en, this message translates to:
  /// **'Estimated finished commission'**
  String get earningsEstimatedFinishedCommission;

  /// No description provided for @earningsPullOrders.
  ///
  /// In en, this message translates to:
  /// **'Pull latest orders'**
  String get earningsPullOrders;

  /// No description provided for @analyticsWindow.
  ///
  /// In en, this message translates to:
  /// **'Reporting period'**
  String get analyticsWindow;

  /// No description provided for @analyticsWindowDays.
  ///
  /// In en, this message translates to:
  /// **'Last {days} days'**
  String analyticsWindowDays(int days);

  /// No description provided for @engagementEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing recorded yet'**
  String get engagementEmptyTitle;

  /// No description provided for @engagementEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Views, saves, and outbound taps appear here as shoppers browse.'**
  String get engagementEmptyBody;

  /// No description provided for @statViews.
  ///
  /// In en, this message translates to:
  /// **'Views'**
  String get statViews;

  /// No description provided for @statSaves.
  ///
  /// In en, this message translates to:
  /// **'Saves'**
  String get statSaves;

  /// No description provided for @statClicks.
  ///
  /// In en, this message translates to:
  /// **'Outbound taps'**
  String get statClicks;

  /// No description provided for @statShares.
  ///
  /// In en, this message translates to:
  /// **'Shares'**
  String get statShares;

  /// No description provided for @statReach.
  ///
  /// In en, this message translates to:
  /// **'People reached'**
  String get statReach;

  /// No description provided for @statSignedInShare.
  ///
  /// In en, this message translates to:
  /// **'Signed in'**
  String get statSignedInShare;

  /// No description provided for @statFollowers.
  ///
  /// In en, this message translates to:
  /// **'Followers'**
  String get statFollowers;

  /// No description provided for @engagementByCountry.
  ///
  /// In en, this message translates to:
  /// **'Outbound taps by country'**
  String get engagementByCountry;

  /// No description provided for @engagementByPlacement.
  ///
  /// In en, this message translates to:
  /// **'Outbound taps by placement'**
  String get engagementByPlacement;

  /// No description provided for @engagementTopProducts.
  ///
  /// In en, this message translates to:
  /// **'Busiest products'**
  String get engagementTopProducts;

  /// No description provided for @engagementNoBreakdown.
  ///
  /// In en, this message translates to:
  /// **'Nothing in this window.'**
  String get engagementNoBreakdown;

  /// No description provided for @curatorStatsTitle.
  ///
  /// In en, this message translates to:
  /// **'Your reach'**
  String get curatorStatsTitle;

  /// No description provided for @curatorStatsBody.
  ///
  /// In en, this message translates to:
  /// **'Views, saves, and outbound taps across your approved products.'**
  String get curatorStatsBody;

  /// No description provided for @curatorStatsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Your products have not been seen yet in this period.'**
  String get curatorStatsEmpty;

  /// No description provided for @lastSubmittedAt.
  ///
  /// In en, this message translates to:
  /// **'Last submitted {when}'**
  String lastSubmittedAt(String when);

  /// No description provided for @neverSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Never submitted'**
  String get neverSubmitted;

  /// No description provided for @followingFeedTitle.
  ///
  /// In en, this message translates to:
  /// **'From creators you follow'**
  String get followingFeedTitle;

  /// No description provided for @followingFeedEmpty.
  ///
  /// In en, this message translates to:
  /// **'Follow a curator to see their newest work here.'**
  String get followingFeedEmpty;

  /// No description provided for @deleteDraft.
  ///
  /// In en, this message translates to:
  /// **'Delete draft'**
  String get deleteDraft;

  /// No description provided for @deleteDraftConfirm.
  ///
  /// In en, this message translates to:
  /// **'This removes the draft and everything staged on it. Approved products are never deletable here.'**
  String get deleteDraftConfirm;

  /// No description provided for @deleteDraftFailed.
  ///
  /// In en, this message translates to:
  /// **'The draft could not be deleted.'**
  String get deleteDraftFailed;

  /// No description provided for @deleteDraftDone.
  ///
  /// In en, this message translates to:
  /// **'Draft deleted.'**
  String get deleteDraftDone;

  /// No description provided for @submitAnywayTitle.
  ///
  /// In en, this message translates to:
  /// **'Submit with these unaddressed?'**
  String get submitAnywayTitle;

  /// No description provided for @submitAnyway.
  ///
  /// In en, this message translates to:
  /// **'Submit anyway'**
  String get submitAnyway;

  /// No description provided for @submissionWarningsTitle.
  ///
  /// In en, this message translates to:
  /// **'Worth fixing first'**
  String get submissionWarningsTitle;

  /// No description provided for @warningNoTags.
  ///
  /// In en, this message translates to:
  /// **'No tags assigned, so this appears under no tag filter.'**
  String get warningNoTags;

  /// No description provided for @warningSingleImage.
  ///
  /// In en, this message translates to:
  /// **'One image only, so there is nothing to inspect.'**
  String get warningSingleImage;

  /// No description provided for @warningNoTranslation.
  ///
  /// In en, this message translates to:
  /// **'Arabic only, so an English reader sees Arabic.'**
  String get warningNoTranslation;

  /// No description provided for @addImage.
  ///
  /// In en, this message translates to:
  /// **'Add image'**
  String get addImage;

  /// No description provided for @imageUrlLabel.
  ///
  /// In en, this message translates to:
  /// **'Image address'**
  String get imageUrlLabel;

  /// No description provided for @imageUrlHelp.
  ///
  /// In en, this message translates to:
  /// **'A provider image address. Nothing is uploaded — the image is shown from where it already lives.'**
  String get imageUrlHelp;

  /// No description provided for @imageUrlNotApproved.
  ///
  /// In en, this message translates to:
  /// **'That address is not on an approved provider host.'**
  String get imageUrlNotApproved;

  /// No description provided for @roleActionsAdminTitle.
  ///
  /// In en, this message translates to:
  /// **'You administer this catalogue'**
  String get roleActionsAdminTitle;

  /// No description provided for @roleActionsOwnerTitle.
  ///
  /// In en, this message translates to:
  /// **'This entry is yours'**
  String get roleActionsOwnerTitle;

  /// No description provided for @roleActionsBody.
  ///
  /// In en, this message translates to:
  /// **'Shoppers never see this panel.'**
  String get roleActionsBody;

  /// No description provided for @openInConsole.
  ///
  /// In en, this message translates to:
  /// **'Open in console'**
  String get openInConsole;

  /// No description provided for @unpublishConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'This removes the product from the public catalogue. It stays in the console and can be published again.'**
  String get unpublishConfirmBody;

  /// No description provided for @unpublishDone.
  ///
  /// In en, this message translates to:
  /// **'Product unpublished.'**
  String get unpublishDone;

  /// No description provided for @deleteProductConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Deleting is permanent. A product with recorded outbound taps is refused, and should be unpublished instead.'**
  String get deleteProductConfirmBody;

  /// No description provided for @sourceDriftTitle.
  ///
  /// In en, this message translates to:
  /// **'The provider listing changed'**
  String get sourceDriftTitle;

  /// No description provided for @sourceDriftBody.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{One of your products no longer matches its recorded source. An administrator reviews the change before anything is republished.} other{{count} of your products no longer match their recorded source. An administrator reviews each change before anything is republished.}}'**
  String sourceDriftBody(int count);

  /// No description provided for @navCuratorMetrics.
  ///
  /// In en, this message translates to:
  /// **'Curator metrics'**
  String get navCuratorMetrics;

  /// No description provided for @navUsers.
  ///
  /// In en, this message translates to:
  /// **'Users'**
  String get navUsers;

  /// No description provided for @navBroadcasts.
  ///
  /// In en, this message translates to:
  /// **'Broadcasts'**
  String get navBroadcasts;

  /// No description provided for @navAudit.
  ///
  /// In en, this message translates to:
  /// **'Audit history'**
  String get navAudit;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @adminDashboardTitle.
  ///
  /// In en, this message translates to:
  /// **'Catalogue overview'**
  String get adminDashboardTitle;

  /// No description provided for @adminDashboardBody.
  ///
  /// In en, this message translates to:
  /// **'Everything waiting on a decision, and every gap that stops the catalogue working as intended.'**
  String get adminDashboardBody;

  /// No description provided for @governanceGapsTitle.
  ///
  /// In en, this message translates to:
  /// **'Needs attention'**
  String get governanceGapsTitle;

  /// No description provided for @governanceGapsNone.
  ///
  /// In en, this message translates to:
  /// **'No governance gaps right now.'**
  String get governanceGapsNone;

  /// No description provided for @catalogueShapeTitle.
  ///
  /// In en, this message translates to:
  /// **'Catalogue shape'**
  String get catalogueShapeTitle;

  /// No description provided for @gapCategoryWithoutTemplate.
  ///
  /// In en, this message translates to:
  /// **'Categories with no active template'**
  String get gapCategoryWithoutTemplate;

  /// No description provided for @gapApprovedWithoutHero.
  ///
  /// In en, this message translates to:
  /// **'Published products with no hero image'**
  String get gapApprovedWithoutHero;

  /// No description provided for @gapUnmappedSourceCategories.
  ///
  /// In en, this message translates to:
  /// **'Unmapped source categories'**
  String get gapUnmappedSourceCategories;

  /// No description provided for @gapUnacknowledgedAlerts.
  ///
  /// In en, this message translates to:
  /// **'Unacknowledged affiliate alerts'**
  String get gapUnacknowledgedAlerts;

  /// No description provided for @gapDriftedProducts.
  ///
  /// In en, this message translates to:
  /// **'Products whose source values moved'**
  String get gapDriftedProducts;

  /// No description provided for @gapFailedJobs.
  ///
  /// In en, this message translates to:
  /// **'Failed scheduled runs'**
  String get gapFailedJobs;

  /// No description provided for @gapDisabledAccounts.
  ///
  /// In en, this message translates to:
  /// **'Disabled accounts'**
  String get gapDisabledAccounts;

  /// No description provided for @oldestPendingWait.
  ///
  /// In en, this message translates to:
  /// **'The longest-waiting submission has been pending {hours} hours.'**
  String oldestPendingWait(int hours);

  /// No description provided for @reviewQueueTitle.
  ///
  /// In en, this message translates to:
  /// **'Review queue'**
  String get reviewQueueTitle;

  /// No description provided for @reviewQueueBody.
  ///
  /// In en, this message translates to:
  /// **'Submissions waiting on a decision, longest wait first.'**
  String get reviewQueueBody;

  /// No description provided for @reviewQueueEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing to review'**
  String get reviewQueueEmptyTitle;

  /// No description provided for @reviewQueueEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Every submission has been decided.'**
  String get reviewQueueEmptyBody;

  /// No description provided for @reviewQueueMore.
  ///
  /// In en, this message translates to:
  /// **'Show {count} more'**
  String reviewQueueMore(int count);

  /// No description provided for @jobsSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Jobs'**
  String get jobsSectionTitle;

  /// No description provided for @runAliSyncButton.
  ///
  /// In en, this message translates to:
  /// **'Run AliExpress sync'**
  String get runAliSyncButton;

  /// No description provided for @runAliOrdersButton.
  ///
  /// In en, this message translates to:
  /// **'Pull affiliate orders'**
  String get runAliOrdersButton;

  /// No description provided for @jobAliSyncOutcome.
  ///
  /// In en, this message translates to:
  /// **'Checked {scanned}, matched {matched}, flagged {changed} changed.'**
  String jobAliSyncOutcome(int scanned, int matched, int changed);

  /// No description provided for @jobAliOrdersOutcome.
  ///
  /// In en, this message translates to:
  /// **'Pulled {scanned}, saved {saved} orders.'**
  String jobAliOrdersOutcome(int scanned, int saved);

  /// No description provided for @runRecomputeScoresButton.
  ///
  /// In en, this message translates to:
  /// **'Recompute discovery scores'**
  String get runRecomputeScoresButton;

  /// No description provided for @jobRecomputeScoresOutcome.
  ///
  /// In en, this message translates to:
  /// **'Scored {scanned}, {changed} moved.'**
  String jobRecomputeScoresOutcome(int scanned, int changed);

  /// No description provided for @jobFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed: {failed} of {scanned} rows failed.'**
  String jobFailed(int failed, int scanned);

  /// No description provided for @waitingForHours.
  ///
  /// In en, this message translates to:
  /// **'waiting {hours}h'**
  String waitingForHours(int hours);

  /// No description provided for @productReviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Product review'**
  String get productReviewTitle;

  /// No description provided for @reviewRevision.
  ///
  /// In en, this message translates to:
  /// **'Revision {revision}'**
  String reviewRevision(int revision);

  /// No description provided for @reviewIdentityTitle.
  ///
  /// In en, this message translates to:
  /// **'Identity and source'**
  String get reviewIdentityTitle;

  /// No description provided for @reviewCurator.
  ///
  /// In en, this message translates to:
  /// **'Curator'**
  String get reviewCurator;

  /// No description provided for @reviewCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get reviewCategory;

  /// No description provided for @reviewSubmittedAt.
  ///
  /// In en, this message translates to:
  /// **'Submitted'**
  String get reviewSubmittedAt;

  /// No description provided for @reviewApprovedAt.
  ///
  /// In en, this message translates to:
  /// **'Published'**
  String get reviewApprovedAt;

  /// No description provided for @reviewRejectedAt.
  ///
  /// In en, this message translates to:
  /// **'Returned'**
  String get reviewRejectedAt;

  /// No description provided for @reviewSlug.
  ///
  /// In en, this message translates to:
  /// **'Slug'**
  String get reviewSlug;

  /// No description provided for @reviewSourceProduct.
  ///
  /// In en, this message translates to:
  /// **'Source product'**
  String get reviewSourceProduct;

  /// No description provided for @reviewSeller.
  ///
  /// In en, this message translates to:
  /// **'Seller'**
  String get reviewSeller;

  /// No description provided for @reviewNoSource.
  ///
  /// In en, this message translates to:
  /// **'No source address'**
  String get reviewNoSource;

  /// No description provided for @reviewLastFeedback.
  ///
  /// In en, this message translates to:
  /// **'Last feedback'**
  String get reviewLastFeedback;

  /// No description provided for @reviewGalleryTitle.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get reviewGalleryTitle;

  /// No description provided for @reviewGalleryEmpty.
  ///
  /// In en, this message translates to:
  /// **'This product has no images.'**
  String get reviewGalleryEmpty;

  /// No description provided for @reviewGalleryImage.
  ///
  /// In en, this message translates to:
  /// **'Product image {index}'**
  String reviewGalleryImage(int index);

  /// No description provided for @reviewHeroImage.
  ///
  /// In en, this message translates to:
  /// **'Hero'**
  String get reviewHeroImage;

  /// No description provided for @reviewMissingTitle.
  ///
  /// In en, this message translates to:
  /// **'Missing content'**
  String get reviewMissingTitle;

  /// No description provided for @reviewMissingBody.
  ///
  /// In en, this message translates to:
  /// **'Advisory only. The database already refuses a submission missing the description, the rationale, a hero image, or a required specification.'**
  String get reviewMissingBody;

  /// No description provided for @missingDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get missingDescription;

  /// No description provided for @missingEditorialReason.
  ///
  /// In en, this message translates to:
  /// **'Editorial rationale'**
  String get missingEditorialReason;

  /// No description provided for @missingMedia.
  ///
  /// In en, this message translates to:
  /// **'Images'**
  String get missingMedia;

  /// No description provided for @missingPros.
  ///
  /// In en, this message translates to:
  /// **'Pros'**
  String get missingPros;

  /// No description provided for @missingCons.
  ///
  /// In en, this message translates to:
  /// **'Cons'**
  String get missingCons;

  /// No description provided for @missingUseCases.
  ///
  /// In en, this message translates to:
  /// **'Use cases'**
  String get missingUseCases;

  /// No description provided for @missingPrice.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get missingPrice;

  /// No description provided for @missingPositiveFeedback.
  ///
  /// In en, this message translates to:
  /// **'Positive feedback'**
  String get missingPositiveFeedback;

  /// No description provided for @missingOrders.
  ///
  /// In en, this message translates to:
  /// **'Orders · 30 days'**
  String get missingOrders;

  /// No description provided for @missingCuratorRating.
  ///
  /// In en, this message translates to:
  /// **'Curator rating'**
  String get missingCuratorRating;

  /// No description provided for @reviewEditorialTitle.
  ///
  /// In en, this message translates to:
  /// **'Editorial'**
  String get reviewEditorialTitle;

  /// No description provided for @reviewRationale.
  ///
  /// In en, this message translates to:
  /// **'Why it made the edit'**
  String get reviewRationale;

  /// No description provided for @reviewPros.
  ///
  /// In en, this message translates to:
  /// **'Pros'**
  String get reviewPros;

  /// No description provided for @reviewCons.
  ///
  /// In en, this message translates to:
  /// **'Cons'**
  String get reviewCons;

  /// No description provided for @reviewUseCases.
  ///
  /// In en, this message translates to:
  /// **'Use cases'**
  String get reviewUseCases;

  /// No description provided for @reviewSignalsTitle.
  ///
  /// In en, this message translates to:
  /// **'Source signals'**
  String get reviewSignalsTitle;

  /// No description provided for @reviewPrice.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get reviewPrice;

  /// No description provided for @signalPositiveFeedback.
  ///
  /// In en, this message translates to:
  /// **'Positive feedback'**
  String get signalPositiveFeedback;

  /// No description provided for @signalOrders30d.
  ///
  /// In en, this message translates to:
  /// **'Orders · 30 days'**
  String get signalOrders30d;

  /// No description provided for @reviewSpecificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Specifications'**
  String get reviewSpecificationsTitle;

  /// No description provided for @reviewRatingTitle.
  ///
  /// In en, this message translates to:
  /// **'Curator rating'**
  String get reviewRatingTitle;

  /// No description provided for @reviewCuratorRating.
  ///
  /// In en, this message translates to:
  /// **'Curator submitted {value}'**
  String reviewCuratorRating(String value);

  /// No description provided for @reviewOverriddenBadge.
  ///
  /// In en, this message translates to:
  /// **'Administrator override'**
  String get reviewOverriddenBadge;

  /// No description provided for @reviewRationaleLabel.
  ///
  /// In en, this message translates to:
  /// **'Rationale'**
  String get reviewRationaleLabel;

  /// No description provided for @reviewRationaleHelp.
  ///
  /// In en, this message translates to:
  /// **'Recorded in the audit history. Required even when clearing an override.'**
  String get reviewRationaleHelp;

  /// No description provided for @reviewSaveOverride.
  ///
  /// In en, this message translates to:
  /// **'Save override'**
  String get reviewSaveOverride;

  /// No description provided for @reviewClearOverride.
  ///
  /// In en, this message translates to:
  /// **'Clear override'**
  String get reviewClearOverride;

  /// No description provided for @reviewOverrideSaved.
  ///
  /// In en, this message translates to:
  /// **'Rating recorded.'**
  String get reviewOverrideSaved;

  /// No description provided for @reviewDecisionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Decision'**
  String get reviewDecisionsTitle;

  /// No description provided for @reviewNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Note to the curator'**
  String get reviewNoteLabel;

  /// No description provided for @reviewNoteHelp.
  ///
  /// In en, this message translates to:
  /// **'Required when returning a product.'**
  String get reviewNoteHelp;

  /// No description provided for @reviewNoteRequired.
  ///
  /// In en, this message translates to:
  /// **'A note is required before returning a product.'**
  String get reviewNoteRequired;

  /// No description provided for @reviewApprove.
  ///
  /// In en, this message translates to:
  /// **'Approve and publish'**
  String get reviewApprove;

  /// No description provided for @reviewApproveConfirm.
  ///
  /// In en, this message translates to:
  /// **'This publishes the product to the public catalogue immediately.'**
  String get reviewApproveConfirm;

  /// No description provided for @reviewReject.
  ///
  /// In en, this message translates to:
  /// **'Return to curator'**
  String get reviewReject;

  /// No description provided for @reviewRejectConfirm.
  ///
  /// In en, this message translates to:
  /// **'The curator sees your note and can repair and resubmit.'**
  String get reviewRejectConfirm;

  /// No description provided for @reviewUnpublish.
  ///
  /// In en, this message translates to:
  /// **'Unpublish'**
  String get reviewUnpublish;

  /// No description provided for @reviewUnpublishConfirm.
  ///
  /// In en, this message translates to:
  /// **'The product leaves the public catalogue. Nothing is deleted and it can be published again.'**
  String get reviewUnpublishConfirm;

  /// No description provided for @reviewRepublish.
  ///
  /// In en, this message translates to:
  /// **'Publish again'**
  String get reviewRepublish;

  /// No description provided for @reviewRepublishConfirm.
  ///
  /// In en, this message translates to:
  /// **'The product returns to the public catalogue.'**
  String get reviewRepublishConfirm;

  /// No description provided for @reviewEditDirectly.
  ///
  /// In en, this message translates to:
  /// **'Edit directly'**
  String get reviewEditDirectly;

  /// No description provided for @reviewDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get reviewDelete;

  /// No description provided for @reviewDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Deleting is permanent. A product with click history cannot be deleted; unpublish it instead.'**
  String get reviewDeleteConfirm;

  /// No description provided for @reviewDecisionRecorded.
  ///
  /// In en, this message translates to:
  /// **'Decision recorded.'**
  String get reviewDecisionRecorded;

  /// No description provided for @adminProductsTitle.
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get adminProductsTitle;

  /// No description provided for @adminProductsBody.
  ///
  /// In en, this message translates to:
  /// **'Every product in the catalogue, whoever curated it.'**
  String get adminProductsBody;

  /// No description provided for @adminProductsSearch.
  ///
  /// In en, this message translates to:
  /// **'Search by title, curator, or slug'**
  String get adminProductsSearch;

  /// No description provided for @adminProductsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No products'**
  String get adminProductsEmptyTitle;

  /// No description provided for @adminProductsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Nothing matches this filter.'**
  String get adminProductsEmptyBody;

  /// No description provided for @driftBadge.
  ///
  /// In en, this message translates to:
  /// **'Source values moved'**
  String get driftBadge;

  /// No description provided for @pinProduct.
  ///
  /// In en, this message translates to:
  /// **'Pin in discovery'**
  String get pinProduct;

  /// No description provided for @unpinProduct.
  ///
  /// In en, this message translates to:
  /// **'Unpin'**
  String get unpinProduct;

  /// No description provided for @bulkSelected.
  ///
  /// In en, this message translates to:
  /// **'{count} selected'**
  String bulkSelected(int count);

  /// No description provided for @bulkCapped.
  ///
  /// In en, this message translates to:
  /// **'Only the first {limit} will be acted on.'**
  String bulkCapped(int limit);

  /// No description provided for @bulkNoteHelp.
  ///
  /// In en, this message translates to:
  /// **'Used for every product being returned in this batch.'**
  String get bulkNoteHelp;

  /// No description provided for @bulkClear.
  ///
  /// In en, this message translates to:
  /// **'Clear selection'**
  String get bulkClear;

  /// No description provided for @bulkConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'This applies to {count} products, one at a time. Anything the server refuses is reported separately.'**
  String bulkConfirmBody(int count);

  /// No description provided for @bulkReportTitle.
  ///
  /// In en, this message translates to:
  /// **'Batch result'**
  String get bulkReportTitle;

  /// No description provided for @bulkTotals.
  ///
  /// In en, this message translates to:
  /// **'Applied {applied} · Refused {refused}'**
  String bulkTotals(int applied, int refused);

  /// No description provided for @categoriesBody.
  ///
  /// In en, this message translates to:
  /// **'The editorial hierarchy every product is filed under.'**
  String get categoriesBody;

  /// No description provided for @addCategory.
  ///
  /// In en, this message translates to:
  /// **'Add category'**
  String get addCategory;

  /// No description provided for @editCategory.
  ///
  /// In en, this message translates to:
  /// **'Edit category'**
  String get editCategory;

  /// No description provided for @deleteCategory.
  ///
  /// In en, this message translates to:
  /// **'Delete category'**
  String get deleteCategory;

  /// No description provided for @deleteCategoryConfirm.
  ///
  /// In en, this message translates to:
  /// **'The server refuses this while any product, template, or subcategory still depends on it.'**
  String get deleteCategoryConfirm;

  /// No description provided for @categoryInUseTitle.
  ///
  /// In en, this message translates to:
  /// **'This category is still in use'**
  String get categoryInUseTitle;

  /// No description provided for @categoryInUseBody.
  ///
  /// In en, this message translates to:
  /// **'A category can only be deleted once nothing points at it any more. Clear the following first, then delete it.'**
  String get categoryInUseBody;

  /// No description provided for @categoryInUseProducts.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 product is filed here. Move each one to another category, or delete it.} other{{count} products are filed here. Move them to another category, or delete them.}}'**
  String categoryInUseProducts(int count);

  /// No description provided for @categoryInUseTemplates.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 specification template is bound to it. Move the template to another category on Templates.} other{{count} specification templates are bound to it. Move them to another category on Templates.}}'**
  String categoryInUseTemplates(int count);

  /// No description provided for @categoryInUseSubcategories.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 subcategory names it as its parent. Give that subcategory another parent, or delete it first.} other{{count} subcategories name it as their parent. Give them another parent, or delete them first.}}'**
  String categoryInUseSubcategories(int count);

  /// No description provided for @categoryInUseSections.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 homepage section composes from it. Point that section elsewhere on Homepage sections, or delete it.} other{{count} homepage sections compose from it. Point them elsewhere on Homepage sections, or delete them.}}'**
  String categoryInUseSections(int count);

  /// No description provided for @categoryHideInstead.
  ///
  /// In en, this message translates to:
  /// **'If you only want it out of the catalogue, hide it instead — that keeps everything filed under it intact.'**
  String get categoryHideInstead;

  /// No description provided for @noParent.
  ///
  /// In en, this message translates to:
  /// **'No parent'**
  String get noParent;

  /// No description provided for @categoryNameEnglish.
  ///
  /// In en, this message translates to:
  /// **'Name (English)'**
  String get categoryNameEnglish;

  /// No description provided for @dragToReorderHint.
  ///
  /// In en, this message translates to:
  /// **'Drag to reorder. Position is saved automatically.'**
  String get dragToReorderHint;

  /// No description provided for @tagsBody.
  ///
  /// In en, this message translates to:
  /// **'The shared vocabulary curators assign from but cannot add to.'**
  String get tagsBody;

  /// No description provided for @tagsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No tags'**
  String get tagsEmptyTitle;

  /// No description provided for @tagsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Curators can only assign tags that exist here.'**
  String get tagsEmptyBody;

  /// No description provided for @addTag.
  ///
  /// In en, this message translates to:
  /// **'Add tag'**
  String get addTag;

  /// No description provided for @editTag.
  ///
  /// In en, this message translates to:
  /// **'Edit tag'**
  String get editTag;

  /// No description provided for @deleteTag.
  ///
  /// In en, this message translates to:
  /// **'Delete tag'**
  String get deleteTag;

  /// No description provided for @deleteTagConfirm.
  ///
  /// In en, this message translates to:
  /// **'This removes the tag from {count} products as well.'**
  String deleteTagConfirm(int count);

  /// No description provided for @tagProductCount.
  ///
  /// In en, this message translates to:
  /// **'{count} products'**
  String tagProductCount(int count);

  /// No description provided for @slugHelp.
  ///
  /// In en, this message translates to:
  /// **'A slug is a public filter value; changing it changes a shared URL.'**
  String get slugHelp;

  /// No description provided for @slugTaken.
  ///
  /// In en, this message translates to:
  /// **'Another category already uses this address.'**
  String get slugTaken;

  /// No description provided for @templatesBody.
  ///
  /// In en, this message translates to:
  /// **'One template is live per category, and a draft adopts it automatically. There is no template picker for curators.'**
  String get templatesBody;

  /// No description provided for @templatesEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No templates'**
  String get templatesEmptyTitle;

  /// No description provided for @templatesEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Without a template a category’s drafts cannot be submitted.'**
  String get templatesEmptyBody;

  /// No description provided for @addTemplate.
  ///
  /// In en, this message translates to:
  /// **'Add template'**
  String get addTemplate;

  /// No description provided for @deleteTemplate.
  ///
  /// In en, this message translates to:
  /// **'Delete template'**
  String get deleteTemplate;

  /// No description provided for @deleteTemplateConfirm.
  ///
  /// In en, this message translates to:
  /// **'This deletes its fields too. Archive it instead to keep the history.'**
  String get deleteTemplateConfirm;

  /// No description provided for @templateVersion.
  ///
  /// In en, this message translates to:
  /// **'v{version}'**
  String templateVersion(int version);

  /// No description provided for @templateFieldCount.
  ///
  /// In en, this message translates to:
  /// **'{count} fields'**
  String templateFieldCount(int count);

  /// No description provided for @templateLive.
  ///
  /// In en, this message translates to:
  /// **'Live'**
  String get templateLive;

  /// No description provided for @templateInactive.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get templateInactive;

  /// No description provided for @templateArchived.
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get templateArchived;

  /// No description provided for @templateActivate.
  ///
  /// In en, this message translates to:
  /// **'Make live'**
  String get templateActivate;

  /// No description provided for @templateActivateConfirm.
  ///
  /// In en, this message translates to:
  /// **'The category’s current live template stands down. Existing drafts re-adopt this one on their next save.'**
  String get templateActivateConfirm;

  /// No description provided for @templateArchive.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get templateArchive;

  /// No description provided for @templateArchiveConfirm.
  ///
  /// In en, this message translates to:
  /// **'New drafts stop adopting it. The category is left with no live template until another is made live.'**
  String get templateArchiveConfirm;

  /// No description provided for @templateFields.
  ///
  /// In en, this message translates to:
  /// **'Fields'**
  String get templateFields;

  /// No description provided for @templateFieldsBody.
  ///
  /// In en, this message translates to:
  /// **'Fields for {category}. These are what make two products comparable.'**
  String templateFieldsBody(String category);

  /// No description provided for @templateCoverageTitle.
  ///
  /// In en, this message translates to:
  /// **'Categories with no live template'**
  String get templateCoverageTitle;

  /// No description provided for @templateCoverageBody.
  ///
  /// In en, this message translates to:
  /// **'A draft in one of these can be created but never submitted.'**
  String get templateCoverageBody;

  /// No description provided for @addField.
  ///
  /// In en, this message translates to:
  /// **'Add field'**
  String get addField;

  /// No description provided for @editField.
  ///
  /// In en, this message translates to:
  /// **'Edit field'**
  String get editField;

  /// No description provided for @deleteField.
  ///
  /// In en, this message translates to:
  /// **'Delete field'**
  String get deleteField;

  /// No description provided for @deleteFieldConfirm.
  ///
  /// In en, this message translates to:
  /// **'The server refuses this while any product still answers the field.'**
  String get deleteFieldConfirm;

  /// No description provided for @fieldsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No fields yet'**
  String get fieldsEmptyTitle;

  /// No description provided for @fieldsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'A template with no fields adds nothing to the editor.'**
  String get fieldsEmptyBody;

  /// No description provided for @fieldName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get fieldName;

  /// No description provided for @fieldTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get fieldTitle;

  /// No description provided for @fieldBody.
  ///
  /// In en, this message translates to:
  /// **'Body'**
  String get fieldBody;

  /// No description provided for @fieldSlug.
  ///
  /// In en, this message translates to:
  /// **'Slug'**
  String get fieldSlug;

  /// No description provided for @editLayout.
  ///
  /// In en, this message translates to:
  /// **'Edit layout'**
  String get editLayout;

  /// No description provided for @editModeTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit mode'**
  String get editModeTitle;

  /// No description provided for @editModeExit.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get editModeExit;

  /// No description provided for @editModeUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get editModeUndo;

  /// No description provided for @editModeRedo.
  ///
  /// In en, this message translates to:
  /// **'Redo'**
  String get editModeRedo;

  /// No description provided for @editModeSave.
  ///
  /// In en, this message translates to:
  /// **'Save draft'**
  String get editModeSave;

  /// No description provided for @editModeSaved.
  ///
  /// In en, this message translates to:
  /// **'Draft saved.'**
  String get editModeSaved;

  /// No description provided for @editModePublish.
  ///
  /// In en, this message translates to:
  /// **'Publish'**
  String get editModePublish;

  /// No description provided for @editModeDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard changes'**
  String get editModeDiscard;

  /// No description provided for @editModeUnsaved.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No unsaved changes} =1{1 unsaved change} other{{count} unsaved changes}}'**
  String editModeUnsaved(int count);

  /// No description provided for @editModeViewport.
  ///
  /// In en, this message translates to:
  /// **'Preview at'**
  String get editModeViewport;

  /// No description provided for @viewportPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get viewportPhone;

  /// No description provided for @viewportTablet.
  ///
  /// In en, this message translates to:
  /// **'Tablet'**
  String get viewportTablet;

  /// No description provided for @viewportDesktop.
  ///
  /// In en, this message translates to:
  /// **'Desktop'**
  String get viewportDesktop;

  /// No description provided for @editModeEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing on this Home yet'**
  String get editModeEmptyTitle;

  /// No description provided for @editModeEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Add a block to begin composing. Shoppers keep seeing what is published until you publish again.'**
  String get editModeEmptyBody;

  /// No description provided for @blockAdd.
  ///
  /// In en, this message translates to:
  /// **'Add a block'**
  String get blockAdd;

  /// No description provided for @blockAddHere.
  ///
  /// In en, this message translates to:
  /// **'Add here'**
  String get blockAddHere;

  /// No description provided for @blockDelete.
  ///
  /// In en, this message translates to:
  /// **'Remove block'**
  String get blockDelete;

  /// No description provided for @blockDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Remove this block from the layout? Shoppers keep seeing the published Home until you publish again.'**
  String get blockDeleteConfirm;

  /// No description provided for @blockSettings.
  ///
  /// In en, this message translates to:
  /// **'Block settings'**
  String get blockSettings;

  /// No description provided for @blockDragHandle.
  ///
  /// In en, this message translates to:
  /// **'Drag to move'**
  String get blockDragHandle;

  /// No description provided for @blockResizeHandle.
  ///
  /// In en, this message translates to:
  /// **'Drag to resize'**
  String get blockResizeHandle;

  /// No description provided for @blockWidth.
  ///
  /// In en, this message translates to:
  /// **'Width'**
  String get blockWidth;

  /// No description provided for @blockHeight.
  ///
  /// In en, this message translates to:
  /// **'Height'**
  String get blockHeight;

  /// No description provided for @blockWidthFull.
  ///
  /// In en, this message translates to:
  /// **'Full'**
  String get blockWidthFull;

  /// No description provided for @blockWidthHalf.
  ///
  /// In en, this message translates to:
  /// **'Half'**
  String get blockWidthHalf;

  /// No description provided for @blockWidthThird.
  ///
  /// In en, this message translates to:
  /// **'Third'**
  String get blockWidthThird;

  /// No description provided for @blockWidthQuarter.
  ///
  /// In en, this message translates to:
  /// **'Quarter'**
  String get blockWidthQuarter;

  /// No description provided for @blockIncomplete.
  ///
  /// In en, this message translates to:
  /// **'Needs a source'**
  String get blockIncomplete;

  /// No description provided for @blockIncompleteBody.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 block still needs the thing it points at. Choose one before publishing.} other{{count} blocks still need the thing they point at. Choose them before publishing.}}'**
  String blockIncompleteBody(int count);

  /// No description provided for @blockSourceLabel.
  ///
  /// In en, this message translates to:
  /// **'Shows'**
  String get blockSourceLabel;

  /// No description provided for @blockLookLabel.
  ///
  /// In en, this message translates to:
  /// **'Style'**
  String get blockLookLabel;

  /// No description provided for @publishConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Publish this layout?'**
  String get publishConfirmTitle;

  /// No description provided for @publishSummary.
  ///
  /// In en, this message translates to:
  /// **'{added, plural, =0{Nothing added} =1{1 block added} other{{added} blocks added}}, {removed, plural, =0{nothing removed} =1{1 removed} other{{removed} removed}}.'**
  String publishSummary(int added, int removed);

  /// No description provided for @publishedNotice.
  ///
  /// In en, this message translates to:
  /// **'Home published.'**
  String get publishedNotice;

  /// No description provided for @sourceCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get sourceCategory;

  /// No description provided for @sourceCollection.
  ///
  /// In en, this message translates to:
  /// **'Collection'**
  String get sourceCollection;

  /// No description provided for @sourceCampaign.
  ///
  /// In en, this message translates to:
  /// **'Campaign'**
  String get sourceCampaign;

  /// No description provided for @sourceProduct.
  ///
  /// In en, this message translates to:
  /// **'One product'**
  String get sourceProduct;

  /// No description provided for @sourceCurator.
  ///
  /// In en, this message translates to:
  /// **'Curator'**
  String get sourceCurator;

  /// No description provided for @sourceTag.
  ///
  /// In en, this message translates to:
  /// **'Tag'**
  String get sourceTag;

  /// No description provided for @sourceQuery.
  ///
  /// In en, this message translates to:
  /// **'Automatic'**
  String get sourceQuery;

  /// No description provided for @sourceStatic.
  ///
  /// In en, this message translates to:
  /// **'Image and link'**
  String get sourceStatic;

  /// No description provided for @sourceUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unrecognised'**
  String get sourceUnknown;

  /// No description provided for @lookTile.
  ///
  /// In en, this message translates to:
  /// **'Tile'**
  String get lookTile;

  /// No description provided for @lookRail.
  ///
  /// In en, this message translates to:
  /// **'Rail'**
  String get lookRail;

  /// No description provided for @lookGrid.
  ///
  /// In en, this message translates to:
  /// **'Grid'**
  String get lookGrid;

  /// No description provided for @lookBanner.
  ///
  /// In en, this message translates to:
  /// **'Banner'**
  String get lookBanner;

  /// No description provided for @lookSpotlight.
  ///
  /// In en, this message translates to:
  /// **'Spotlight'**
  String get lookSpotlight;

  /// No description provided for @lookCarousel.
  ///
  /// In en, this message translates to:
  /// **'Carousel'**
  String get lookCarousel;

  /// No description provided for @lookList.
  ///
  /// In en, this message translates to:
  /// **'List'**
  String get lookList;

  /// No description provided for @lookMarquee.
  ///
  /// In en, this message translates to:
  /// **'Marquee'**
  String get lookMarquee;

  /// No description provided for @queryTrending.
  ///
  /// In en, this message translates to:
  /// **'Trending'**
  String get queryTrending;

  /// No description provided for @queryNewest.
  ///
  /// In en, this message translates to:
  /// **'Newest'**
  String get queryNewest;

  /// No description provided for @queryMostSaved.
  ///
  /// In en, this message translates to:
  /// **'Most saved'**
  String get queryMostSaved;

  /// No description provided for @queryBiggestDiscount.
  ///
  /// In en, this message translates to:
  /// **'Biggest discount'**
  String get queryBiggestDiscount;

  /// No description provided for @blockTargetLabel.
  ///
  /// In en, this message translates to:
  /// **'Points at'**
  String get blockTargetLabel;

  /// No description provided for @blockTargetChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose what this shows'**
  String get blockTargetChoose;

  /// No description provided for @blockTargetNone.
  ///
  /// In en, this message translates to:
  /// **'Nothing chosen yet'**
  String get blockTargetNone;

  /// No description provided for @blockTargetEmpty.
  ///
  /// In en, this message translates to:
  /// **'There is nothing of this kind to choose yet.'**
  String get blockTargetEmpty;

  /// No description provided for @blockTitleArabic.
  ///
  /// In en, this message translates to:
  /// **'Title (Arabic)'**
  String get blockTitleArabic;

  /// No description provided for @blockTitleEnglish.
  ///
  /// In en, this message translates to:
  /// **'Title (English)'**
  String get blockTitleEnglish;

  /// No description provided for @blockProductLimit.
  ///
  /// In en, this message translates to:
  /// **'How many products'**
  String get blockProductLimit;

  /// No description provided for @blockSchedule.
  ///
  /// In en, this message translates to:
  /// **'Shows between'**
  String get blockSchedule;

  /// No description provided for @blockScheduleFrom.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get blockScheduleFrom;

  /// No description provided for @blockScheduleUntil.
  ///
  /// In en, this message translates to:
  /// **'Until'**
  String get blockScheduleUntil;

  /// No description provided for @blockScheduleAlways.
  ///
  /// In en, this message translates to:
  /// **'Always'**
  String get blockScheduleAlways;

  /// No description provided for @blockStyleSection.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get blockStyleSection;

  /// No description provided for @styleAccent.
  ///
  /// In en, this message translates to:
  /// **'Accent'**
  String get styleAccent;

  /// No description provided for @styleSurface.
  ///
  /// In en, this message translates to:
  /// **'Background'**
  String get styleSurface;

  /// No description provided for @styleImage.
  ///
  /// In en, this message translates to:
  /// **'Image'**
  String get styleImage;

  /// No description provided for @styleFocal.
  ///
  /// In en, this message translates to:
  /// **'Focal point'**
  String get styleFocal;

  /// No description provided for @styleOverlay.
  ///
  /// In en, this message translates to:
  /// **'Overlay'**
  String get styleOverlay;

  /// No description provided for @styleTextPlacement.
  ///
  /// In en, this message translates to:
  /// **'Title position'**
  String get styleTextPlacement;

  /// No description provided for @styleTextScale.
  ///
  /// In en, this message translates to:
  /// **'Title size'**
  String get styleTextScale;

  /// No description provided for @styleAspect.
  ///
  /// In en, this message translates to:
  /// **'Shape'**
  String get styleAspect;

  /// No description provided for @styleCorner.
  ///
  /// In en, this message translates to:
  /// **'Corners'**
  String get styleCorner;

  /// No description provided for @styleEmphasis.
  ///
  /// In en, this message translates to:
  /// **'Depth'**
  String get styleEmphasis;

  /// No description provided for @styleContent.
  ///
  /// In en, this message translates to:
  /// **'What it shows'**
  String get styleContent;

  /// No description provided for @styleOverlayLocked.
  ///
  /// In en, this message translates to:
  /// **'A title over an image always keeps a scrim: it is the one contrast the theme cannot guarantee on its own.'**
  String get styleOverlayLocked;

  /// No description provided for @accentNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get accentNone;

  /// No description provided for @accentCoral.
  ///
  /// In en, this message translates to:
  /// **'Coral'**
  String get accentCoral;

  /// No description provided for @accentLime.
  ///
  /// In en, this message translates to:
  /// **'Lime'**
  String get accentLime;

  /// No description provided for @accentOlive.
  ///
  /// In en, this message translates to:
  /// **'Olive'**
  String get accentOlive;

  /// No description provided for @accentBlue.
  ///
  /// In en, this message translates to:
  /// **'Blue'**
  String get accentBlue;

  /// No description provided for @accentPlum.
  ///
  /// In en, this message translates to:
  /// **'Plum'**
  String get accentPlum;

  /// No description provided for @accentTerracotta.
  ///
  /// In en, this message translates to:
  /// **'Terracotta'**
  String get accentTerracotta;

  /// No description provided for @surfacePaper.
  ///
  /// In en, this message translates to:
  /// **'Paper'**
  String get surfacePaper;

  /// No description provided for @surfaceCard.
  ///
  /// In en, this message translates to:
  /// **'Card'**
  String get surfaceCard;

  /// No description provided for @surfaceSunk.
  ///
  /// In en, this message translates to:
  /// **'Sunk'**
  String get surfaceSunk;

  /// No description provided for @surfaceAccentWash.
  ///
  /// In en, this message translates to:
  /// **'Accent wash'**
  String get surfaceAccentWash;

  /// No description provided for @surfaceImage.
  ///
  /// In en, this message translates to:
  /// **'Image only'**
  String get surfaceImage;

  /// No description provided for @imageArtwork.
  ///
  /// In en, this message translates to:
  /// **'Its own artwork'**
  String get imageArtwork;

  /// No description provided for @imageFirstProduct.
  ///
  /// In en, this message translates to:
  /// **'First product'**
  String get imageFirstProduct;

  /// No description provided for @imageUploaded.
  ///
  /// In en, this message translates to:
  /// **'Uploaded'**
  String get imageUploaded;

  /// No description provided for @fitCover.
  ///
  /// In en, this message translates to:
  /// **'Fill'**
  String get fitCover;

  /// No description provided for @fitContain.
  ///
  /// In en, this message translates to:
  /// **'Fit'**
  String get fitContain;

  /// No description provided for @overlayNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get overlayNone;

  /// No description provided for @overlayScrim.
  ///
  /// In en, this message translates to:
  /// **'Even'**
  String get overlayScrim;

  /// No description provided for @overlayGradientBottom.
  ///
  /// In en, this message translates to:
  /// **'From the bottom'**
  String get overlayGradientBottom;

  /// No description provided for @overlayGradientStart.
  ///
  /// In en, this message translates to:
  /// **'From the corner'**
  String get overlayGradientStart;

  /// No description provided for @placementBelow.
  ///
  /// In en, this message translates to:
  /// **'Below the image'**
  String get placementBelow;

  /// No description provided for @placementOverTop.
  ///
  /// In en, this message translates to:
  /// **'Over the top'**
  String get placementOverTop;

  /// No description provided for @placementOverBottom.
  ///
  /// In en, this message translates to:
  /// **'Over the bottom'**
  String get placementOverBottom;

  /// No description provided for @placementOverCenter.
  ///
  /// In en, this message translates to:
  /// **'Over the centre'**
  String get placementOverCenter;

  /// No description provided for @scaleSmall.
  ///
  /// In en, this message translates to:
  /// **'Small'**
  String get scaleSmall;

  /// No description provided for @scaleMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get scaleMedium;

  /// No description provided for @scaleLarge.
  ///
  /// In en, this message translates to:
  /// **'Large'**
  String get scaleLarge;

  /// No description provided for @scaleExtraLarge.
  ///
  /// In en, this message translates to:
  /// **'Hero'**
  String get scaleExtraLarge;

  /// No description provided for @aspectAuto.
  ///
  /// In en, this message translates to:
  /// **'Automatic'**
  String get aspectAuto;

  /// No description provided for @aspectSquare.
  ///
  /// In en, this message translates to:
  /// **'Square'**
  String get aspectSquare;

  /// No description provided for @aspectPortrait.
  ///
  /// In en, this message translates to:
  /// **'Portrait'**
  String get aspectPortrait;

  /// No description provided for @aspectLandscape.
  ///
  /// In en, this message translates to:
  /// **'Landscape'**
  String get aspectLandscape;

  /// No description provided for @aspectPanorama.
  ///
  /// In en, this message translates to:
  /// **'Panorama'**
  String get aspectPanorama;

  /// No description provided for @cornerTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get cornerTheme;

  /// No description provided for @cornerSquare.
  ///
  /// In en, this message translates to:
  /// **'Square'**
  String get cornerSquare;

  /// No description provided for @cornerRound.
  ///
  /// In en, this message translates to:
  /// **'Round'**
  String get cornerRound;

  /// No description provided for @emphasisFlat.
  ///
  /// In en, this message translates to:
  /// **'Flat'**
  String get emphasisFlat;

  /// No description provided for @emphasisLifted.
  ///
  /// In en, this message translates to:
  /// **'Lifted'**
  String get emphasisLifted;

  /// No description provided for @showPrice.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get showPrice;

  /// No description provided for @showCurator.
  ///
  /// In en, this message translates to:
  /// **'Curator'**
  String get showCurator;

  /// No description provided for @showCount.
  ///
  /// In en, this message translates to:
  /// **'Product count'**
  String get showCount;

  /// No description provided for @showViewAll.
  ///
  /// In en, this message translates to:
  /// **'\"View all\" link'**
  String get showViewAll;

  /// No description provided for @marketLabel.
  ///
  /// In en, this message translates to:
  /// **'Market'**
  String get marketLabel;

  /// No description provided for @marketDefault.
  ///
  /// In en, this message translates to:
  /// **'Default (every market)'**
  String get marketDefault;

  /// No description provided for @revisionRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get revisionRestore;

  /// No description provided for @revisionRestored.
  ///
  /// In en, this message translates to:
  /// **'Revision copied into the draft. Nothing is published yet.'**
  String get revisionRestored;

  /// No description provided for @revisionPublishedAt.
  ///
  /// In en, this message translates to:
  /// **'Published {date}'**
  String revisionPublishedAt(String date);

  /// No description provided for @revisionEmpty.
  ///
  /// In en, this message translates to:
  /// **'No previous revisions yet.'**
  String get revisionEmpty;

  /// No description provided for @homepageEditorMoved.
  ///
  /// In en, this message translates to:
  /// **'Home is now composed on the page itself. Open Home as an administrator and choose \"Edit layout\" to arrange blocks, resize them, and publish when the layout is ready.'**
  String get homepageEditorMoved;

  /// No description provided for @homepageEditorOpen.
  ///
  /// In en, this message translates to:
  /// **'Open Home'**
  String get homepageEditorOpen;

  /// No description provided for @fieldEmoji.
  ///
  /// In en, this message translates to:
  /// **'Emoji'**
  String get fieldEmoji;

  /// No description provided for @emojiPickerTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose an emoji'**
  String get emojiPickerTitle;

  /// No description provided for @emojiSuggested.
  ///
  /// In en, this message translates to:
  /// **'Suggested'**
  String get emojiSuggested;

  /// No description provided for @emojiSearchLabel.
  ///
  /// In en, this message translates to:
  /// **'Search emoji'**
  String get emojiSearchLabel;

  /// No description provided for @emojiNoResults.
  ///
  /// In en, this message translates to:
  /// **'No emoji matches that search.'**
  String get emojiNoResults;

  /// No description provided for @emojiNone.
  ///
  /// In en, this message translates to:
  /// **'None chosen'**
  String get emojiNone;

  /// No description provided for @emojiRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get emojiRemove;

  /// No description provided for @fieldEmojiHelp.
  ///
  /// In en, this message translates to:
  /// **'Shown beside the name in the catalogue.'**
  String get fieldEmojiHelp;

  /// No description provided for @fieldSortOrder.
  ///
  /// In en, this message translates to:
  /// **'Sort order'**
  String get fieldSortOrder;

  /// No description provided for @fieldParent.
  ///
  /// In en, this message translates to:
  /// **'Parent category'**
  String get fieldParent;

  /// No description provided for @fieldCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get fieldCategory;

  /// No description provided for @fieldCollection.
  ///
  /// In en, this message translates to:
  /// **'Collection'**
  String get fieldCollection;

  /// No description provided for @fieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Label'**
  String get fieldLabel;

  /// No description provided for @fieldLabelEnglish.
  ///
  /// In en, this message translates to:
  /// **'Label (English)'**
  String get fieldLabelEnglish;

  /// No description provided for @fieldKey.
  ///
  /// In en, this message translates to:
  /// **'Key'**
  String get fieldKey;

  /// No description provided for @fieldKeyHelp.
  ///
  /// In en, this message translates to:
  /// **'Stable and lowercase. It cannot change once products answer it.'**
  String get fieldKeyHelp;

  /// No description provided for @fieldType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get fieldType;

  /// No description provided for @fieldOptions.
  ///
  /// In en, this message translates to:
  /// **'Options'**
  String get fieldOptions;

  /// No description provided for @fieldOptionsHelp.
  ///
  /// In en, this message translates to:
  /// **'One per line.'**
  String get fieldOptionsHelp;

  /// No description provided for @fieldPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Placeholder'**
  String get fieldPlaceholder;

  /// No description provided for @fieldPlaceholderEnglish.
  ///
  /// In en, this message translates to:
  /// **'Placeholder (English)'**
  String get fieldPlaceholderEnglish;

  /// No description provided for @fieldUnit.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get fieldUnit;

  /// No description provided for @fieldRequired.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get fieldRequired;

  /// No description provided for @fieldRequiredHelp.
  ///
  /// In en, this message translates to:
  /// **'Submission is blocked until the curator answers it.'**
  String get fieldRequiredHelp;

  /// No description provided for @fieldFilterable.
  ///
  /// In en, this message translates to:
  /// **'Filterable'**
  String get fieldFilterable;

  /// No description provided for @fieldFilterableHelp.
  ///
  /// In en, this message translates to:
  /// **'Shown as a filter shoppers can narrow results by.'**
  String get fieldFilterableHelp;

  /// No description provided for @fieldCritical.
  ///
  /// In en, this message translates to:
  /// **'Critical'**
  String get fieldCritical;

  /// No description provided for @fieldRole.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get fieldRole;

  /// No description provided for @fieldProductLimit.
  ///
  /// In en, this message translates to:
  /// **'Product count'**
  String get fieldProductLimit;

  /// No description provided for @fieldProductLimitHelp.
  ///
  /// In en, this message translates to:
  /// **'Between 1 and 24.'**
  String get fieldProductLimitHelp;

  /// No description provided for @fieldAudience.
  ///
  /// In en, this message translates to:
  /// **'Audience'**
  String get fieldAudience;

  /// No description provided for @fieldDelivery.
  ///
  /// In en, this message translates to:
  /// **'Delivery'**
  String get fieldDelivery;

  /// No description provided for @fieldInternalPath.
  ///
  /// In en, this message translates to:
  /// **'Internal link'**
  String get fieldInternalPath;

  /// No description provided for @fieldInternalPathHelp.
  ///
  /// In en, this message translates to:
  /// **'Optional. Must be a path inside Lookta, such as /product/example.'**
  String get fieldInternalPathHelp;

  /// No description provided for @fieldInternalPathInvalid.
  ///
  /// In en, this message translates to:
  /// **'Only internal paths are allowed.'**
  String get fieldInternalPathInvalid;

  /// No description provided for @sortOrderShort.
  ///
  /// In en, this message translates to:
  /// **'order {value}'**
  String sortOrderShort(int value);

  /// No description provided for @collectionsBody.
  ///
  /// In en, this message translates to:
  /// **'Editorial groupings a shopper can browse as one destination.'**
  String get collectionsBody;

  /// No description provided for @collectionsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No collections'**
  String get collectionsEmptyTitle;

  /// No description provided for @collectionsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'A collection groups approved products under one public page.'**
  String get collectionsEmptyBody;

  /// No description provided for @addCollection.
  ///
  /// In en, this message translates to:
  /// **'Add collection'**
  String get addCollection;

  /// No description provided for @deleteCollection.
  ///
  /// In en, this message translates to:
  /// **'Delete collection'**
  String get deleteCollection;

  /// No description provided for @deleteCollectionConfirm.
  ///
  /// In en, this message translates to:
  /// **'This removes {count} products from the collection. The products themselves are untouched.'**
  String deleteCollectionConfirm(int count);

  /// No description provided for @collectionMemberCount.
  ///
  /// In en, this message translates to:
  /// **'{count} products'**
  String collectionMemberCount(int count);

  /// No description provided for @collectionMembersTitle.
  ///
  /// In en, this message translates to:
  /// **'Members'**
  String get collectionMembersTitle;

  /// No description provided for @collectionNoMembers.
  ///
  /// In en, this message translates to:
  /// **'No products in this collection yet.'**
  String get collectionNoMembers;

  /// No description provided for @collectionMemberHidden.
  ///
  /// In en, this message translates to:
  /// **'Not public: {status}'**
  String collectionMemberHidden(String status);

  /// No description provided for @collectionAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add a product'**
  String get collectionAddTitle;

  /// No description provided for @collectionSearchApproved.
  ///
  /// In en, this message translates to:
  /// **'Search approved products'**
  String get collectionSearchApproved;

  /// No description provided for @homepageSectionsBody.
  ///
  /// In en, this message translates to:
  /// **'The public Home is composed of the active sections below, in order.'**
  String get homepageSectionsBody;

  /// No description provided for @homepageEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No sections'**
  String get homepageEmptyTitle;

  /// No description provided for @homepageEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Add a section to control what the public Home shows.'**
  String get homepageEmptyBody;

  /// No description provided for @homepageFallbackTitle.
  ///
  /// In en, this message translates to:
  /// **'Trending fallback'**
  String get homepageFallbackTitle;

  /// No description provided for @homepageFallbackBody.
  ///
  /// In en, this message translates to:
  /// **'With no active section the public Home falls back to trending products, so it is never empty.'**
  String get homepageFallbackBody;

  /// No description provided for @addSection.
  ///
  /// In en, this message translates to:
  /// **'Add section'**
  String get addSection;

  /// No description provided for @editSection.
  ///
  /// In en, this message translates to:
  /// **'Edit section'**
  String get editSection;

  /// No description provided for @deleteSection.
  ///
  /// In en, this message translates to:
  /// **'Delete section'**
  String get deleteSection;

  /// No description provided for @deleteSectionConfirm.
  ///
  /// In en, this message translates to:
  /// **'The public Home stops showing it.'**
  String get deleteSectionConfirm;

  /// No description provided for @sectionProductLimit.
  ///
  /// In en, this message translates to:
  /// **'{count} products'**
  String sectionProductLimit(int count);

  /// No description provided for @sectionIncomplete.
  ///
  /// In en, this message translates to:
  /// **'missing its reference'**
  String get sectionIncomplete;

  /// No description provided for @sourceMappingBody.
  ///
  /// In en, this message translates to:
  /// **'A mapping suggests a destination during import. It never changes a category a curator already chose.'**
  String get sourceMappingBody;

  /// No description provided for @sourceMappingEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing observed yet'**
  String get sourceMappingEmptyTitle;

  /// No description provided for @sourceMappingEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Rows appear here as the importer sees AliExpress categories.'**
  String get sourceMappingEmptyBody;

  /// No description provided for @mappedTo.
  ///
  /// In en, this message translates to:
  /// **'Mapped to'**
  String get mappedTo;

  /// No description provided for @unmapped.
  ///
  /// In en, this message translates to:
  /// **'Unmapped'**
  String get unmapped;

  /// No description provided for @lastSeen.
  ///
  /// In en, this message translates to:
  /// **'last seen {day}'**
  String lastSeen(String day);

  /// No description provided for @mediaHealthBody.
  ///
  /// In en, this message translates to:
  /// **'Finds broken gallery references. Nothing is removed during a scan, and cleanup re-checks every reference on the server first.'**
  String get mediaHealthBody;

  /// No description provided for @mediaScanStart.
  ///
  /// In en, this message translates to:
  /// **'Start scan'**
  String get mediaScanStart;

  /// No description provided for @mediaScanIdleTitle.
  ///
  /// In en, this message translates to:
  /// **'No scan yet'**
  String get mediaScanIdleTitle;

  /// No description provided for @mediaScanIdleBody.
  ///
  /// In en, this message translates to:
  /// **'A scan probes published products’ images a page at a time.'**
  String get mediaScanIdleBody;

  /// No description provided for @mediaScanSummaryTitle.
  ///
  /// In en, this message translates to:
  /// **'This page'**
  String get mediaScanSummaryTitle;

  /// No description provided for @mediaChecked.
  ///
  /// In en, this message translates to:
  /// **'Checked'**
  String get mediaChecked;

  /// No description provided for @mediaHealthy.
  ///
  /// In en, this message translates to:
  /// **'Healthy'**
  String get mediaHealthy;

  /// No description provided for @mediaMissing.
  ///
  /// In en, this message translates to:
  /// **'Missing'**
  String get mediaMissing;

  /// No description provided for @mediaNeedsReview.
  ///
  /// In en, this message translates to:
  /// **'Needs review'**
  String get mediaNeedsReview;

  /// No description provided for @mediaCleanupTitle.
  ///
  /// In en, this message translates to:
  /// **'Clean up references'**
  String get mediaCleanupTitle;

  /// No description provided for @mediaCleanupSelected.
  ///
  /// In en, this message translates to:
  /// **'{count} references selected. Only definitely missing ones can be selected.'**
  String mediaCleanupSelected(int count);

  /// No description provided for @mediaCleanupStart.
  ///
  /// In en, this message translates to:
  /// **'Clean up'**
  String get mediaCleanupStart;

  /// No description provided for @mediaCleanupImpact.
  ///
  /// In en, this message translates to:
  /// **'You are about to remove {count} image references. A published product that loses its last image is unpublished automatically.'**
  String mediaCleanupImpact(int count);

  /// No description provided for @mediaCleanupConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Start cleanup'**
  String get mediaCleanupConfirmTitle;

  /// No description provided for @mediaCleanupConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'The server re-checks every reference first and skips any that has recovered.'**
  String get mediaCleanupConfirmBody;

  /// No description provided for @mediaCleanupReportTitle.
  ///
  /// In en, this message translates to:
  /// **'Cleanup result'**
  String get mediaCleanupReportTitle;

  /// No description provided for @mediaCleanupTotals.
  ///
  /// In en, this message translates to:
  /// **'Removed {removed} · Recovered and skipped {recovered} · Products changed {products}'**
  String mediaCleanupTotals(int removed, int recovered, int products);

  /// No description provided for @mediaCleanupUnpublished.
  ///
  /// In en, this message translates to:
  /// **'{count} products lost their last image and were unpublished:'**
  String mediaCleanupUnpublished(int count);

  /// No description provided for @curatorMetricsBody.
  ///
  /// In en, this message translates to:
  /// **'Product totals and approval ratio per curator.'**
  String get curatorMetricsBody;

  /// No description provided for @curatorMetricsLimitsTitle.
  ///
  /// In en, this message translates to:
  /// **'What this covers'**
  String get curatorMetricsLimitsTitle;

  /// No description provided for @curatorMetricsLimitsBody.
  ///
  /// In en, this message translates to:
  /// **'Counted from the product list itself. Views, saves, and outbound taps need the curator statistics functions, which are not built yet.'**
  String get curatorMetricsLimitsBody;

  /// No description provided for @curatorMetricsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No curators yet'**
  String get curatorMetricsEmptyTitle;

  /// No description provided for @curatorMetricsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Metrics appear once a curator owns a product.'**
  String get curatorMetricsEmptyBody;

  /// No description provided for @approvalRatio.
  ///
  /// In en, this message translates to:
  /// **'Approval ratio'**
  String get approvalRatio;

  /// No description provided for @usersBody.
  ///
  /// In en, this message translates to:
  /// **'Roles and account state. Every change is applied by the backend and recorded in the audit history.'**
  String get usersBody;

  /// No description provided for @usersEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No accounts'**
  String get usersEmptyTitle;

  /// No description provided for @usersEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Accounts appear here after their first sign-in.'**
  String get usersEmptyBody;

  /// No description provided for @changeRole.
  ///
  /// In en, this message translates to:
  /// **'Change role'**
  String get changeRole;

  /// No description provided for @changeRoleConfirm.
  ///
  /// In en, this message translates to:
  /// **'{name} becomes {role}. This takes effect in the backend, not just in this interface.'**
  String changeRoleConfirm(String name, String role);

  /// No description provided for @deactivateConfirm.
  ///
  /// In en, this message translates to:
  /// **'{name} loses access immediately and their protected navigation is removed.'**
  String deactivateConfirm(String name);

  /// No description provided for @activateConfirm.
  ///
  /// In en, this message translates to:
  /// **'{name} regains access with their existing role.'**
  String activateConfirm(String name);

  /// No description provided for @editDisplayName.
  ///
  /// In en, this message translates to:
  /// **'Edit name'**
  String get editDisplayName;

  /// No description provided for @recoveryLink.
  ///
  /// In en, this message translates to:
  /// **'Recovery link'**
  String get recoveryLink;

  /// No description provided for @recoveryLinkHelp.
  ///
  /// In en, this message translates to:
  /// **'Single use and short lived. Anyone holding it can set the password.'**
  String get recoveryLinkHelp;

  /// No description provided for @broadcastsBody.
  ///
  /// In en, this message translates to:
  /// **'Notifications sent to a whole audience at once.'**
  String get broadcastsBody;

  /// No description provided for @broadcastComposeTitle.
  ///
  /// In en, this message translates to:
  /// **'Compose'**
  String get broadcastComposeTitle;

  /// No description provided for @broadcastQueue.
  ///
  /// In en, this message translates to:
  /// **'Queue broadcast'**
  String get broadcastQueue;

  /// No description provided for @broadcastQueueNote.
  ///
  /// In en, this message translates to:
  /// **'Broadcasts enter a queue and are dispatched by the backend.'**
  String get broadcastQueueNote;

  /// No description provided for @broadcastQueueConfirm.
  ///
  /// In en, this message translates to:
  /// **'This will be sent to {audience}.'**
  String broadcastQueueConfirm(String audience);

  /// No description provided for @broadcastQueued.
  ///
  /// In en, this message translates to:
  /// **'Broadcast queued.'**
  String get broadcastQueued;

  /// No description provided for @broadcastHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get broadcastHistoryTitle;

  /// No description provided for @broadcastHistoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'No broadcasts yet.'**
  String get broadcastHistoryEmpty;

  /// No description provided for @broadcastRecipients.
  ///
  /// In en, this message translates to:
  /// **'{count} recipients'**
  String broadcastRecipients(int count);

  /// No description provided for @broadcastNotSent.
  ///
  /// In en, this message translates to:
  /// **'Not sent'**
  String get broadcastNotSent;

  /// No description provided for @audienceEveryone.
  ///
  /// In en, this message translates to:
  /// **'Everyone'**
  String get audienceEveryone;

  /// No description provided for @audienceShoppers.
  ///
  /// In en, this message translates to:
  /// **'Shoppers'**
  String get audienceShoppers;

  /// No description provided for @audienceCurators.
  ///
  /// In en, this message translates to:
  /// **'Curators'**
  String get audienceCurators;

  /// No description provided for @deliveryInApp.
  ///
  /// In en, this message translates to:
  /// **'In-app'**
  String get deliveryInApp;

  /// No description provided for @deliveryDevice.
  ///
  /// In en, this message translates to:
  /// **'Device'**
  String get deliveryDevice;

  /// No description provided for @deliveryBoth.
  ///
  /// In en, this message translates to:
  /// **'Both'**
  String get deliveryBoth;

  /// No description provided for @settingsBody.
  ///
  /// In en, this message translates to:
  /// **'Interface and localization defaults for every reader.'**
  String get settingsBody;

  /// No description provided for @settingsCoreTitle.
  ///
  /// In en, this message translates to:
  /// **'Core'**
  String get settingsCoreTitle;

  /// No description provided for @settingsSupportedLanguages.
  ///
  /// In en, this message translates to:
  /// **'Supported languages'**
  String get settingsSupportedLanguages;

  /// No description provided for @settingsLanguageRemovalNote.
  ///
  /// In en, this message translates to:
  /// **'Removing a language stops the editors offering it. Translations already stored are kept.'**
  String get settingsLanguageRemovalNote;

  /// No description provided for @settingsDefaultLanguage.
  ///
  /// In en, this message translates to:
  /// **'Default language'**
  String get settingsDefaultLanguage;

  /// No description provided for @settingsDefaultTheme.
  ///
  /// In en, this message translates to:
  /// **'Default appearance'**
  String get settingsDefaultTheme;

  /// No description provided for @settingsMonitoringTitle.
  ///
  /// In en, this message translates to:
  /// **'Monitoring'**
  String get settingsMonitoringTitle;

  /// No description provided for @settingsDigestHours.
  ///
  /// In en, this message translates to:
  /// **'Saved-search digest every {hours} hours'**
  String settingsDigestHours(int hours);

  /// No description provided for @settingsSaved.
  ///
  /// In en, this message translates to:
  /// **'Settings saved.'**
  String get settingsSaved;

  /// No description provided for @settingsProvidersTitle.
  ///
  /// In en, this message translates to:
  /// **'Provider connections'**
  String get settingsProvidersTitle;

  /// No description provided for @settingsProviderConnected.
  ///
  /// In en, this message translates to:
  /// **'Connected as {account}'**
  String settingsProviderConnected(String account);

  /// No description provided for @settingsProviderNotConnected.
  ///
  /// In en, this message translates to:
  /// **'Not connected. Shipping cost, delivery estimates and dispatch country are unavailable until it is.'**
  String get settingsProviderNotConnected;

  /// No description provided for @settingsProviderExpires.
  ///
  /// In en, this message translates to:
  /// **'Access ends {date}'**
  String settingsProviderExpires(String date);

  /// No description provided for @settingsProviderExpired.
  ///
  /// In en, this message translates to:
  /// **'The connection has expired.'**
  String get settingsProviderExpired;

  /// No description provided for @navTranslations.
  ///
  /// In en, this message translates to:
  /// **'Translations'**
  String get navTranslations;

  /// No description provided for @translationsBody.
  ///
  /// In en, this message translates to:
  /// **'Catalogue copy that is missing a language, translated in batches and saved product by product.'**
  String get translationsBody;

  /// No description provided for @translationsMissingEnglish.
  ///
  /// In en, this message translates to:
  /// **'Missing English'**
  String get translationsMissingEnglish;

  /// No description provided for @translationsMissingArabic.
  ///
  /// In en, this message translates to:
  /// **'Missing Arabic'**
  String get translationsMissingArabic;

  /// No description provided for @translationsHeuristicNote.
  ///
  /// In en, this message translates to:
  /// **'Missing Arabic is found by script rather than by an empty field: every import stores the English title from the provider in the Arabic column, so a product is listed here when its Arabic title carries no Arabic letter. A title of digits or punctuation alone is listed too, and Persian or Urdu text is not.'**
  String get translationsHeuristicNote;

  /// No description provided for @translationsScopeNote.
  ///
  /// In en, this message translates to:
  /// **'An administrator may edit a product at any status, so approved products are included. Each translation is saved as its own revision of that product, and a product changed elsewhere meanwhile fails on its own.'**
  String get translationsScopeNote;

  /// No description provided for @translationsRun.
  ///
  /// In en, this message translates to:
  /// **'Translate selected'**
  String get translationsRun;

  /// No description provided for @translationsProgress.
  ///
  /// In en, this message translates to:
  /// **'Translating {done} of {total}…'**
  String translationsProgress(int done, int total);

  /// No description provided for @translationsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing to translate'**
  String get translationsEmptyTitle;

  /// No description provided for @translationsEmptyEnglish.
  ///
  /// In en, this message translates to:
  /// **'Every product in the catalogue already carries an English row.'**
  String get translationsEmptyEnglish;

  /// No description provided for @translationsEmptyArabic.
  ///
  /// In en, this message translates to:
  /// **'Every Arabic title in the catalogue already carries Arabic letters.'**
  String get translationsEmptyArabic;

  /// No description provided for @translationsFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'The translation service did not run'**
  String get translationsFailedTitle;

  /// No description provided for @grantExpiredTitle.
  ///
  /// In en, this message translates to:
  /// **'{provider} is disconnected'**
  String grantExpiredTitle(String provider);

  /// No description provided for @grantExpiringTitle.
  ///
  /// In en, this message translates to:
  /// **'{provider} disconnects in {hours} hours'**
  String grantExpiringTitle(String provider, int hours);

  /// No description provided for @grantExpiringBody.
  ///
  /// In en, this message translates to:
  /// **'Shipping cost, delivery window and dispatch country are unavailable on every product until it is reconnected.'**
  String get grantExpiringBody;

  /// No description provided for @settingsProviderOpenAuthorization.
  ///
  /// In en, this message translates to:
  /// **'Open authorization page'**
  String get settingsProviderOpenAuthorization;

  /// No description provided for @settingsProviderAuthorizationFailed.
  ///
  /// In en, this message translates to:
  /// **'The authorization page could not be opened.'**
  String get settingsProviderAuthorizationFailed;

  /// No description provided for @settingsProviderCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Authorization code'**
  String get settingsProviderCodeLabel;

  /// No description provided for @settingsProviderCodeHelp.
  ///
  /// In en, this message translates to:
  /// **'Open the authorization page as the operations account, then paste the code from the address bar.'**
  String get settingsProviderCodeHelp;

  /// No description provided for @settingsProviderCodeFromLink.
  ///
  /// In en, this message translates to:
  /// **'The authorization redirect brought this code back. Check it belongs to the operations account, then connect.'**
  String get settingsProviderCodeFromLink;

  /// No description provided for @settingsProviderConnect.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get settingsProviderConnect;

  /// No description provided for @settingsProviderReconnect.
  ///
  /// In en, this message translates to:
  /// **'Reconnect'**
  String get settingsProviderReconnect;

  /// No description provided for @settingsProviderConnectedNow.
  ///
  /// In en, this message translates to:
  /// **'Provider connected.'**
  String get settingsProviderConnectedNow;

  /// No description provided for @aiAssistTitle.
  ///
  /// In en, this message translates to:
  /// **'Assisted drafting'**
  String get aiAssistTitle;

  /// No description provided for @aiAssistBody.
  ///
  /// In en, this message translates to:
  /// **'The assistant writes into this form and nowhere else. Everything it returns is machine-written, so read it and edit it before you submit. Nothing reaches the catalogue until you save.'**
  String get aiAssistBody;

  /// No description provided for @aiDraftFromSource.
  ///
  /// In en, this message translates to:
  /// **'Draft from source'**
  String get aiDraftFromSource;

  /// No description provided for @aiImproveField.
  ///
  /// In en, this message translates to:
  /// **'Rewrite with the assistant'**
  String get aiImproveField;

  /// No description provided for @aiTranslateIntoArabic.
  ///
  /// In en, this message translates to:
  /// **'English → Arabic'**
  String get aiTranslateIntoArabic;

  /// No description provided for @aiTranslateIntoEnglish.
  ///
  /// In en, this message translates to:
  /// **'Arabic → English'**
  String get aiTranslateIntoEnglish;

  /// No description provided for @aiWorking.
  ///
  /// In en, this message translates to:
  /// **'The assistant is working'**
  String get aiWorking;

  /// No description provided for @aiDraftApplied.
  ///
  /// In en, this message translates to:
  /// **'The draft was written into the form. Read it before you submit.'**
  String get aiDraftApplied;

  /// No description provided for @aiFieldRewritten.
  ///
  /// In en, this message translates to:
  /// **'The field was rewritten. Read it before you submit.'**
  String get aiFieldRewritten;

  /// No description provided for @aiTranslationApplied.
  ///
  /// In en, this message translates to:
  /// **'The translation was written into the form. Read it before you submit.'**
  String get aiTranslationApplied;

  /// No description provided for @aiFieldEmpty.
  ///
  /// In en, this message translates to:
  /// **'This field is empty, so there is nothing to rewrite.'**
  String get aiFieldEmpty;

  /// No description provided for @aiNothingToTranslate.
  ///
  /// In en, this message translates to:
  /// **'That side is empty, so there is nothing to translate.'**
  String get aiNothingToTranslate;

  /// No description provided for @aiNothingReturned.
  ///
  /// In en, this message translates to:
  /// **'The assistant returned nothing that could be applied.'**
  String get aiNothingReturned;

  /// No description provided for @aiTagsDropped.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{One suggested tag is outside the catalogue tag vocabulary and was dropped.} other{{count} suggested tags are outside the catalogue tag vocabulary and were dropped.}}'**
  String aiTagsDropped(int count);

  /// No description provided for @aiSpecsDropped.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{One suggested specification did not match a template field or its options and was dropped.} other{{count} suggested specifications did not match a template field or its options and were dropped.}}'**
  String aiSpecsDropped(int count);

  /// No description provided for @navAiServices.
  ///
  /// In en, this message translates to:
  /// **'AI services'**
  String get navAiServices;

  /// No description provided for @aiServicesBody.
  ///
  /// In en, this message translates to:
  /// **'Which provider and model each assisted surface calls, and the key it calls with.'**
  String get aiServicesBody;

  /// No description provided for @aiProviderConfigured.
  ///
  /// In en, this message translates to:
  /// **'A key is stored. Replace it below, or leave the field blank to keep it.'**
  String get aiProviderConfigured;

  /// No description provided for @aiProviderNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'No key stored. This surface falls back to the deployment secret, and refuses if there is none.'**
  String get aiProviderNotConfigured;

  /// No description provided for @aiProviderNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Provider'**
  String get aiProviderNameLabel;

  /// No description provided for @aiProviderNameUnset.
  ///
  /// In en, this message translates to:
  /// **'Choose a provider. This service will not run until one is set.'**
  String get aiProviderNameUnset;

  /// No description provided for @aiProviderModelLabel.
  ///
  /// In en, this message translates to:
  /// **'Model'**
  String get aiProviderModelLabel;

  /// No description provided for @aiProviderKeyLabel.
  ///
  /// In en, this message translates to:
  /// **'API key'**
  String get aiProviderKeyLabel;

  /// No description provided for @aiProviderKeyHelp.
  ///
  /// In en, this message translates to:
  /// **'Paste a key to replace the stored one. A stored key can never be read back, here or anywhere else.'**
  String get aiProviderKeyHelp;

  /// No description provided for @aiProviderSaved.
  ///
  /// In en, this message translates to:
  /// **'AI provider updated.'**
  String get aiProviderSaved;

  /// No description provided for @aiProviderClear.
  ///
  /// In en, this message translates to:
  /// **'Remove key'**
  String get aiProviderClear;

  /// No description provided for @aiProviderCleared.
  ///
  /// In en, this message translates to:
  /// **'Key removed. This surface falls back to the deployment secret.'**
  String get aiProviderCleared;

  /// No description provided for @aiAdvisory.
  ///
  /// In en, this message translates to:
  /// **'Machine-written and advisory. Nothing is saved or decided until you do it yourself.'**
  String get aiAdvisory;

  /// No description provided for @aiUnavailable.
  ///
  /// In en, this message translates to:
  /// **'AI services are unavailable on this build.'**
  String get aiUnavailable;

  /// No description provided for @aiReviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Assisted review'**
  String get aiReviewTitle;

  /// No description provided for @aiReviewRun.
  ///
  /// In en, this message translates to:
  /// **'Check this submission'**
  String get aiReviewRun;

  /// No description provided for @aiReviewRerun.
  ///
  /// In en, this message translates to:
  /// **'Check again'**
  String get aiReviewRerun;

  /// No description provided for @aiReviewNothing.
  ///
  /// In en, this message translates to:
  /// **'The assistant answered without anything to flag.'**
  String get aiReviewNothing;

  /// No description provided for @aiOpportunityTitle.
  ///
  /// In en, this message translates to:
  /// **'Why this ranks here'**
  String get aiOpportunityTitle;

  /// No description provided for @aiOpportunityRun.
  ///
  /// In en, this message translates to:
  /// **'Explain this score'**
  String get aiOpportunityRun;

  /// No description provided for @aiOpportunityRerun.
  ///
  /// In en, this message translates to:
  /// **'Explain again'**
  String get aiOpportunityRerun;

  /// No description provided for @aiOpportunityNothing.
  ///
  /// In en, this message translates to:
  /// **'The assistant answered without an explanation.'**
  String get aiOpportunityNothing;

  /// No description provided for @aiOpportunityStrengths.
  ///
  /// In en, this message translates to:
  /// **'Strengths'**
  String get aiOpportunityStrengths;

  /// No description provided for @aiOpportunityRisks.
  ///
  /// In en, this message translates to:
  /// **'Risks'**
  String get aiOpportunityRisks;

  /// No description provided for @aiReviewBlockTitle.
  ///
  /// In en, this message translates to:
  /// **'The assistant advises against approving this.'**
  String get aiReviewBlockTitle;

  /// No description provided for @aiReviewBlockBody.
  ///
  /// In en, this message translates to:
  /// **'Advice only. Every decision below stays open to you.'**
  String get aiReviewBlockBody;

  /// No description provided for @aiSeverityInfo.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get aiSeverityInfo;

  /// No description provided for @aiSeverityWarning.
  ///
  /// In en, this message translates to:
  /// **'Warning'**
  String get aiSeverityWarning;

  /// No description provided for @aiSeverityError.
  ///
  /// In en, this message translates to:
  /// **'Serious'**
  String get aiSeverityError;

  /// No description provided for @aiDraftTitle.
  ///
  /// In en, this message translates to:
  /// **'Assisted field drafting'**
  String get aiDraftTitle;

  /// No description provided for @aiDraftRun.
  ///
  /// In en, this message translates to:
  /// **'Draft fields'**
  String get aiDraftRun;

  /// No description provided for @aiDraftRerun.
  ///
  /// In en, this message translates to:
  /// **'Draft again'**
  String get aiDraftRerun;

  /// No description provided for @aiDraftNothing.
  ///
  /// In en, this message translates to:
  /// **'The assistant suggested no field this build can author.'**
  String get aiDraftNothing;

  /// No description provided for @aiDraftStaged.
  ///
  /// In en, this message translates to:
  /// **'Suggested, not saved. Add writes one field through the same path the Add field form uses.'**
  String get aiDraftStaged;

  /// No description provided for @aiDraftOptionsMissing.
  ///
  /// In en, this message translates to:
  /// **'A select field needs options and none were suggested, so this one cannot be added.'**
  String get aiDraftOptionsMissing;

  /// No description provided for @aiDraftAdded.
  ///
  /// In en, this message translates to:
  /// **'Field added to the template.'**
  String get aiDraftAdded;

  /// No description provided for @aiDraftUrlsLabel.
  ///
  /// In en, this message translates to:
  /// **'AliExpress product URLs'**
  String get aiDraftUrlsLabel;

  /// No description provided for @aiDraftUrlsHelp.
  ///
  /// In en, this message translates to:
  /// **'One per line. Optional — grounds suggestions in real listings instead of the category name alone.'**
  String get aiDraftUrlsHelp;

  /// No description provided for @aiDraftUrlsFailed.
  ///
  /// In en, this message translates to:
  /// **'None of those URLs could be read. Check the links and try again.'**
  String get aiDraftUrlsFailed;

  /// No description provided for @aiDraftUrlsSkipped.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 link} other{{count} links}} could not be read and were skipped.'**
  String aiDraftUrlsSkipped(int count);

  /// No description provided for @aiDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get aiDiscard;

  /// No description provided for @auditBody.
  ///
  /// In en, this message translates to:
  /// **'What the database accepted, written by the workflow functions themselves.'**
  String get auditBody;

  /// No description provided for @auditEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing recorded'**
  String get auditEmptyTitle;

  /// No description provided for @auditEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Administrator actions appear here as they happen.'**
  String get auditEmptyBody;

  /// No description provided for @auditUnknownActor.
  ///
  /// In en, this message translates to:
  /// **'Deleted account'**
  String get auditUnknownActor;

  /// No description provided for @aiModelCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Editorial model'**
  String get aiModelCardTitle;

  /// No description provided for @aiModelBody.
  ///
  /// In en, this message translates to:
  /// **'Every assisted action in the product editor and the review screens calls this one model, through Firebase AI Logic. There is no key to paste: the app proves itself with App Check.'**
  String get aiModelBody;

  /// No description provided for @aiModelNoKeyNote.
  ///
  /// In en, this message translates to:
  /// **'Authenticated through Firebase AI Logic — no API key is required for this model.'**
  String get aiModelNoKeyNote;

  /// No description provided for @aiModelTestFailed.
  ///
  /// In en, this message translates to:
  /// **'The test could not be completed:'**
  String get aiModelTestFailed;

  /// No description provided for @aiModelLabel.
  ///
  /// In en, this message translates to:
  /// **'Gemini model'**
  String get aiModelLabel;

  /// No description provided for @aiModelListNote.
  ///
  /// In en, this message translates to:
  /// **'A listed model is not always a working one — withdrawn models stay in the catalogue and fail on first use. Test before saving.'**
  String get aiModelListNote;

  /// No description provided for @aiModelListFailed.
  ///
  /// In en, this message translates to:
  /// **'The model list could not be read.'**
  String get aiModelListFailed;

  /// No description provided for @aiModelReload.
  ///
  /// In en, this message translates to:
  /// **'Reload list'**
  String get aiModelReload;

  /// No description provided for @aiModelTest.
  ///
  /// In en, this message translates to:
  /// **'Test'**
  String get aiModelTest;

  /// No description provided for @aiModelTestPassed.
  ///
  /// In en, this message translates to:
  /// **'The model answered. Assisted actions will work.'**
  String get aiModelTestPassed;

  /// No description provided for @aiModelSaved.
  ///
  /// In en, this message translates to:
  /// **'Model saved. Assisted actions use it from now on.'**
  String get aiModelSaved;

  /// No description provided for @aiModelTokenLimits.
  ///
  /// In en, this message translates to:
  /// **'{input} in / {output} out'**
  String aiModelTokenLimits(int input, int output);

  /// No description provided for @navSnapshots.
  ///
  /// In en, this message translates to:
  /// **'Snapshot drift'**
  String get navSnapshots;

  /// No description provided for @snapshotsBody.
  ///
  /// In en, this message translates to:
  /// **'Products whose live AliExpress values have moved away from the frozen editorial snapshot. Accept copies the live values in; Dismiss keeps the snapshot as written.'**
  String get snapshotsBody;

  /// No description provided for @snapshotsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing has drifted'**
  String get snapshotsEmptyTitle;

  /// No description provided for @snapshotsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Drift appears here after the next catalogue sync.'**
  String get snapshotsEmptyBody;

  /// No description provided for @driftFieldPrice.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get driftFieldPrice;

  /// No description provided for @driftFieldFeedback.
  ///
  /// In en, this message translates to:
  /// **'Positive feedback'**
  String get driftFieldFeedback;

  /// No description provided for @driftFieldOrders.
  ///
  /// In en, this message translates to:
  /// **'Orders in 30 days'**
  String get driftFieldOrders;

  /// No description provided for @driftChangeLine.
  ///
  /// In en, this message translates to:
  /// **'{field}: was {from} → {to}'**
  String driftChangeLine(String field, String from, String to);

  /// No description provided for @driftPercentValue.
  ///
  /// In en, this message translates to:
  /// **'{value}%'**
  String driftPercentValue(String value);

  /// No description provided for @driftValueUnknown.
  ///
  /// In en, this message translates to:
  /// **'not recorded'**
  String get driftValueUnknown;

  /// No description provided for @driftDetectedAt.
  ///
  /// In en, this message translates to:
  /// **'Detected {time}'**
  String driftDetectedAt(String time);

  /// No description provided for @driftDetectedUnknown.
  ///
  /// In en, this message translates to:
  /// **'Detection time was not recorded'**
  String get driftDetectedUnknown;

  /// No description provided for @driftAccept.
  ///
  /// In en, this message translates to:
  /// **'Accept update'**
  String get driftAccept;

  /// No description provided for @driftDismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get driftDismiss;

  /// No description provided for @driftAccepted.
  ///
  /// In en, this message translates to:
  /// **'Snapshot updated from the live values.'**
  String get driftAccepted;

  /// No description provided for @driftDismissed.
  ///
  /// In en, this message translates to:
  /// **'Kept the editorial snapshot.'**
  String get driftDismissed;

  /// No description provided for @navPromotionCalendar.
  ///
  /// In en, this message translates to:
  /// **'Promotion calendar'**
  String get navPromotionCalendar;

  /// No description provided for @promotionCalendarBody.
  ///
  /// In en, this message translates to:
  /// **'Coupon and campaign windows about to close, soonest first.'**
  String get promotionCalendarBody;

  /// No description provided for @promotionScopeAdministrator.
  ///
  /// In en, this message translates to:
  /// **'Every campaign and coupon in the catalogue.'**
  String get promotionScopeAdministrator;

  /// No description provided for @promotionScopeOwn.
  ///
  /// In en, this message translates to:
  /// **'Your own campaigns, and coupons on the products you own.'**
  String get promotionScopeOwn;

  /// No description provided for @promotionFilterUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get promotionFilterUpcoming;

  /// No description provided for @promotionFilterExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get promotionFilterExpired;

  /// No description provided for @promotionFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get promotionFilterAll;

  /// No description provided for @promotionKindCoupon.
  ///
  /// In en, this message translates to:
  /// **'Coupon'**
  String get promotionKindCoupon;

  /// No description provided for @promotionKindCampaign.
  ///
  /// In en, this message translates to:
  /// **'Campaign'**
  String get promotionKindCampaign;

  /// No description provided for @promotionKindUnrecognized.
  ///
  /// In en, this message translates to:
  /// **'Unrecognized entry'**
  String get promotionKindUnrecognized;

  /// No description provided for @promotionExpiredBadge.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get promotionExpiredBadge;

  /// No description provided for @promotionDaysLeft.
  ///
  /// In en, this message translates to:
  /// **'{days}d'**
  String promotionDaysLeft(int days);

  /// No description provided for @promotionNoEndDate.
  ///
  /// In en, this message translates to:
  /// **'No end date'**
  String get promotionNoEndDate;

  /// No description provided for @promotionWindowEnds.
  ///
  /// In en, this message translates to:
  /// **'Ends {date}'**
  String promotionWindowEnds(String date);

  /// No description provided for @promotionWindowEnded.
  ///
  /// In en, this message translates to:
  /// **'Ended {date}'**
  String promotionWindowEnded(String date);

  /// No description provided for @promotionCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get promotionCodeLabel;

  /// No description provided for @promotionCountryMissing.
  ///
  /// In en, this message translates to:
  /// **'No market recorded'**
  String get promotionCountryMissing;

  /// No description provided for @promotionCurrencyMissing.
  ///
  /// In en, this message translates to:
  /// **'No currency recorded'**
  String get promotionCurrencyMissing;

  /// No description provided for @promotionTruncated.
  ///
  /// In en, this message translates to:
  /// **'Only the first {limit} entries are shown.'**
  String promotionTruncated(int limit);

  /// No description provided for @promotionCalendarEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing expires yet'**
  String get promotionCalendarEmptyTitle;

  /// No description provided for @promotionCalendarEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'No campaign carries an end date yet, and no coupon has ever been cached. Coupons are absent for a reason rather than by chance: the AliExpress promotion API supports no Gulf market, so it is never asked about the countries this catalogue sells to. Campaigns you schedule appear here.'**
  String get promotionCalendarEmptyBody;

  /// No description provided for @promotionCalendarNoCoupons.
  ///
  /// In en, this message translates to:
  /// **'No coupons here, and none are expected: the AliExpress promotion API supports no Gulf market, so nothing is cached for this audience. This calendar holds campaign windows.'**
  String get promotionCalendarNoCoupons;

  /// No description provided for @promotionFilterEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing in this view'**
  String get promotionFilterEmptyTitle;

  /// No description provided for @promotionFilterEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Choose All to see every entry the calendar holds.'**
  String get promotionFilterEmptyBody;

  /// No description provided for @navAffiliateAlerts.
  ///
  /// In en, this message translates to:
  /// **'Affiliate alerts'**
  String get navAffiliateAlerts;

  /// No description provided for @affiliateAlertsBody.
  ///
  /// In en, this message translates to:
  /// **'Material price changes (5%), commission drops (1pp), promotion expiry, and confirmed availability changes.'**
  String get affiliateAlertsBody;

  /// No description provided for @affiliateAlertsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No alerts yet'**
  String get affiliateAlertsEmptyTitle;

  /// No description provided for @affiliateAlertsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Alerts appear here after the next catalogue sync.'**
  String get affiliateAlertsEmptyBody;

  /// No description provided for @alertTypePrice.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get alertTypePrice;

  /// No description provided for @alertTypeCommission.
  ///
  /// In en, this message translates to:
  /// **'Commission'**
  String get alertTypeCommission;

  /// No description provided for @alertTypePromotionExpiry.
  ///
  /// In en, this message translates to:
  /// **'Promotion expiry'**
  String get alertTypePromotionExpiry;

  /// No description provided for @alertTypeAvailability.
  ///
  /// In en, this message translates to:
  /// **'Availability'**
  String get alertTypeAvailability;

  /// No description provided for @alertTypeUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unrecognized alert'**
  String get alertTypeUnknown;

  /// No description provided for @alertChangeLine.
  ///
  /// In en, this message translates to:
  /// **'was {before} → {after}'**
  String alertChangeLine(String before, String after);

  /// No description provided for @alertValueMissing.
  ///
  /// In en, this message translates to:
  /// **'not recorded'**
  String get alertValueMissing;

  /// No description provided for @navAnalytics.
  ///
  /// In en, this message translates to:
  /// **'Product analytics'**
  String get navAnalytics;

  /// No description provided for @analyticsBody.
  ///
  /// In en, this message translates to:
  /// **'Which products are worth merchandising, and what this database can actually prove.'**
  String get analyticsBody;

  /// No description provided for @analyticsViewProducts.
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get analyticsViewProducts;

  /// No description provided for @analyticsViewCountries.
  ///
  /// In en, this message translates to:
  /// **'Countries'**
  String get analyticsViewCountries;

  /// No description provided for @analyticsViewOpportunities.
  ///
  /// In en, this message translates to:
  /// **'Opportunities'**
  String get analyticsViewOpportunities;

  /// No description provided for @analyticsViewFunnel.
  ///
  /// In en, this message translates to:
  /// **'Funnel'**
  String get analyticsViewFunnel;

  /// No description provided for @analyticsFunnelViews.
  ///
  /// In en, this message translates to:
  /// **'Product views'**
  String get analyticsFunnelViews;

  /// No description provided for @analyticsFunnelTaps.
  ///
  /// In en, this message translates to:
  /// **'Outbound taps'**
  String get analyticsFunnelTaps;

  /// No description provided for @analyticsFunnelOrders.
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get analyticsFunnelOrders;

  /// No description provided for @analyticsFunnelSettled.
  ///
  /// In en, this message translates to:
  /// **'Settled orders'**
  String get analyticsFunnelSettled;

  /// No description provided for @analyticsFunnelEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing has moved through yet'**
  String get analyticsFunnelEmptyTitle;

  /// No description provided for @analyticsFunnelEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'No product view, outbound tap or order was recorded in this window, so there is no funnel to draw.'**
  String get analyticsFunnelEmptyBody;

  /// No description provided for @analyticsFunnelFromPrevious.
  ///
  /// In en, this message translates to:
  /// **'{rate} of the step above'**
  String analyticsFunnelFromPrevious(String rate);

  /// No description provided for @analyticsFunnelNoRate.
  ///
  /// In en, this message translates to:
  /// **'The step above recorded nothing, so this is not a rate.'**
  String get analyticsFunnelNoRate;

  /// No description provided for @analyticsFunnelUndercount.
  ///
  /// In en, this message translates to:
  /// **'This step recorded more than the one above it, so the step above under-counts and the difference cannot be read as a conversion.'**
  String get analyticsFunnelUndercount;

  /// No description provided for @analyticsFunnelInvalid.
  ///
  /// In en, this message translates to:
  /// **'Invalid orders'**
  String get analyticsFunnelInvalid;

  /// No description provided for @analyticsFunnelSourceNote.
  ///
  /// In en, this message translates to:
  /// **'Views and taps are this application\'\'s own records; orders and settlement arrive from the AliExpress order pull, so the two halves start and stop independently.'**
  String get analyticsFunnelSourceNote;

  /// No description provided for @analyticsFilters.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get analyticsFilters;

  /// No description provided for @analyticsSort.
  ///
  /// In en, this message translates to:
  /// **'Sort by'**
  String get analyticsSort;

  /// No description provided for @analyticsSortOrders.
  ///
  /// In en, this message translates to:
  /// **'Orders (30 days)'**
  String get analyticsSortOrders;

  /// No description provided for @analyticsSortGrowth.
  ///
  /// In en, this message translates to:
  /// **'Growth'**
  String get analyticsSortGrowth;

  /// No description provided for @analyticsSortEstimatedValue.
  ///
  /// In en, this message translates to:
  /// **'Estimated value'**
  String get analyticsSortEstimatedValue;

  /// No description provided for @analyticsSortPriceLow.
  ///
  /// In en, this message translates to:
  /// **'Price, lowest first'**
  String get analyticsSortPriceLow;

  /// No description provided for @analyticsSortPriceHigh.
  ///
  /// In en, this message translates to:
  /// **'Price, highest first'**
  String get analyticsSortPriceHigh;

  /// No description provided for @analyticsGrowthPeriod.
  ///
  /// In en, this message translates to:
  /// **'Compare across'**
  String get analyticsGrowthPeriod;

  /// No description provided for @analyticsPeriodWeek.
  ///
  /// In en, this message translates to:
  /// **'A week'**
  String get analyticsPeriodWeek;

  /// No description provided for @analyticsPeriodMonth.
  ///
  /// In en, this message translates to:
  /// **'A month'**
  String get analyticsPeriodMonth;

  /// No description provided for @analyticsPeriodYear.
  ///
  /// In en, this message translates to:
  /// **'A year'**
  String get analyticsPeriodYear;

  /// No description provided for @analyticsMinPrice.
  ///
  /// In en, this message translates to:
  /// **'Min price'**
  String get analyticsMinPrice;

  /// No description provided for @analyticsMaxPrice.
  ///
  /// In en, this message translates to:
  /// **'Max price'**
  String get analyticsMaxPrice;

  /// No description provided for @analyticsMinOrders.
  ///
  /// In en, this message translates to:
  /// **'Min orders'**
  String get analyticsMinOrders;

  /// No description provided for @analyticsMinGrowth.
  ///
  /// In en, this message translates to:
  /// **'Min growth %'**
  String get analyticsMinGrowth;

  /// No description provided for @analyticsMinGrowthWarning.
  ///
  /// In en, this message translates to:
  /// **'A minimum growth excludes every product whose growth has not been measured, which today is all of them.'**
  String get analyticsMinGrowthWarning;

  /// No description provided for @analyticsClearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get analyticsClearFilters;

  /// No description provided for @analyticsSummary.
  ///
  /// In en, this message translates to:
  /// **'Across these filters'**
  String get analyticsSummary;

  /// No description provided for @analyticsTrackedProducts.
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get analyticsTrackedProducts;

  /// No description provided for @analyticsOrders30d.
  ///
  /// In en, this message translates to:
  /// **'Orders (30 days)'**
  String get analyticsOrders30d;

  /// No description provided for @analyticsProductsWithOrders.
  ///
  /// In en, this message translates to:
  /// **'With an order count'**
  String get analyticsProductsWithOrders;

  /// No description provided for @analyticsObservations.
  ///
  /// In en, this message translates to:
  /// **'Readings'**
  String get analyticsObservations;

  /// No description provided for @analyticsEstimatedValue.
  ///
  /// In en, this message translates to:
  /// **'Estimated value'**
  String get analyticsEstimatedValue;

  /// No description provided for @analyticsEstimatedValueNote.
  ///
  /// In en, this message translates to:
  /// **'An estimate: the current price multiplied by the order count AliExpress reports. None of this money was settled.'**
  String get analyticsEstimatedValueNote;

  /// No description provided for @analyticsAttributedGmv.
  ///
  /// In en, this message translates to:
  /// **'Attributed sales'**
  String get analyticsAttributedGmv;

  /// No description provided for @analyticsAttributionUnavailable.
  ///
  /// In en, this message translates to:
  /// **'No order can be traced to the tap that produced it: the affiliate link sends one tracking identifier for every product, so attributed sales are unmeasured rather than zero.'**
  String get analyticsAttributionUnavailable;

  /// No description provided for @analyticsNotMeasured.
  ///
  /// In en, this message translates to:
  /// **'Not measured'**
  String get analyticsNotMeasured;

  /// No description provided for @analyticsNoPrice.
  ///
  /// In en, this message translates to:
  /// **'No price'**
  String get analyticsNoPrice;

  /// No description provided for @analyticsPrice.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get analyticsPrice;

  /// No description provided for @analyticsUntitled.
  ///
  /// In en, this message translates to:
  /// **'Untitled product'**
  String get analyticsUntitled;

  /// No description provided for @analyticsPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get analyticsPrevious;

  /// No description provided for @analyticsNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get analyticsNext;

  /// No description provided for @analyticsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No products yet'**
  String get analyticsEmptyTitle;

  /// No description provided for @analyticsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'The catalogue is empty, so there is nothing to measure.'**
  String get analyticsEmptyBody;

  /// No description provided for @analyticsFilteredEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing matches these filters'**
  String get analyticsFilteredEmptyTitle;

  /// No description provided for @analyticsFilteredEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Widen or clear the filters to see the catalogue again.'**
  String get analyticsFilteredEmptyBody;

  /// No description provided for @analyticsGrowthNoObservations.
  ///
  /// In en, this message translates to:
  /// **'Growth is unmeasured: the product sync has never run, so this database holds no second reading to compare against.'**
  String get analyticsGrowthNoObservations;

  /// No description provided for @analyticsGrowthInsufficient.
  ///
  /// In en, this message translates to:
  /// **'Growth is unmeasured: there is history, but not yet two readings a full period apart.'**
  String get analyticsGrowthInsufficient;

  /// No description provided for @analyticsGrowthUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Growth is unmeasured for every product in this view.'**
  String get analyticsGrowthUnavailable;

  /// No description provided for @analyticsGapNoObservations.
  ///
  /// In en, this message translates to:
  /// **'The product sync has never run.'**
  String get analyticsGapNoObservations;

  /// No description provided for @analyticsGapInsufficient.
  ///
  /// In en, this message translates to:
  /// **'Not enough history to compare against.'**
  String get analyticsGapInsufficient;

  /// No description provided for @analyticsGapNoOrderReadings.
  ///
  /// In en, this message translates to:
  /// **'No reading recorded an order count.'**
  String get analyticsGapNoOrderReadings;

  /// No description provided for @analyticsGapZeroBaseline.
  ///
  /// In en, this message translates to:
  /// **'The earlier reading recorded no orders.'**
  String get analyticsGapZeroBaseline;

  /// No description provided for @analyticsGapNotStored.
  ///
  /// In en, this message translates to:
  /// **'This value is not stored anywhere in this database.'**
  String get analyticsGapNotStored;

  /// No description provided for @analyticsCountriesEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No orders to break down'**
  String get analyticsCountriesEmptyTitle;

  /// No description provided for @analyticsCountriesEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'No affiliate order has been ingested, so there is no ship-to country to group by. This is a job that has not run, not a market that never bought.'**
  String get analyticsCountriesEmptyBody;

  /// No description provided for @analyticsCountryTotals.
  ///
  /// In en, this message translates to:
  /// **'Across every country'**
  String get analyticsCountryTotals;

  /// No description provided for @analyticsOrders.
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get analyticsOrders;

  /// No description provided for @analyticsUnits.
  ///
  /// In en, this message translates to:
  /// **'Units'**
  String get analyticsUnits;

  /// No description provided for @analyticsProducts.
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get analyticsProducts;

  /// No description provided for @analyticsGmv.
  ///
  /// In en, this message translates to:
  /// **'Sales'**
  String get analyticsGmv;

  /// No description provided for @analyticsCommission.
  ///
  /// In en, this message translates to:
  /// **'Commission'**
  String get analyticsCommission;

  /// No description provided for @analyticsCountryUnknown.
  ///
  /// In en, this message translates to:
  /// **'No country recorded'**
  String get analyticsCountryUnknown;

  /// No description provided for @analyticsOpportunityEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing to rank yet'**
  String get analyticsOpportunityEmptyTitle;

  /// No description provided for @analyticsOpportunityEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'No product carries a measurable component, so no score can be composed.'**
  String get analyticsOpportunityEmptyBody;

  /// No description provided for @analyticsMeasuredComponents.
  ///
  /// In en, this message translates to:
  /// **'{measured} of {total} components measured'**
  String analyticsMeasuredComponents(int measured, int total);

  /// No description provided for @analyticsCountrySubtitle.
  ///
  /// In en, this message translates to:
  /// **'{orders} orders · {units} units · {products} products'**
  String analyticsCountrySubtitle(int orders, int units, int products);

  /// No description provided for @analyticsOpportunityMarket.
  ///
  /// In en, this message translates to:
  /// **'Scored for {country}, priced in {currency}.'**
  String analyticsOpportunityMarket(String country, String currency);

  /// No description provided for @analyticsComponentDemand.
  ///
  /// In en, this message translates to:
  /// **'Demand'**
  String get analyticsComponentDemand;

  /// No description provided for @analyticsComponentMomentum.
  ///
  /// In en, this message translates to:
  /// **'Momentum'**
  String get analyticsComponentMomentum;

  /// No description provided for @analyticsComponentMonetization.
  ///
  /// In en, this message translates to:
  /// **'Commission'**
  String get analyticsComponentMonetization;

  /// No description provided for @analyticsComponentConversion.
  ///
  /// In en, this message translates to:
  /// **'Conversion'**
  String get analyticsComponentConversion;

  /// No description provided for @analyticsComponentMarketFit.
  ///
  /// In en, this message translates to:
  /// **'Market fit'**
  String get analyticsComponentMarketFit;

  /// No description provided for @analyticsComponentStability.
  ///
  /// In en, this message translates to:
  /// **'Stability'**
  String get analyticsComponentStability;

  /// No description provided for @analyticsComponentUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unrecognized'**
  String get analyticsComponentUnknown;

  /// No description provided for @analyticsPageOf.
  ///
  /// In en, this message translates to:
  /// **'{first}–{last} of {total}'**
  String analyticsPageOf(int first, int last, int total);

  /// No description provided for @analyticsHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Product history'**
  String get analyticsHistoryTitle;

  /// No description provided for @analyticsHistoryBody.
  ///
  /// In en, this message translates to:
  /// **'What this database has recorded about one product over time.'**
  String get analyticsHistoryBody;

  /// No description provided for @analyticsHistoryEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing recorded yet'**
  String get analyticsHistoryEmptyTitle;

  /// No description provided for @analyticsHistoryEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'No reading has ever been taken for this product, so there is no price or demand history to show.'**
  String get analyticsHistoryEmptyBody;

  /// No description provided for @analyticsConfidence.
  ///
  /// In en, this message translates to:
  /// **'History coverage'**
  String get analyticsConfidence;

  /// No description provided for @analyticsConfidenceLevel.
  ///
  /// In en, this message translates to:
  /// **'Coverage'**
  String get analyticsConfidenceLevel;

  /// No description provided for @analyticsConfidenceReadings.
  ///
  /// In en, this message translates to:
  /// **'Readings'**
  String get analyticsConfidenceReadings;

  /// No description provided for @analyticsConfidenceSpan.
  ///
  /// In en, this message translates to:
  /// **'Spanning'**
  String get analyticsConfidenceSpan;

  /// No description provided for @analyticsConfidenceMeaning.
  ///
  /// In en, this message translates to:
  /// **'This measures how long this database has watched the product. It says nothing about whether the product is any good.'**
  String get analyticsConfidenceMeaning;

  /// No description provided for @analyticsConfidenceStale.
  ///
  /// In en, this message translates to:
  /// **'The newest reading is over a week old.'**
  String get analyticsConfidenceStale;

  /// No description provided for @analyticsConfidenceNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get analyticsConfidenceNone;

  /// No description provided for @analyticsConfidenceLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get analyticsConfidenceLow;

  /// No description provided for @analyticsConfidenceMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get analyticsConfidenceMedium;

  /// No description provided for @analyticsConfidenceHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get analyticsConfidenceHigh;

  /// No description provided for @analyticsReadings.
  ///
  /// In en, this message translates to:
  /// **'Readings'**
  String get analyticsReadings;

  /// No description provided for @analyticsLowestPrice.
  ///
  /// In en, this message translates to:
  /// **'Lowest seen'**
  String get analyticsLowestPrice;

  /// No description provided for @analyticsHighestPrice.
  ///
  /// In en, this message translates to:
  /// **'Highest seen'**
  String get analyticsHighestPrice;

  /// No description provided for @analyticsDays.
  ///
  /// In en, this message translates to:
  /// **'{days} days'**
  String analyticsDays(int days);

  /// No description provided for @navShopAnalytics.
  ///
  /// In en, this message translates to:
  /// **'Shop analytics'**
  String get navShopAnalytics;

  /// No description provided for @shopAnalyticsBody.
  ///
  /// In en, this message translates to:
  /// **'Which AliExpress shops this catalogue was sourced from, and how they differ.'**
  String get shopAnalyticsBody;

  /// No description provided for @shopCommissionTitle.
  ///
  /// In en, this message translates to:
  /// **'Commission rates'**
  String get shopCommissionTitle;

  /// No description provided for @shopCommissionStandard.
  ///
  /// In en, this message translates to:
  /// **'Standard rate'**
  String get shopCommissionStandard;

  /// No description provided for @shopCommissionRelevantMarket.
  ///
  /// In en, this message translates to:
  /// **'Relevant-market rate'**
  String get shopCommissionRelevantMarket;

  /// No description provided for @shopCommissionHotProduct.
  ///
  /// In en, this message translates to:
  /// **'Hot-product rate'**
  String get shopCommissionHotProduct;

  /// No description provided for @shopCommissionUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unrecognized rate'**
  String get shopCommissionUnknown;

  /// No description provided for @shopCommissionNotStored.
  ///
  /// In en, this message translates to:
  /// **'Not stored'**
  String get shopCommissionNotStored;

  /// No description provided for @shopCommissionExplanation.
  ///
  /// In en, this message translates to:
  /// **'No commission rate is stored anywhere in this database. The market snapshot has a column for one, but the job that fills that table has never written to it, and the frozen source payload carries no commission field at all. These will stay empty until the affiliate permission is granted — this is not a figure a running job will eventually supply.'**
  String get shopCommissionExplanation;

  /// No description provided for @shopCommissionWhyThree.
  ///
  /// In en, this message translates to:
  /// **'Three rates rather than one because the provider treats them differently: the relevant-market rate replaces the standard rate in eleven markets, and the hot-product rate is never the effective rate, because the payload never says whether a product is a hot product.'**
  String get shopCommissionWhyThree;

  /// No description provided for @shopAnalyticsOverview.
  ///
  /// In en, this message translates to:
  /// **'Across the catalogue'**
  String get shopAnalyticsOverview;

  /// No description provided for @shopAnalyticsShops.
  ///
  /// In en, this message translates to:
  /// **'Shops'**
  String get shopAnalyticsShops;

  /// No description provided for @shopAnalyticsWithoutShop.
  ///
  /// In en, this message translates to:
  /// **'Products with no shop'**
  String get shopAnalyticsWithoutShop;

  /// No description provided for @shopAnalyticsWithoutShopNote.
  ///
  /// In en, this message translates to:
  /// **'These products are counted but not grouped: AliExpress never named a shop for them, and inventing one would be worse than leaving them out of the rows below.'**
  String get shopAnalyticsWithoutShopNote;

  /// No description provided for @shopAnalyticsTruncated.
  ///
  /// In en, this message translates to:
  /// **'Only the busiest shops are shown.'**
  String get shopAnalyticsTruncated;

  /// No description provided for @shopAnalyticsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No shops to group by'**
  String get shopAnalyticsEmptyTitle;

  /// No description provided for @shopAnalyticsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'No product records the shop it came from, so there is nothing to group.'**
  String get shopAnalyticsEmptyBody;

  /// No description provided for @shopProducts.
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get shopProducts;

  /// No description provided for @shopApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get shopApproved;

  /// No description provided for @shopOrders30d.
  ///
  /// In en, this message translates to:
  /// **'Orders (30 days)'**
  String get shopOrders30d;

  /// No description provided for @shopFeedback.
  ///
  /// In en, this message translates to:
  /// **'Positive feedback'**
  String get shopFeedback;

  /// No description provided for @shopDrift.
  ///
  /// In en, this message translates to:
  /// **'Drifted'**
  String get shopDrift;

  /// No description provided for @shopDemandNotMeasured.
  ///
  /// In en, this message translates to:
  /// **'Not measured'**
  String get shopDemandNotMeasured;

  /// No description provided for @shopLowestPrice.
  ///
  /// In en, this message translates to:
  /// **'Cheapest'**
  String get shopLowestPrice;

  /// No description provided for @shopHighestPrice.
  ///
  /// In en, this message translates to:
  /// **'Dearest'**
  String get shopHighestPrice;

  /// No description provided for @shopCatalogueValue.
  ///
  /// In en, this message translates to:
  /// **'Shelf value'**
  String get shopCatalogueValue;

  /// No description provided for @shopNoPrice.
  ///
  /// In en, this message translates to:
  /// **'No price'**
  String get shopNoPrice;

  /// No description provided for @navReports.
  ///
  /// In en, this message translates to:
  /// **'Scheduled reports'**
  String get navReports;

  /// No description provided for @reportsBody.
  ///
  /// In en, this message translates to:
  /// **'A recurring digest of the catalogue, delivered on a schedule you choose.'**
  String get reportsBody;

  /// No description provided for @reportsStatus.
  ///
  /// In en, this message translates to:
  /// **'Your schedule'**
  String get reportsStatus;

  /// No description provided for @reportsNoneYet.
  ///
  /// In en, this message translates to:
  /// **'You have no scheduled report yet. Choose a frequency below to start one.'**
  String get reportsNoneYet;

  /// No description provided for @reportsState.
  ///
  /// In en, this message translates to:
  /// **'State'**
  String get reportsState;

  /// No description provided for @reportsActive.
  ///
  /// In en, this message translates to:
  /// **'Running'**
  String get reportsActive;

  /// No description provided for @reportsPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get reportsPaused;

  /// No description provided for @reportsNextSend.
  ///
  /// In en, this message translates to:
  /// **'Next report'**
  String get reportsNextSend;

  /// No description provided for @reportsLastSend.
  ///
  /// In en, this message translates to:
  /// **'Last report'**
  String get reportsLastSend;

  /// No description provided for @reportsNotScheduled.
  ///
  /// In en, this message translates to:
  /// **'Not scheduled'**
  String get reportsNotScheduled;

  /// No description provided for @reportsNeverSent.
  ///
  /// In en, this message translates to:
  /// **'Not sent yet'**
  String get reportsNeverSent;

  /// No description provided for @reportsTimezone.
  ///
  /// In en, this message translates to:
  /// **'Times are in {timezone}, and are calculated on the server so they stay correct across daylight saving changes.'**
  String reportsTimezone(String timezone);

  /// No description provided for @reportsSchedule.
  ///
  /// In en, this message translates to:
  /// **'When to send'**
  String get reportsSchedule;

  /// No description provided for @reportsFrequency.
  ///
  /// In en, this message translates to:
  /// **'How often'**
  String get reportsFrequency;

  /// No description provided for @reportsWeekly.
  ///
  /// In en, this message translates to:
  /// **'Every week'**
  String get reportsWeekly;

  /// No description provided for @reportsMonthly.
  ///
  /// In en, this message translates to:
  /// **'Every month, on the first'**
  String get reportsMonthly;

  /// No description provided for @reportsWeekday.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get reportsWeekday;

  /// No description provided for @reportsHour.
  ///
  /// In en, this message translates to:
  /// **'Hour'**
  String get reportsHour;

  /// No description provided for @reportsDelivery.
  ///
  /// In en, this message translates to:
  /// **'Deliver to'**
  String get reportsDelivery;

  /// No description provided for @reportsDeliveryInApp.
  ///
  /// In en, this message translates to:
  /// **'Notifications in the app'**
  String get reportsDeliveryInApp;

  /// No description provided for @reportsDeliveryDevice.
  ///
  /// In en, this message translates to:
  /// **'This device'**
  String get reportsDeliveryDevice;

  /// No description provided for @reportsDeliveryBoth.
  ///
  /// In en, this message translates to:
  /// **'Both'**
  String get reportsDeliveryBoth;

  /// No description provided for @reportsSave.
  ///
  /// In en, this message translates to:
  /// **'Save schedule'**
  String get reportsSave;

  /// No description provided for @reportsCancel.
  ///
  /// In en, this message translates to:
  /// **'Pause reports'**
  String get reportsCancel;

  /// No description provided for @reportsContents.
  ///
  /// In en, this message translates to:
  /// **'What the report contains'**
  String get reportsContents;

  /// No description provided for @reportsContentsBody.
  ///
  /// In en, this message translates to:
  /// **'Catalogue counts: how many products exist, how many are approved, how many are waiting for review, and how many shops they came from.'**
  String get reportsContentsBody;

  /// No description provided for @reportsContentsGap.
  ///
  /// In en, this message translates to:
  /// **'It does not include earnings. No affiliate order has ever been ingested, so there is nothing measured to report — the digest says so rather than sending a row of zeroes on a schedule.'**
  String get reportsContentsGap;

  /// No description provided for @analyticsGapNoDemandCeiling.
  ///
  /// In en, this message translates to:
  /// **'No product carries a demand reading to compare against.'**
  String get analyticsGapNoDemandCeiling;

  /// No description provided for @analyticsGapNoClicks.
  ///
  /// In en, this message translates to:
  /// **'Nothing was tapped, so there is no rate to compute.'**
  String get analyticsGapNoClicks;

  /// No description provided for @analyticsGapNoMarketSnapshot.
  ///
  /// In en, this message translates to:
  /// **'No market snapshot exists for this country and currency.'**
  String get analyticsGapNoMarketSnapshot;

  /// No description provided for @editImageWithAi.
  ///
  /// In en, this message translates to:
  /// **'Edit image with AI'**
  String get editImageWithAi;

  /// No description provided for @editImageWithAiBody.
  ///
  /// In en, this message translates to:
  /// **'The edited image is added to the gallery as a new, clearly marked image. The original is untouched, and nothing is saved until you save the draft.'**
  String get editImageWithAiBody;

  /// No description provided for @editImageInstruction.
  ///
  /// In en, this message translates to:
  /// **'What should change?'**
  String get editImageInstruction;

  /// No description provided for @generateImage.
  ///
  /// In en, this message translates to:
  /// **'Generate'**
  String get generateImage;

  /// No description provided for @generatedImageLabel.
  ///
  /// In en, this message translates to:
  /// **'AI-generated'**
  String get generatedImageLabel;

  /// No description provided for @generatedImageCaution.
  ///
  /// In en, this message translates to:
  /// **'Check this still shows the product a shopper will receive.'**
  String get generatedImageCaution;

  /// No description provided for @imageGeneratedNotice.
  ///
  /// In en, this message translates to:
  /// **'Generated image added to the gallery. Save the draft to keep it.'**
  String get imageGeneratedNotice;

  /// No description provided for @imageNotAddressable.
  ///
  /// In en, this message translates to:
  /// **'This image has no address to send yet. Save the draft, then try again.'**
  String get imageNotAddressable;

  /// No description provided for @warningGeneratedImage.
  ///
  /// In en, this message translates to:
  /// **'This gallery contains an AI-generated image. Confirm it still represents the real product before submitting.'**
  String get warningGeneratedImage;

  /// No description provided for @navJobs.
  ///
  /// In en, this message translates to:
  /// **'Jobs and runs'**
  String get navJobs;

  /// No description provided for @adminJobsBody.
  ///
  /// In en, this message translates to:
  /// **'What the backend jobs recorded, and which of them can be started again from here.'**
  String get adminJobsBody;

  /// No description provided for @jobFilterJob.
  ///
  /// In en, this message translates to:
  /// **'Job'**
  String get jobFilterJob;

  /// No description provided for @jobFilterAnyJob.
  ///
  /// In en, this message translates to:
  /// **'Any job'**
  String get jobFilterAnyJob;

  /// No description provided for @jobFilterStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get jobFilterStatus;

  /// No description provided for @jobFilterAnyStatus.
  ///
  /// In en, this message translates to:
  /// **'Any status'**
  String get jobFilterAnyStatus;

  /// No description provided for @jobFilterFailuresOnly.
  ///
  /// In en, this message translates to:
  /// **'Failures only'**
  String get jobFilterFailuresOnly;

  /// No description provided for @jobNeedsAttention.
  ///
  /// In en, this message translates to:
  /// **'Needs attention'**
  String get jobNeedsAttention;

  /// No description provided for @jobStatusQueued.
  ///
  /// In en, this message translates to:
  /// **'Queued'**
  String get jobStatusQueued;

  /// No description provided for @jobStatusRunning.
  ///
  /// In en, this message translates to:
  /// **'Running'**
  String get jobStatusRunning;

  /// No description provided for @jobStatusSucceeded.
  ///
  /// In en, this message translates to:
  /// **'Succeeded'**
  String get jobStatusSucceeded;

  /// No description provided for @jobStatusFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get jobStatusFailed;

  /// No description provided for @jobStatusUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unrecognized status'**
  String get jobStatusUnknown;

  /// No description provided for @jobRunStalled.
  ///
  /// In en, this message translates to:
  /// **'Started but never reported finishing.'**
  String get jobRunStalled;

  /// No description provided for @jobRunDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get jobRunDuration;

  /// No description provided for @jobRunIdempotencyKey.
  ///
  /// In en, this message translates to:
  /// **'Idempotency key'**
  String get jobRunIdempotencyKey;

  /// No description provided for @jobRunErrors.
  ///
  /// In en, this message translates to:
  /// **'Errors it kept'**
  String get jobRunErrors;

  /// No description provided for @jobRunCursorState.
  ///
  /// In en, this message translates to:
  /// **'What it recorded'**
  String get jobRunCursorState;

  /// No description provided for @jobRunsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No runs recorded'**
  String get jobRunsEmptyTitle;

  /// No description provided for @jobRunsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'No job has ever written a run record. Every job writes one under its own name, but a cron job that never fires also writes nothing — so this list staying empty is not evidence that they ran.'**
  String get jobRunsEmptyBody;

  /// No description provided for @jobRunsEmptyFilteredBody.
  ///
  /// In en, this message translates to:
  /// **'No run matches these filters. Widen them to see the rest.'**
  String get jobRunsEmptyFilteredBody;

  /// No description provided for @jobCatalogueTitle.
  ///
  /// In en, this message translates to:
  /// **'Every job'**
  String get jobCatalogueTitle;

  /// No description provided for @jobCatalogueBody.
  ///
  /// In en, this message translates to:
  /// **'The jobs this build knows of, and how each one is started. Every one of them now writes its own row here, including the six scheduled processors — but a cron job that never fires at all still leaves nothing, so an absent row means it has not run, not that it ran clean.'**
  String get jobCatalogueBody;

  /// No description provided for @jobRecordsRuns.
  ///
  /// In en, this message translates to:
  /// **'Records a run here.'**
  String get jobRecordsRuns;

  /// No description provided for @jobCronRecordsRunsCaveat.
  ///
  /// In en, this message translates to:
  /// **'Only when it fires — an absent row means it has not run, not that it ran clean.'**
  String get jobCronRecordsRunsCaveat;

  /// No description provided for @jobCronOnly.
  ///
  /// In en, this message translates to:
  /// **'Scheduled only — no client may start it.'**
  String get jobCronOnly;

  /// No description provided for @jobNameAliSync.
  ///
  /// In en, this message translates to:
  /// **'Catalogue sync and drift detection'**
  String get jobNameAliSync;

  /// No description provided for @jobNameAliOrders.
  ///
  /// In en, this message translates to:
  /// **'Affiliate order pull'**
  String get jobNameAliOrders;

  /// No description provided for @jobNameRecomputeScores.
  ///
  /// In en, this message translates to:
  /// **'Discovery score recompute'**
  String get jobNameRecomputeScores;

  /// No description provided for @jobNameCampaignSchedule.
  ///
  /// In en, this message translates to:
  /// **'Campaign schedule transitions'**
  String get jobNameCampaignSchedule;

  /// No description provided for @jobNameSavedSearchDeliveries.
  ///
  /// In en, this message translates to:
  /// **'Saved-search deliveries'**
  String get jobNameSavedSearchDeliveries;

  /// No description provided for @jobNameProductWatchlists.
  ///
  /// In en, this message translates to:
  /// **'Watchlist alerts'**
  String get jobNameProductWatchlists;

  /// No description provided for @jobNameFxRefresh.
  ///
  /// In en, this message translates to:
  /// **'Currency rate refresh'**
  String get jobNameFxRefresh;

  /// No description provided for @jobNameProviderGrantAlerts.
  ///
  /// In en, this message translates to:
  /// **'Provider authorization alerts'**
  String get jobNameProviderGrantAlerts;

  /// No description provided for @jobNameAnalyticsReports.
  ///
  /// In en, this message translates to:
  /// **'Scheduled report digests'**
  String get jobNameAnalyticsReports;

  /// No description provided for @jobNameDataRetention.
  ///
  /// In en, this message translates to:
  /// **'Expired cache and run-history cleanup'**
  String get jobNameDataRetention;

  /// No description provided for @jobRunCounts.
  ///
  /// In en, this message translates to:
  /// **'Scanned {scanned}, changed {changed}, skipped {skipped}, failed {failed}.'**
  String jobRunCounts(int scanned, int changed, int skipped, int failed);

  /// No description provided for @jobRunSeconds.
  ///
  /// In en, this message translates to:
  /// **'{seconds}s'**
  String jobRunSeconds(int seconds);

  /// No description provided for @navHealth.
  ///
  /// In en, this message translates to:
  /// **'System health'**
  String get navHealth;

  /// No description provided for @adminHealthBody.
  ///
  /// In en, this message translates to:
  /// **'The operational checks phase 9 requires — schema, schedules, data freshness, and provider configuration — run against the live database rather than the files that describe it.'**
  String get adminHealthBody;

  /// No description provided for @healthRefreshTooltip.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get healthRefreshTooltip;

  /// No description provided for @healthWorstStatus.
  ///
  /// In en, this message translates to:
  /// **'Worst status: {status}.'**
  String healthWorstStatus(String status);

  /// No description provided for @healthGeneratedAt.
  ///
  /// In en, this message translates to:
  /// **'Generated {when}.'**
  String healthGeneratedAt(String when);

  /// No description provided for @healthCounts.
  ///
  /// In en, this message translates to:
  /// **'{ok} ok, {warning} warning, {failed} failed, {unmeasurable} unmeasurable.'**
  String healthCounts(int ok, int warning, int failed, int unmeasurable);

  /// No description provided for @healthStatusOk.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get healthStatusOk;

  /// No description provided for @healthStatusWarning.
  ///
  /// In en, this message translates to:
  /// **'Warning'**
  String get healthStatusWarning;

  /// No description provided for @healthStatusFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get healthStatusFailed;

  /// No description provided for @healthStatusUnmeasurable.
  ///
  /// In en, this message translates to:
  /// **'Unmeasurable'**
  String get healthStatusUnmeasurable;

  /// No description provided for @healthObserved.
  ///
  /// In en, this message translates to:
  /// **'Examined {observed}.'**
  String healthObserved(int observed);

  /// No description provided for @healthItemsTruncated.
  ///
  /// In en, this message translates to:
  /// **'Showing {shown} of {failing}.'**
  String healthItemsTruncated(int shown, int failing);

  /// No description provided for @healthUnknownCheckTitle.
  ///
  /// In en, this message translates to:
  /// **'Unrecognized check ({key})'**
  String healthUnknownCheckTitle(String key);

  /// No description provided for @healthGroupAuthorization.
  ///
  /// In en, this message translates to:
  /// **'Authorization'**
  String get healthGroupAuthorization;

  /// No description provided for @healthGroupSchema.
  ///
  /// In en, this message translates to:
  /// **'Schema'**
  String get healthGroupSchema;

  /// No description provided for @healthGroupSchedules.
  ///
  /// In en, this message translates to:
  /// **'Schedules'**
  String get healthGroupSchedules;

  /// No description provided for @healthGroupData.
  ///
  /// In en, this message translates to:
  /// **'Data'**
  String get healthGroupData;

  /// No description provided for @healthGroupProviders.
  ///
  /// In en, this message translates to:
  /// **'Providers'**
  String get healthGroupProviders;

  /// No description provided for @healthGroupOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get healthGroupOther;

  /// No description provided for @healthEmptyChecksTitle.
  ///
  /// In en, this message translates to:
  /// **'No checks returned'**
  String get healthEmptyChecksTitle;

  /// No description provided for @healthEmptyChecksBody.
  ///
  /// In en, this message translates to:
  /// **'system_health() answered with none of its thirteen checks. That is a failure to render as one, not an empty catalogue.'**
  String get healthEmptyChecksBody;

  /// No description provided for @healthRowLevelSecurityTitle.
  ///
  /// In en, this message translates to:
  /// **'Row-level security'**
  String get healthRowLevelSecurityTitle;

  /// No description provided for @healthRowLevelSecurityExplanation.
  ///
  /// In en, this message translates to:
  /// **'Confirms row-level security is enabled on every table exposed to PostgREST.'**
  String get healthRowLevelSecurityExplanation;

  /// No description provided for @healthPolicyWithCheckTitle.
  ///
  /// In en, this message translates to:
  /// **'Update policies pair USING with WITH CHECK'**
  String get healthPolicyWithCheckTitle;

  /// No description provided for @healthPolicyWithCheckExplanation.
  ///
  /// In en, this message translates to:
  /// **'Confirms every update policy pairs a USING clause with a WITH CHECK clause, so a row cannot be updated into a shape its own policy would refuse.'**
  String get healthPolicyWithCheckExplanation;

  /// No description provided for @healthFunctionSearchPathTitle.
  ///
  /// In en, this message translates to:
  /// **'Function search_path'**
  String get healthFunctionSearchPathTitle;

  /// No description provided for @healthFunctionSearchPathExplanation.
  ///
  /// In en, this message translates to:
  /// **'Confirms every SECURITY DEFINER function pins an explicit search_path, so it cannot be tricked by a schema earlier on the calling path.'**
  String get healthFunctionSearchPathExplanation;

  /// No description provided for @healthFunctionExecuteGrantsTitle.
  ///
  /// In en, this message translates to:
  /// **'Function execute grants'**
  String get healthFunctionExecuteGrantsTitle;

  /// No description provided for @healthFunctionExecuteGrantsExplanation.
  ///
  /// In en, this message translates to:
  /// **'Confirms a function EXECUTE grant is no wider than the role that actually needs it.'**
  String get healthFunctionExecuteGrantsExplanation;

  /// No description provided for @healthMigrationOrderTitle.
  ///
  /// In en, this message translates to:
  /// **'Migration order'**
  String get healthMigrationOrderTitle;

  /// No description provided for @healthMigrationOrderExplanation.
  ///
  /// In en, this message translates to:
  /// **'Confirms every migration file name sorts into the order it was actually applied, with no gap.'**
  String get healthMigrationOrderExplanation;

  /// No description provided for @healthForeignKeyIndexesTitle.
  ///
  /// In en, this message translates to:
  /// **'Foreign key indexes'**
  String get healthForeignKeyIndexesTitle;

  /// No description provided for @healthForeignKeyIndexesExplanation.
  ///
  /// In en, this message translates to:
  /// **'Confirms every foreign key column carries a supporting index.'**
  String get healthForeignKeyIndexesExplanation;

  /// No description provided for @healthCronSchedulesTitle.
  ///
  /// In en, this message translates to:
  /// **'Cron schedules'**
  String get healthCronSchedulesTitle;

  /// No description provided for @healthCronSchedulesExplanation.
  ///
  /// In en, this message translates to:
  /// **'Confirms every scheduled processor still has a pg_cron entry.'**
  String get healthCronSchedulesExplanation;

  /// No description provided for @healthCronExecutionTitle.
  ///
  /// In en, this message translates to:
  /// **'Cron execution'**
  String get healthCronExecutionTitle;

  /// No description provided for @healthCronExecutionExplanation.
  ///
  /// In en, this message translates to:
  /// **'Confirms every scheduled processor has actually run inside its expected window.'**
  String get healthCronExecutionExplanation;

  /// No description provided for @healthJobFailuresTitle.
  ///
  /// In en, this message translates to:
  /// **'Job failures'**
  String get healthJobFailuresTitle;

  /// No description provided for @healthJobFailuresExplanation.
  ///
  /// In en, this message translates to:
  /// **'Confirms recent job_runs rows are not reporting failures.'**
  String get healthJobFailuresExplanation;

  /// No description provided for @healthFxFreshnessTitle.
  ///
  /// In en, this message translates to:
  /// **'Currency rate freshness'**
  String get healthFxFreshnessTitle;

  /// No description provided for @healthFxFreshnessExplanation.
  ///
  /// In en, this message translates to:
  /// **'Confirms the currency pegs and the floating rates were refreshed inside their expected window.'**
  String get healthFxFreshnessExplanation;

  /// No description provided for @healthMarketCacheFreshnessTitle.
  ///
  /// In en, this message translates to:
  /// **'Market cache freshness'**
  String get healthMarketCacheFreshnessTitle;

  /// No description provided for @healthMarketCacheFreshnessExplanation.
  ///
  /// In en, this message translates to:
  /// **'Confirms cached market snapshots were refreshed inside their expected window.'**
  String get healthMarketCacheFreshnessExplanation;

  /// No description provided for @healthProviderGrantTitle.
  ///
  /// In en, this message translates to:
  /// **'Provider authorization'**
  String get healthProviderGrantTitle;

  /// No description provided for @healthProviderGrantExplanation.
  ///
  /// In en, this message translates to:
  /// **'Confirms no provider authorization is due to expire without a renewal in flight.'**
  String get healthProviderGrantExplanation;

  /// No description provided for @healthProviderConfigurationTitle.
  ///
  /// In en, this message translates to:
  /// **'Provider configuration'**
  String get healthProviderConfigurationTitle;

  /// No description provided for @healthProviderConfigurationExplanation.
  ///
  /// In en, this message translates to:
  /// **'Confirms every enabled provider still has its configuration on file.'**
  String get healthProviderConfigurationExplanation;

  /// No description provided for @csvColumnProduct.
  ///
  /// In en, this message translates to:
  /// **'Product'**
  String get csvColumnProduct;

  /// No description provided for @csvColumnStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get csvColumnStatus;

  /// No description provided for @csvColumnCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get csvColumnCategory;

  /// No description provided for @csvColumnShop.
  ///
  /// In en, this message translates to:
  /// **'Shop'**
  String get csvColumnShop;

  /// No description provided for @csvColumnGrowth.
  ///
  /// In en, this message translates to:
  /// **'Growth %'**
  String get csvColumnGrowth;

  /// No description provided for @csvColumnCountry.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get csvColumnCountry;

  /// No description provided for @csvColumnScore.
  ///
  /// In en, this message translates to:
  /// **'Score'**
  String get csvColumnScore;

  /// No description provided for @csvColumnMeasuredComponents.
  ///
  /// In en, this message translates to:
  /// **'Components measured'**
  String get csvColumnMeasuredComponents;

  /// No description provided for @csvColumnClicks.
  ///
  /// In en, this message translates to:
  /// **'Clicks'**
  String get csvColumnClicks;

  /// No description provided for @csvColumnLastReading.
  ///
  /// In en, this message translates to:
  /// **'Last reading'**
  String get csvColumnLastReading;

  /// No description provided for @csvExportPageOnly.
  ///
  /// In en, this message translates to:
  /// **'Exports the rows on this page.'**
  String get csvExportPageOnly;

  /// No description provided for @csvShareSubjectProductAnalytics.
  ///
  /// In en, this message translates to:
  /// **'Lookta product analytics'**
  String get csvShareSubjectProductAnalytics;

  /// No description provided for @csvShareSubjectCountryAnalytics.
  ///
  /// In en, this message translates to:
  /// **'Lookta orders by country'**
  String get csvShareSubjectCountryAnalytics;

  /// No description provided for @csvShareSubjectOpportunities.
  ///
  /// In en, this message translates to:
  /// **'Lookta opportunity leaderboard'**
  String get csvShareSubjectOpportunities;

  /// No description provided for @csvExport.
  ///
  /// In en, this message translates to:
  /// **'Export CSV'**
  String get csvExport;

  /// No description provided for @csvExportEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing to export yet'**
  String get csvExportEmpty;

  /// No description provided for @csvExportFailed.
  ///
  /// In en, this message translates to:
  /// **'The export could not be shared.'**
  String get csvExportFailed;

  /// No description provided for @csvColumnShopName.
  ///
  /// In en, this message translates to:
  /// **'Shop'**
  String get csvColumnShopName;

  /// No description provided for @csvColumnName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get csvColumnName;

  /// No description provided for @csvColumnCommission.
  ///
  /// In en, this message translates to:
  /// **'Commission'**
  String get csvColumnCommission;

  /// No description provided for @csvColumnObservedAt.
  ///
  /// In en, this message translates to:
  /// **'Observed at'**
  String get csvColumnObservedAt;

  /// No description provided for @csvColumnAvailability.
  ///
  /// In en, this message translates to:
  /// **'Availability'**
  String get csvColumnAvailability;

  /// No description provided for @csvShareSubjectShopAnalytics.
  ///
  /// In en, this message translates to:
  /// **'Lookta shop analytics'**
  String get csvShareSubjectShopAnalytics;

  /// No description provided for @csvShareSubjectEarningsTopProducts.
  ///
  /// In en, this message translates to:
  /// **'Lookta top products'**
  String get csvShareSubjectEarningsTopProducts;

  /// No description provided for @csvShareSubjectEarningsTopCurators.
  ///
  /// In en, this message translates to:
  /// **'Lookta top curators'**
  String get csvShareSubjectEarningsTopCurators;

  /// No description provided for @csvShareSubjectEarningsFunnel.
  ///
  /// In en, this message translates to:
  /// **'Lookta affiliate funnel'**
  String get csvShareSubjectEarningsFunnel;

  /// No description provided for @csvShareSubjectProductHistory.
  ///
  /// In en, this message translates to:
  /// **'Lookta product history'**
  String get csvShareSubjectProductHistory;

  /// No description provided for @imageStudioTitle.
  ///
  /// In en, this message translates to:
  /// **'Image studio'**
  String get imageStudioTitle;

  /// No description provided for @imageStudioOriginal.
  ///
  /// In en, this message translates to:
  /// **'Original'**
  String get imageStudioOriginal;

  /// No description provided for @imageStudioVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {index}'**
  String imageStudioVersion(int index);

  /// No description provided for @imageStudioUseThis.
  ///
  /// In en, this message translates to:
  /// **'Use this version'**
  String get imageStudioUseThis;

  /// No description provided for @imageStudioEditing.
  ///
  /// In en, this message translates to:
  /// **'Editing: {version}'**
  String imageStudioEditing(String version);

  /// No description provided for @priceRangeSemantics.
  ///
  /// In en, this message translates to:
  /// **'Price from {low} to {high}'**
  String priceRangeSemantics(String low, String high);

  /// No description provided for @priceDisplayTitle.
  ///
  /// In en, this message translates to:
  /// **'Which price to show'**
  String get priceDisplayTitle;

  /// No description provided for @priceDisplayBody.
  ///
  /// In en, this message translates to:
  /// **'These options are priced differently, so the catalogue needs to know which figure to show on cards and in filters.'**
  String get priceDisplayBody;

  /// No description provided for @priceDisplayRange.
  ///
  /// In en, this message translates to:
  /// **'Range'**
  String get priceDisplayRange;

  /// No description provided for @priceDisplayAverage.
  ///
  /// In en, this message translates to:
  /// **'Average'**
  String get priceDisplayAverage;

  /// No description provided for @priceDisplayVariant.
  ///
  /// In en, this message translates to:
  /// **'One option'**
  String get priceDisplayVariant;

  /// No description provided for @priceDisplayPinned.
  ///
  /// In en, this message translates to:
  /// **'Option to price from'**
  String get priceDisplayPinned;

  /// No description provided for @findCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No finds} =1{1 find} other{{count} finds}}'**
  String findCount(int count);

  /// No description provided for @exploreByInterest.
  ///
  /// In en, this message translates to:
  /// **'Browse by interest'**
  String get exploreByInterest;

  /// No description provided for @exploreCollections.
  ///
  /// In en, this message translates to:
  /// **'Collections'**
  String get exploreCollections;

  /// No description provided for @exploreForYou.
  ///
  /// In en, this message translates to:
  /// **'For you'**
  String get exploreForYou;

  /// No description provided for @exploreForYouNote.
  ///
  /// In en, this message translates to:
  /// **'From the interests you chose. Worked out on your phone.'**
  String get exploreForYouNote;

  /// No description provided for @exploreForYouChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get exploreForYouChange;

  /// No description provided for @exploreShelf.
  ///
  /// In en, this message translates to:
  /// **'The shelf'**
  String get exploreShelf;

  /// No description provided for @exploreShelfNote.
  ///
  /// In en, this message translates to:
  /// **'Everything we’ve published'**
  String get exploreShelfNote;

  /// No description provided for @shelfTrending.
  ///
  /// In en, this message translates to:
  /// **'Trending'**
  String get shelfTrending;

  /// No description provided for @shelfNewest.
  ///
  /// In en, this message translates to:
  /// **'Newest'**
  String get shelfNewest;

  /// No description provided for @shelfCheapest.
  ///
  /// In en, this message translates to:
  /// **'Cheapest'**
  String get shelfCheapest;

  /// No description provided for @shelfTopRated.
  ///
  /// In en, this message translates to:
  /// **'Top rated'**
  String get shelfTopRated;

  /// No description provided for @surpriseMe.
  ///
  /// In en, this message translates to:
  /// **'Surprise me'**
  String get surpriseMe;

  /// No description provided for @surpriseMeBody.
  ///
  /// In en, this message translates to:
  /// **'Five finds, one after another. Keep it or pass.'**
  String get surpriseMeBody;

  /// No description provided for @surpriseUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo the last one'**
  String get surpriseUndo;

  /// No description provided for @surpriseProgress.
  ///
  /// In en, this message translates to:
  /// **'Find {at} of {total}'**
  String surpriseProgress(int at, int total);

  /// No description provided for @surpriseChoosing.
  ///
  /// In en, this message translates to:
  /// **'Choosing for you'**
  String get surpriseChoosing;

  /// No description provided for @surprisePass.
  ///
  /// In en, this message translates to:
  /// **'Pass'**
  String get surprisePass;

  /// No description provided for @surpriseLook.
  ///
  /// In en, this message translates to:
  /// **'Look'**
  String get surpriseLook;

  /// No description provided for @surpriseKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep'**
  String get surpriseKeep;

  /// No description provided for @surpriseDoneFive.
  ///
  /// In en, this message translates to:
  /// **'Those were your five'**
  String get surpriseDoneFive;

  /// No description provided for @surpriseDoneFew.
  ///
  /// In en, this message translates to:
  /// **'That was your draw'**
  String get surpriseDoneFew;

  /// No description provided for @surpriseKeptNone.
  ///
  /// In en, this message translates to:
  /// **'You kept none. Fair enough, you’re hard to please.'**
  String get surpriseKeptNone;

  /// No description provided for @surpriseKeptAll.
  ///
  /// In en, this message translates to:
  /// **'You kept them all!'**
  String get surpriseKeptAll;

  /// No description provided for @surpriseKeptSome.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{You kept 1. It’s in Saved.} other{You kept {count}. They’re in Saved.}}'**
  String surpriseKeptSome(int count);

  /// No description provided for @surpriseKeptLabel.
  ///
  /// In en, this message translates to:
  /// **'{title}, kept'**
  String surpriseKeptLabel(String title);

  /// No description provided for @surpriseMoreFive.
  ///
  /// In en, this message translates to:
  /// **'Five more'**
  String get surpriseMoreFive;

  /// No description provided for @surpriseMoreFew.
  ///
  /// In en, this message translates to:
  /// **'Draw again'**
  String get surpriseMoreFew;

  /// No description provided for @surpriseEnough.
  ///
  /// In en, this message translates to:
  /// **'That’s enough for today'**
  String get surpriseEnough;

  /// No description provided for @surpriseEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing to draw from yet'**
  String get surpriseEmptyTitle;

  /// No description provided for @surpriseEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Try again once the catalogue has loaded.'**
  String get surpriseEmptyBody;

  /// No description provided for @savedTitle.
  ///
  /// In en, this message translates to:
  /// **'My finds'**
  String get savedTitle;

  /// No description provided for @savedNone.
  ///
  /// In en, this message translates to:
  /// **'Nothing saved yet'**
  String get savedNone;

  /// No description provided for @savedOnPhone.
  ///
  /// In en, this message translates to:
  /// **'{finds} on this phone'**
  String savedOnPhone(String finds);

  /// No description provided for @savedOnAccount.
  ///
  /// In en, this message translates to:
  /// **'{finds} in your account'**
  String savedOnAccount(String finds);

  /// No description provided for @savedStartTitle.
  ///
  /// In en, this message translates to:
  /// **'Start with one'**
  String get savedStartTitle;

  /// No description provided for @savedStartBody.
  ///
  /// In en, this message translates to:
  /// **'Tap the frame beside anything you like and it stays here.'**
  String get savedStartBody;

  /// No description provided for @savedOpenHome.
  ///
  /// In en, this message translates to:
  /// **'Open Discover'**
  String get savedOpenHome;

  /// No description provided for @savedPhotos.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get savedPhotos;

  /// No description provided for @savedList.
  ///
  /// In en, this message translates to:
  /// **'List and notes'**
  String get savedList;

  /// No description provided for @savedMissing.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 saved find isn’t listed right now.} other{{count} saved finds aren’t listed right now.}}'**
  String savedMissing(int count);

  /// No description provided for @savedHoldHint.
  ///
  /// In en, this message translates to:
  /// **'Hold to add to a board'**
  String get savedHoldHint;

  /// No description provided for @recentlyOpened.
  ///
  /// In en, this message translates to:
  /// **'Recently opened'**
  String get recentlyOpened;

  /// No description provided for @boards.
  ///
  /// In en, this message translates to:
  /// **'Boards'**
  String get boards;

  /// No description provided for @boardNew.
  ///
  /// In en, this message translates to:
  /// **'New board'**
  String get boardNew;

  /// No description provided for @boardEmpty.
  ///
  /// In en, this message translates to:
  /// **'Empty'**
  String get boardEmpty;

  /// No description provided for @boardEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'This board is empty'**
  String get boardEmptyTitle;

  /// No description provided for @boardEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Open any find and tap the boards icon at the top.'**
  String get boardEmptyBody;

  /// No description provided for @boardGoneTitle.
  ///
  /// In en, this message translates to:
  /// **'This board is gone'**
  String get boardGoneTitle;

  /// No description provided for @boardGoneBody.
  ///
  /// In en, this message translates to:
  /// **'It was deleted, or it belongs to another account on this phone.'**
  String get boardGoneBody;

  /// No description provided for @boardDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete board'**
  String get boardDelete;

  /// No description provided for @boardDeleted.
  ///
  /// In en, this message translates to:
  /// **'Board deleted. Its finds are still saved'**
  String get boardDeleted;

  /// No description provided for @boardRename.
  ///
  /// In en, this message translates to:
  /// **'Rename board'**
  String get boardRename;

  /// No description provided for @boardName.
  ///
  /// In en, this message translates to:
  /// **'Board name'**
  String get boardName;

  /// No description provided for @boardCreate.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get boardCreate;

  /// No description provided for @boardAdd.
  ///
  /// In en, this message translates to:
  /// **'Boards and note'**
  String get boardAdd;

  /// No description provided for @boardsOnPhone.
  ///
  /// In en, this message translates to:
  /// **'Boards and notes stay on this phone.'**
  String get boardsOnPhone;

  /// No description provided for @boardSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'That didn’t save. Try again.'**
  String get boardSaveFailed;

  /// No description provided for @notePrivate.
  ///
  /// In en, this message translates to:
  /// **'A note only you can see'**
  String get notePrivate;

  /// No description provided for @noteAdd.
  ///
  /// In en, this message translates to:
  /// **'Add a note'**
  String get noteAdd;

  /// No description provided for @noteEdit.
  ///
  /// In en, this message translates to:
  /// **'Your note: {note}. Edit'**
  String noteEdit(String note);

  /// No description provided for @doneAction.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get doneAction;

  /// No description provided for @undoAction.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undoAction;

  /// No description provided for @youInterestsTitle.
  ///
  /// In en, this message translates to:
  /// **'What are you into?'**
  String get youInterestsTitle;

  /// No description provided for @youInterestsBody.
  ///
  /// In en, this message translates to:
  /// **'Tap what you like. It changes “For you” and Surprise Me, nothing else.'**
  String get youInterestsBody;

  /// No description provided for @youReading.
  ///
  /// In en, this message translates to:
  /// **'Reading'**
  String get youReading;

  /// No description provided for @youQuiet.
  ///
  /// In en, this message translates to:
  /// **'Quiet'**
  String get youQuiet;

  /// No description provided for @youPersonal.
  ///
  /// In en, this message translates to:
  /// **'Order “For you” for me'**
  String get youPersonal;

  /// No description provided for @youPersonalNote.
  ///
  /// In en, this message translates to:
  /// **'Happens on your phone and stays there'**
  String get youPersonalNote;

  /// No description provided for @youAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get youAccount;

  /// No description provided for @currencyName.
  ///
  /// In en, this message translates to:
  /// **'{code, select, SAR{Saudi riyal} AED{UAE dirham} QAR{Qatari riyal} OMR{Omani rial} BHD{Bahraini dinar} USD{US dollar} EUR{Euro} GBP{British pound} other{{code}}}'**
  String currencyName(String code);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
