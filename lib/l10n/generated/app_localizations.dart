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

  /// No description provided for @dealActionUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Live AliExpress links are not available yet.'**
  String get dealActionUnavailable;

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
