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
  String get dealActionUnavailable =>
      'Live AliExpress links are not available yet.';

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
}
