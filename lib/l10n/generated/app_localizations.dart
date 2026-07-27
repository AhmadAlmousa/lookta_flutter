import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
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
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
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
  /// **'Home'**
  String get home;

  /// No description provided for @explore.
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get explore;

  /// No description provided for @likes.
  ///
  /// In en, this message translates to:
  /// **'Likes'**
  String get likes;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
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
  /// **'Search the edit, not the endless aisle'**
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

  /// No description provided for @guestLikesTitle.
  ///
  /// In en, this message translates to:
  /// **'Your quiet shortlist'**
  String get guestLikesTitle;

  /// No description provided for @guestLikesBody.
  ///
  /// In en, this message translates to:
  /// **'Save freely. Sign in later only if you want your list on every device.'**
  String get guestLikesBody;

  /// No description provided for @noLikesTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing tucked away yet'**
  String get noLikesTitle;

  /// No description provided for @noLikesBody.
  ///
  /// In en, this message translates to:
  /// **'Tap the bookmark on anything you want to revisit.'**
  String get noLikesBody;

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

  /// No description provided for @browseTitle.
  ///
  /// In en, this message translates to:
  /// **'Objects with a point of view'**
  String get browseTitle;

  /// No description provided for @browseBody.
  ///
  /// In en, this message translates to:
  /// **'Useful filters, human context, and room to think.'**
  String get browseBody;

  /// No description provided for @searchTitle.
  ///
  /// In en, this message translates to:
  /// **'Find something specific'**
  String get searchTitle;

  /// No description provided for @searchBody.
  ///
  /// In en, this message translates to:
  /// **'Search approved products, categories, collections, and creators.'**
  String get searchBody;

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

  /// No description provided for @comingInPhase.
  ///
  /// In en, this message translates to:
  /// **'This operational surface is wired into routing and arrives with its secured backend phase.'**
  String get comingInPhase;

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

  /// No description provided for @activeFilters.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 active filter} other{{count} active filters}}'**
  String activeFilters(int count);

  /// No description provided for @editFilters.
  ///
  /// In en, this message translates to:
  /// **'Edit filters'**
  String get editFilters;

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

  /// No description provided for @yourEdit.
  ///
  /// In en, this message translates to:
  /// **'YOUR EDIT'**
  String get yourEdit;

  /// No description provided for @accountLikesBody.
  ///
  /// In en, this message translates to:
  /// **'Saved products are synchronized with your account across devices.'**
  String get accountLikesBody;

  /// No description provided for @likesSyncFailed.
  ///
  /// In en, this message translates to:
  /// **'Your saved change could not be synchronized and was rolled back.'**
  String get likesSyncFailed;

  /// No description provided for @preferences.
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get preferences;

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

  /// No description provided for @savedProducts.
  ///
  /// In en, this message translates to:
  /// **'Saved products'**
  String get savedProducts;

  /// No description provided for @savedProductsUnavailableTitle.
  ///
  /// In en, this message translates to:
  /// **'These saves are no longer available'**
  String get savedProductsUnavailableTitle;

  /// No description provided for @savedProductsUnavailableBody.
  ///
  /// In en, this message translates to:
  /// **'They may have been unpublished since you saved them. Your saved list will stay in sync across signed-in devices.'**
  String get savedProductsUnavailableBody;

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

  /// No description provided for @removeImage.
  ///
  /// In en, this message translates to:
  /// **'Remove image'**
  String get removeImage;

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
