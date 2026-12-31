// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'لُقطة';

  @override
  String get home => 'اكتشف';

  @override
  String get explore => 'تصفّح';

  @override
  String get likes => 'لقطاتي';

  @override
  String get profile => 'أنت';

  @override
  String get search => 'بحث';

  @override
  String get navigationMenu => 'التنقل الرئيسي';

  @override
  String get searchHint => 'ابحث في لقطة';

  @override
  String get heroEyebrow => 'مختارات لُقطة';

  @override
  String get heroTitle => 'أشياء تستحق أن تُلاحظ.';

  @override
  String get heroBody => 'اختيار أصغر وأهدأ لأشياء نافعة، منتقاة مع سياق واضح.';

  @override
  String get exploreEdit => 'استكشف المختارات';

  @override
  String get todayEdit => 'اختيارات اليوم';

  @override
  String get todayEditBody => 'أربع قطع لزاوية أكثر هدوءاً في المنزل.';

  @override
  String get viewAll => 'عرض الكل';

  @override
  String positiveFeedback(int value) {
    return 'تقييم إيجابي على AliExpress بنسبة $value٪';
  }

  @override
  String ordersThirtyDays(int value) {
    return '$value طلباً · 30 يوماً';
  }

  @override
  String marketplaceRatingWithReviews(String rating, String count) {
    return '$rating / 5 على AliExpress · $count تقييماً';
  }

  @override
  String marketplaceRatingOnly(String rating) {
    return '$rating / 5 على AliExpress';
  }

  @override
  String marketplaceReviewsOnly(String count) {
    return '$count تقييماً على AliExpress';
  }

  @override
  String curatorRating(String value) {
    return 'تقييم المنسّق: $value / 5';
  }

  @override
  String sarPrice(String value) {
    return '$value ر.س';
  }

  @override
  String currencyPrice(String value, String currency) {
    return '$value $currency';
  }

  @override
  String priceSemantics(String value) {
    return 'السعر: $value';
  }

  @override
  String get priceUnavailable => 'السعر الحالي غير متاح';

  @override
  String get saved => 'محفوظ';

  @override
  String get save => 'حفظ';

  @override
  String get profileGuestTitle => 'أبقِ لُقطة خفيفة';

  @override
  String get profileGuestBody =>
      'تصفّح واحفظ بلا حساب. سجّل الدخول عندما تحتاج المزامنة بين الأجهزة.';

  @override
  String get profileSignedInTitle => 'أنت مسجّل الدخول';

  @override
  String get signIn => 'تسجيل الدخول';

  @override
  String get signOut => 'تسجيل الخروج';

  @override
  String get createAccount => 'إنشاء حساب';

  @override
  String get language => 'اللغة';

  @override
  String get theme => 'المظهر';

  @override
  String get arabic => 'العربية';

  @override
  String get english => 'الإنجليزية';

  @override
  String get systemTheme => 'النظام';

  @override
  String get lightTheme => 'فاتح';

  @override
  String get darkTheme => 'داكن';

  @override
  String get buyOnAliExpress => 'عرض في AliExpress';

  @override
  String get affiliateDisclosure =>
      'قد تحصل لُقطة على عمولة عند الشراء، من دون تغيير السعر عليك.';

  @override
  String get editorNote => 'ملاحظة المحرر';

  @override
  String get whyItMadeTheEdit => 'لماذا اخترناه';

  @override
  String get marketSnapshot => 'لمحة السوق';

  @override
  String get shippingCalculated => 'نتحقق من الشحن قبل مغادرتك لُقطة.';

  @override
  String get productOverviewTab => 'نظرة عامة';

  @override
  String get productShippingTab => 'الشحن';

  @override
  String get productTrustTab => 'الموثوقية';

  @override
  String get searchEmpty => 'جرّب «مصباح» أو «صوت» أو «عطر» أو «سفر».';

  @override
  String get curatorStudio => 'استوديو التنسيق';

  @override
  String get adminConsole => 'لوحة الإدارة';

  @override
  String get shopperRole => 'التسوّق';

  @override
  String get exitAppTitle => 'الخروج من لُقطة؟';

  @override
  String get exitAppBody =>
      'أنت في بداية التطبيق، ولا توجد شاشة سابقة للعودة إليها.';

  @override
  String get exitAppConfirm => 'خروج';

  @override
  String get unavailableTitle => 'هذه الصفحة غير متاحة';

  @override
  String get unavailableBody =>
      'ربما نُقل العنصر أو لم يعد ضمن المختارات العامة.';

  @override
  String get backHome => 'العودة للرئيسية';

  @override
  String get newProduct => 'منتج جديد';

  @override
  String get sourceInputTitle => 'ابدأ من المصدر';

  @override
  String get sourceInputBody =>
      'ألصق رابط منتج من AliExpress أو شاركه. يتحقق خادم لُقطة من الرابط والمصدر قبل عرض البيانات.';

  @override
  String get aliExpressUrl => 'رابط AliExpress';

  @override
  String get aliUrlInvalid => 'أدخل رابط منتج HTTPS معتمداً من AliExpress.';

  @override
  String get fetchSource => 'جلب المصدر';

  @override
  String get sourceFetchFailed => 'تعذّر تحميل معاينة المصدر.';

  @override
  String get sourcePreview => 'معاينة المصدر';

  @override
  String get sourceTitleMissing => 'لم يُرجع المزود عنوان المصدر.';

  @override
  String sourceProductId(String value) {
    return 'معرّف المنتج في المصدر: $value';
  }

  @override
  String sourceMediaCount(int value) {
    return '$value وسائط مرشحة';
  }

  @override
  String get humanReviewRequired =>
      'بيانات المصدر نقطة بداية. يجب على المنسّق مراجعة الدقة قبل الإرسال.';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get contentLoading => 'جارٍ تحميل المحتوى';

  @override
  String get imageUnavailable => 'الصورة غير متاحة';

  @override
  String get existingContentAvailable => 'بقية محتوى الصفحة ما زال متاحاً.';

  @override
  String get catalogLoadFailed => 'تعذّر تحديث المختارات.';

  @override
  String get catalogEmptyTitle => 'لا توجد قطع في هذه المختارات بعد';

  @override
  String get catalogEmptyBody => 'عُد لاحقاً لاكتشاف إضافات المنسّقين الجديدة.';

  @override
  String get searchNoResultsTitle => 'لا توجد نتائج معتمدة';

  @override
  String get likesLoadFailed => 'تعذّر تحميل القطع المحفوظة.';

  @override
  String get productLoadFailed => 'تعذّر تحميل هذا المنتج.';

  @override
  String get browseEditAction => 'تصفّح المختارات';

  @override
  String get browseByMood => 'تصفّح حسب المزاج';

  @override
  String get browseByMoodBody =>
      'طريق سريع إلى المختارات؛ اختر الإحساس بدلاً من قسم لا ينتهي.';

  @override
  String get trendingNow => 'الرائج في لُقطة';

  @override
  String get trendingExplanation =>
      'الأكثر انتقالاً إلى الشراء الآن. يصف ذلك اهتمام النقرات الخارجية، لا إجمالي المبيعات ولا جودة المنتج.';

  @override
  String get trendingEmptyTitle => 'الاهتمام يتكوّن الآن';

  @override
  String get trendingEmptyBody =>
      'تمتلئ هذه المساحة عندما ينتقل المتسوّقون إلى الشراء.';

  @override
  String get promotionEyebrow => 'حملة تحريرية حالية';

  @override
  String get promotionTitle => 'صيف أكثر هدوءاً';

  @override
  String get promotionBody =>
      'مجموعة مشرقة وخفيفة تعرض إشارات الثقة والسعر المعتادة في لُقطة.';

  @override
  String get viewCampaign => 'عرض الحملة';

  @override
  String get categories => 'الفئات';

  @override
  String get category => 'فئة';

  @override
  String get collection => 'مجموعة';

  @override
  String get campaign => 'حملة';

  @override
  String get publicCurator => 'منسّق';

  @override
  String get all => 'الكل';

  @override
  String get categoriesEmptyTitle => 'لا توجد فئات عامة بعد';

  @override
  String get categoriesEmptyBody =>
      'تبقى المختارات متاحة بينما نجهّز دليل الفئات.';

  @override
  String productCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count منتج منشور',
      many: '$count منتجاً منشوراً',
      few: '$count منتجات منشورة',
      two: 'منتجان منشوران',
      one: 'منتج منشور واحد',
      zero: 'لا توجد منتجات منشورة',
    );
    return '$_temp0';
  }

  @override
  String tagFilter(String tag) {
    return 'الوسم: $tag';
  }

  @override
  String get filters => 'المرشحات';

  @override
  String get clearFilters => 'مسح المرشحات';

  @override
  String get applyFilters => 'تطبيق المرشحات';

  @override
  String get filterNoResultsBody =>
      'لا توجد قطع معتمدة تطابق هذا المرشح بعد. امسحه لعرض جميع المختارات.';

  @override
  String get recentSearches => 'عمليات البحث الأخيرة';

  @override
  String get clear => 'مسح';

  @override
  String get sort => 'الترتيب';

  @override
  String get sortTrending => 'الرائج';

  @override
  String get sortNewest => 'الأحدث';

  @override
  String get sortPriceLow => 'السعر: من الأقل إلى الأعلى';

  @override
  String get sortPriceHigh => 'السعر: من الأعلى إلى الأقل';

  @override
  String get sortCuratorRating => 'تقييم المنسّق';

  @override
  String get priceRange => 'نطاق السعر';

  @override
  String get minimumPrice => 'الحد الأدنى';

  @override
  String get maximumPrice => 'الحد الأعلى';

  @override
  String get minimumCuratorRating => 'الحد الأدنى لتقييم المنسّق';

  @override
  String get any => 'الكل';

  @override
  String get tag => 'وسم';

  @override
  String queryContext(String query) {
    return 'البحث «$query»';
  }

  @override
  String filterContext(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مرشحاً',
      few: '$count مرشحات',
      two: 'مرشحان',
      one: 'مرشح واحد',
    );
    return '$_temp0';
  }

  @override
  String noResultsFor(String context) {
    return 'لا توجد قطع معتمدة تطابق $context. احتفظنا بنص البحث والمرشحات.';
  }

  @override
  String resultCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count نتيجة',
      many: '$count نتيجة',
      few: '$count نتائج',
      two: 'نتيجتان',
      one: 'نتيجة واحدة',
      zero: 'لا توجد نتائج',
    );
    return '$_temp0';
  }

  @override
  String get moreResultsFailed => 'تعذّر تحميل نتائج إضافية.';

  @override
  String get loadMore => 'تحميل المزيد';

  @override
  String get categoryFilters => 'مرشحات الفئة';

  @override
  String get follow => 'متابعة';

  @override
  String get following => 'تتابعه';

  @override
  String get followSyncFailed => 'تعذّرت مزامنة المتابعة.';

  @override
  String get editorialEmptyTitle => 'لا يوجد محتوى منشور هنا بعد';

  @override
  String get categoryEmptyBody =>
      'هذه الفئة متاحة، لكن لا توجد فيها منتجات منشورة بعد.';

  @override
  String get collectionEmptyBody => 'لا تضم هذه المجموعة منتجات منشورة حالياً.';

  @override
  String get campaignEmptyBody => 'لا تضم هذه الحملة منتجات منشورة ونشطة.';

  @override
  String get curatorEmptyBody => 'لا توجد اختيارات منشورة لهذا المنسّق بعد.';

  @override
  String get campaignUnavailableBody =>
      'ربما لم تبدأ الحملة، أو انتهت، أو لم تعد عامة.';

  @override
  String get likesSyncFailed =>
      'تعذّرت مزامنة التغيير، فأعدنا حالة الحفظ السابقة.';

  @override
  String get shippingCountry => 'الشحن إلى';

  @override
  String get displayCurrency => 'عملة العرض';

  @override
  String get countrySA => 'المملكة العربية السعودية';

  @override
  String get countryAE => 'الإمارات العربية المتحدة';

  @override
  String get countryUS => 'الولايات المتحدة';

  @override
  String get countryGB => 'المملكة المتحدة';

  @override
  String get roleShopper => 'متسوّق';

  @override
  String get roleCurator => 'منسّق';

  @override
  String get roleAdministrator => 'مسؤول';

  @override
  String get breadcrumbHome => 'الرئيسية';

  @override
  String galleryPosition(int index, int total) {
    return 'صورة $index من $total';
  }

  @override
  String get galleryInspect => 'عرض الصورة بملء الشاشة';

  @override
  String get galleryClose => 'إغلاق الصورة';

  @override
  String get galleryPrevious => 'الصورة السابقة';

  @override
  String get galleryNext => 'الصورة التالية';

  @override
  String get externalVideo => 'شاهد على AliExpress';

  @override
  String get externalVideoNote =>
      'يعمل هذا الفيديو على AliExpress وليس داخل لقطة.';

  @override
  String soldBy(String shop) {
    return 'يبيعه $shop';
  }

  @override
  String get priceDropTitle => 'أقل من وقت اختيارنا له';

  @override
  String priceDropDetail(String previous, String current) {
    return 'كان $previous، والآن $current.';
  }

  @override
  String get highlights => 'أبرز الاستخدامات';

  @override
  String get prosTitle => 'ما يميزه';

  @override
  String get consTitle => 'ما يجدر معرفته';

  @override
  String get consAbsent => 'لم يسجّل المنسّق أي ملاحظات سلبية.';

  @override
  String get optionsTitle => 'الخيارات';

  @override
  String get optionsNote => 'قد يتغير التوفر والسعر حسب وجهة الشحن.';

  @override
  String get optionUnavailable => 'غير متوفر';

  @override
  String get specificationsTitle => 'المواصفات';

  @override
  String get specificationYes => 'نعم';

  @override
  String get specificationNo => 'لا';

  @override
  String get relatedTitle => 'المزيد من هذا الاختيار';

  @override
  String get relatedEmpty => 'لا يوجد غيره في هذا التصنيف بعد.';

  @override
  String get deliveryTitle => 'التوصيل';

  @override
  String deliveryChecking(String country) {
    return 'جارٍ التحقق من التوصيل إلى $country…';
  }

  @override
  String deliveryEstimate(int minimum, int maximum) {
    return '$minimum–$maximum يومًا';
  }

  @override
  String deliveryEstimateSingle(int days) {
    return 'نحو $days يومًا';
  }

  @override
  String get deliveryFreeShipping => 'شحن مجاني';

  @override
  String shippingCostBadge(String value, String currency) {
    return 'شحن ‎+$value $currency';
  }

  @override
  String deliveryUnavailable(String country) {
    return 'تعذّر التحقق من التوصيل إلى $country الآن.';
  }

  @override
  String deliveryNotStocked(String country) {
    return 'لا يُشحن هذا المنتج إلى $country.';
  }

  @override
  String observedAt(String time) {
    return 'تم التحقق $time';
  }

  @override
  String get offersTitle => 'العروض الحالية';

  @override
  String offersNone(String country) {
    return 'لا توجد عروض حالية لـ $country.';
  }

  @override
  String offersCountryUnsupported(String country) {
    return 'لا ينشر AliExpress عروضًا لـ $country.';
  }

  @override
  String offerCode(String code) {
    return 'الرمز $code';
  }

  @override
  String offerMinimumSpend(String amount) {
    return 'حد أدنى للشراء $amount';
  }

  @override
  String offerEnds(String date) {
    return 'ينتهي $date';
  }

  @override
  String get outboundFailed => 'تعذّر فتح AliExpress. حاول مرة أخرى.';

  @override
  String get outboundOpening => 'جارٍ فتح AliExpress…';

  @override
  String get curatorSectionTitle => 'من اختيار';

  @override
  String get viewCuratorProfile => 'عرض الملف';

  @override
  String get marketUnavailableTitle => 'التفاصيل الحية غير متاحة';

  @override
  String get shareProductFailed => 'المشاركة غير متاحة الآن.';

  @override
  String get accessCheckingTitle => 'جارٍ التحقق من صلاحيتك…';

  @override
  String get accessSignInRequiredTitle => 'سجّل الدخول للمتابعة';

  @override
  String get accessSignInRequiredBody =>
      'هذا القسم مخصص للمساهمين المسجّلين في لقطة.';

  @override
  String get accessForbiddenTitle => 'لا تملك صلاحية الوصول';

  @override
  String get accessForbiddenBody =>
      'حسابك لا يملك صلاحية الوصول إلى هذا القسم.';

  @override
  String get accessDisabledTitle => 'الحساب معطّل';

  @override
  String get accessDisabledBody =>
      'تم تعطيل هذا الحساب. تواصل مع الدعم إذا كنت ترى أن هذا خطأ.';

  @override
  String get accessCheckFailed => 'تعذّر التأكد من صلاحيتك.';

  @override
  String get displayNameLabel => 'الاسم الظاهر';

  @override
  String get displayNameRequired => 'أدخل اسمًا ظاهرًا.';

  @override
  String get emailLabel => 'البريد الإلكتروني';

  @override
  String get emailInvalid => 'أدخل بريدًا إلكترونيًا صحيحًا.';

  @override
  String get passwordLabel => 'كلمة المرور';

  @override
  String get passwordTooShort => 'استخدم ٦ أحرف على الأقل.';

  @override
  String get signInBody => 'عد إلى منتجاتك المحفوظة والمنسّقين والتنبيهات.';

  @override
  String get registerBody =>
      'أنشئ حسابًا لحفظ المنتجات عبر أجهزتك ولتلقّي تحديثات هادئة.';

  @override
  String get forgotPasswordTitle => 'إعادة تعيين كلمة المرور';

  @override
  String get forgotPasswordBody =>
      'أدخل بريدك الإلكتروني. تبقى الاستجابة خاصة في الحالتين.';

  @override
  String get forgotPasswordAction => 'أرسل رابط إعادة التعيين';

  @override
  String get forgotPasswordLink => 'نسيت كلمة المرور؟';

  @override
  String get recoverySent =>
      'إن كان الحساب موجودًا، فرابط الاستعادة في طريقه إليك.';

  @override
  String get checkYourEmailTitle => 'تحقق من بريدك';

  @override
  String get checkYourEmailBody =>
      'أكّد عنوانك عبر الرابط الذي أرسلناه، ثم سجّل الدخول.';

  @override
  String get authErrorUnauthorized =>
      'البريد الإلكتروني وكلمة المرور لا يطابقان أي حساب.';

  @override
  String get authErrorValidation => 'يرجى مراجعة البيانات التي أدخلتها.';

  @override
  String get authErrorNetwork => 'تعذّر الوصول إلى لقطة. تحقق من اتصالك.';

  @override
  String get authErrorUnknown => 'حدث خطأ ما. حاول مرة أخرى.';

  @override
  String get setPasswordTitle => 'تعيين كلمة مرور جديدة';

  @override
  String get setPasswordRestoring => 'جارٍ استعادة جلسة الاسترداد…';

  @override
  String get setPasswordNew => 'كلمة المرور الجديدة';

  @override
  String get setPasswordConfirm => 'تأكيد كلمة المرور';

  @override
  String get setPasswordMismatch => 'يجب أن تتطابق كلمتا المرور.';

  @override
  String get setPasswordAction => 'تحديث كلمة المرور';

  @override
  String get setPasswordInvalidTitle => 'هذا الرابط لم يعد صالحًا';

  @override
  String get setPasswordInvalidBody =>
      'روابط الاسترداد تنتهي صلاحيتها. اطلب رابطًا جديدًا للمتابعة.';

  @override
  String get setPasswordRequestNew => 'اطلب رابطًا جديدًا';

  @override
  String get setPasswordSuccessTitle => 'تم تحديث كلمة المرور';

  @override
  String get setPasswordSuccessBody =>
      'يمكنك متابعة استخدام لقطة بكلمة المرور الجديدة.';

  @override
  String get continueAction => 'متابعة';

  @override
  String get countryQA => 'قطر';

  @override
  String get countryOM => 'عُمان';

  @override
  String get countryBH => 'البحرين';

  @override
  String get countryKW => 'الكويت';

  @override
  String get accountTools => 'أدوات الحساب';

  @override
  String get workspaces => 'مساحات العمل';

  @override
  String get notifications => 'الإشعارات';

  @override
  String get notificationsEmptyTitle => 'لا يوجد ما تقرأه بعد';

  @override
  String get notificationsEmptyBody =>
      'تصلك هنا تحديثات المنتجات وعمليات البحث المحفوظة وقوائم المتابعة.';

  @override
  String get notificationsLoadFailed => 'تعذّر تحميل الإشعارات.';

  @override
  String get notificationDestinationGone => 'لم تعد هذه الوجهة متاحة.';

  @override
  String unreadNotifications(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count إشعار غير مقروء',
      many: '$count إشعارًا غير مقروء',
      few: '$count إشعارات غير مقروءة',
      two: 'إشعاران غير مقروءين',
      one: 'إشعار واحد غير مقروء',
      zero: 'لا إشعارات غير مقروءة',
    );
    return '$_temp0';
  }

  @override
  String get deviceNotifications => 'إشعارات الجهاز';

  @override
  String get deviceNotificationsBody =>
      'استقبل تنبيهات البحث المحفوظ وقوائم المتابعة على هذا الجهاز.';

  @override
  String get deviceNotificationsDenied => 'رفض هذا الجهاز إذن الإشعارات.';

  @override
  String get monitoringSignInTitle => 'سجّل الدخول لمتابعة المنتجات';

  @override
  String get monitoringSignInBody =>
      'عمليات البحث المحفوظة وقوائم المتابعة والإشعارات مرتبطة بالحساب، لذا ترافقك بين الأجهزة.';

  @override
  String get savedSearches => 'عمليات البحث المحفوظة';

  @override
  String get savedSearchesEmptyTitle => 'لا عمليات بحث محفوظة';

  @override
  String get savedSearchesEmptyBody =>
      'احفظ بحثًا من شاشة البحث وستراقبه لقطة بحثًا عن منتجات جديدة.';

  @override
  String get savedSearchesLoadFailed => 'تعذّر تحميل عمليات البحث المحفوظة.';

  @override
  String get saveThisSearch => 'احفظ هذا البحث';

  @override
  String get savedSearchNameLabel => 'اسم البحث';

  @override
  String get savedSearchNameRequired => 'أعطِ البحث اسمًا.';

  @override
  String get savedSearchAllProducts => 'كل المنتجات';

  @override
  String get savedSearchSaved => 'تم حفظ البحث.';

  @override
  String savedSearchDigest(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: 'يُراجَع كل $hours ساعة',
      few: 'يُراجَع كل $hours ساعات',
      two: 'يُراجَع كل ساعتين',
      one: 'يُراجَع كل ساعة',
    );
    return '$_temp0';
  }

  @override
  String get savedSearchDeleteConfirm =>
      'هل تحذف هذا البحث المحفوظ؟ سيُحذف معه سجلّ التنبيهات.';

  @override
  String get watchlists => 'قوائم المتابعة';

  @override
  String get watchlistsEmptyTitle => 'لا قوائم متابعة';

  @override
  String get watchlistsEmptyBody =>
      'أنشئ قائمة ثم تابع المنتجات والفئات لرصد تغيّر السعر والعروض والتوفر.';

  @override
  String get watchlistsLoadFailed => 'تعذّر تحميل قوائم المتابعة.';

  @override
  String get watchlistNameLabel => 'اسم القائمة';

  @override
  String get watchlistNameRequired => 'أعطِ القائمة اسمًا.';

  @override
  String get createWatchlist => 'أنشئ القائمة';

  @override
  String get watchlistNeverChecked =>
      'لم تُجرَ المراجعة الساعية لهذه القائمة بعد.';

  @override
  String get watchlistItemsEmpty => 'لا شيء تحت المتابعة في هذه القائمة بعد.';

  @override
  String get watchlistAddCategory => 'تابع فئة';

  @override
  String get watchlistDeleteConfirm =>
      'هل تحذف هذه القائمة؟ ستُحذف معها العناصر المتابَعة وسجلّ التنبيهات.';

  @override
  String get watchlistAlerts => 'التغيّرات الأخيرة';

  @override
  String get watchlistAlertsEmpty => 'لم يُرصد أي تغيّر بعد.';

  @override
  String get watchProduct => 'تابع';

  @override
  String get watchingProduct => 'تتابعه';

  @override
  String watchProductAdded(String list) {
    return 'أُضيف إلى $list.';
  }

  @override
  String get watchDefaultListName => 'منتجات متابَعة';

  @override
  String get changeKeyPrice => 'تغيّر في السعر';

  @override
  String get changeKeyPromotion => 'تغيّر في العرض';

  @override
  String get changeKeyAvailability => 'تغيّر في التوفر';

  @override
  String get changeKeyNewProduct => 'منتج جديد في فئة متابَعة';

  @override
  String get pauseAction => 'إيقاف مؤقت';

  @override
  String get resumeAction => 'استئناف';

  @override
  String get pausedStatus => 'موقوفة مؤقتًا';

  @override
  String get activeStatus => 'نشطة';

  @override
  String get relativeJustNow => 'الآن';

  @override
  String relativeMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'قبل $count دقيقة',
      few: 'قبل $count دقائق',
      two: 'قبل دقيقتين',
      one: 'قبل دقيقة',
    );
    return '$_temp0';
  }

  @override
  String relativeHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'قبل $count ساعة',
      few: 'قبل $count ساعات',
      two: 'قبل ساعتين',
      one: 'قبل ساعة',
    );
    return '$_temp0';
  }

  @override
  String get engagementActionFailed => 'تعذّر حفظ هذا التغيير. حاول مرة أخرى.';

  @override
  String get curatorWorkloadTitle => 'عبء عملك التحريري';

  @override
  String get curatorWorkloadBody =>
      'منتجاتك أنت فقط. القرار في النشر يعود إلى المشرفين.';

  @override
  String get curatorWorkloadFailed => 'تعذّر تحميل عبء عملك.';

  @override
  String get statusDraft => 'مسودات';

  @override
  String get statusPending => 'بانتظار المراجعة';

  @override
  String get statusApproved => 'منشور';

  @override
  String get statusRejected => 'أُعيد إليك';

  @override
  String get statusUnpublished => 'غير منشور';

  @override
  String get statusUnknown => 'أخرى';

  @override
  String get statusAll => 'الكل';

  @override
  String get myProducts => 'منتجاتي';

  @override
  String get myProductsEmptyTitle => 'لا توجد منتجات بعد';

  @override
  String get myProductsEmptyBody =>
      'ابدأ من رابط AliExpress. تتحقق لُقطة من المصدر قبل أن تكتب أي شيء.';

  @override
  String get myProductsNoMatch => 'لا منتجات تطابق هذا التصفية.';

  @override
  String get myProductsLoadFailed => 'تعذّر تحميل منتجاتك.';

  @override
  String get myProductsSearch => 'ابحث في منتجاتك';

  @override
  String productRevision(int value) {
    return 'المراجعة $value';
  }

  @override
  String get administratorFeedback => 'ملاحظات المشرف';

  @override
  String get openEditor => 'افتح المحرّر';

  @override
  String get viewPublicPage => 'اعرض الصفحة العامة';

  @override
  String get awaitingReviewNote =>
      'أُرسل للمراجعة. لا يُعاد فتح التحرير إلا إذا أعاده مشرف إليك.';

  @override
  String get editProduct => 'تحرير المنتج';

  @override
  String get editProductLoadFailed => 'تعذّر فتح هذا المنتج.';

  @override
  String get sourceEvidence => 'أدلة المصدر';

  @override
  String get sourceEvidenceBody =>
      'تبقى بيانات المزوّد كما وردت تماماً. التحرير لا يستبدلها أبداً.';

  @override
  String get revisionHistory => 'سجل النسخ';

  @override
  String get revisionHistoryBody =>
      'يُسجَّل كل حفظ وإرسال هنا. لا توجد ميزة استعادة بعد.';

  @override
  String get noRevisions => 'لا توجد مراجعات مسجَّلة بعد.';

  @override
  String get campaignsTitle => 'الحملات';

  @override
  String get campaignsBody =>
      'اجمع منتجات مُعتمدة بالفعل خلف جدول زمني. الحملة مستقلة عن مسار المسودة.';

  @override
  String get campaignsEmptyTitle => 'لا توجد حملات بعد';

  @override
  String get campaignsEmptyBody =>
      'أنشئ حملة لجدولة مجموعة من المنتجات المعتمدة معاً.';

  @override
  String get campaignsLoadFailed => 'تعذّر تحميل حملاتك.';

  @override
  String get newCampaign => 'حملة جديدة';

  @override
  String get campaignTitleLabel => 'العنوان';

  @override
  String get campaignDescriptionLabel => 'الوصف';

  @override
  String get campaignLoadFailed => 'تعذّر فتح هذه الحملة.';

  @override
  String get campaignLockedTitle => 'لم تعد مسودة';

  @override
  String get campaignLockedBody =>
      'لا يمكن تعديل عنوان هذه الحملة أو وصفها أو منتجاتها هنا بعد الآن.';

  @override
  String get campaignStartsAtLabel => 'تبدأ';

  @override
  String get campaignEndsAtLabel => 'تنتهي';

  @override
  String get campaignSaved => 'تم حفظ الحملة.';

  @override
  String get campaignStatusUpdated => 'تم تحديث الحملة.';

  @override
  String get campaignScheduleRequiresDates =>
      'يلزم تاريخا بداية ونهاية قبل الجدولة.';

  @override
  String get scheduleCampaign => 'جدولة';

  @override
  String get cancelCampaignSchedule => 'إعادة إلى المسودة';

  @override
  String get endCampaignEarly => 'إنهاء الحملة';

  @override
  String get campaignItemsTitle => 'المنتجات في هذه الحملة';

  @override
  String get campaignItemsEmpty => 'لم تُضف منتجات بعد.';

  @override
  String get curatorPerformanceTitle => 'أداء الإحالة';

  @override
  String get curatorPerformanceWindow => 'نموذج ٣٠ يوماً';

  @override
  String get curatorPerformanceBody =>
      'النقرات مقاسة فعلياً، أما ما عداها فمُقدَّر من الطلبات التي أبلغت عنها علي إكسبريس، ويبقى تقديراً حتى تتم تسويته.';

  @override
  String get curatorPerformanceEmptyTitle => 'لا توجد أرقام بعد';

  @override
  String get curatorPerformanceEmptyBody =>
      'تظهر الأرباح هنا بعد جلب الطلبات القادم.';

  @override
  String get curatorPerformancePending => 'بانتظار الطلبات';

  @override
  String get curatorPerformanceCategories => 'أقوى التصنيفات حسب النقرات';

  @override
  String get statAttributedOrders => 'الطلبات المنسوبة';

  @override
  String get statConversionRate => 'معدل التحويل';

  @override
  String get statAttributedValue => 'القيمة المنسوبة (مُقدَّرة)';

  @override
  String get statEstimatedCommission => 'العمولة المقدَّرة';

  @override
  String get statSettledCommission => 'العمولة المسوّاة';

  @override
  String categoryClicks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count نقرة',
      many: '$count نقرة',
      few: '$count نقرات',
      two: 'نقرتان',
      one: 'نقرة واحدة',
      zero: 'لا نقرات',
    );
    return '$_temp0';
  }

  @override
  String get campaignPerformanceTitle => 'أداء الحملة';

  @override
  String get campaignPerformanceAttribution =>
      'تُنسب الطلبات إلى آخر نقرة على الحملة للمنتج نفسه خلال ٣٠ يوماً.';

  @override
  String get campaignPerformanceEmptyBody =>
      'تظهر أرباح الحملة هنا بعد جلب الطلبات القادم.';

  @override
  String get campaignAddProduct => 'إضافة منتج';

  @override
  String get campaignRemoveProduct => 'إزالة';

  @override
  String get campaignNoEligibleProducts =>
      'لا مزيد من المنتجات المعتمدة لإضافتها.';

  @override
  String get campaignStatusDraft => 'مسودة';

  @override
  String get campaignStatusScheduled => 'مجدولة';

  @override
  String get campaignStatusPublished => 'مباشرة';

  @override
  String get campaignStatusArchived => 'مؤرشفة';

  @override
  String get heroImage => 'الصورة الرئيسية';

  @override
  String get noSourceImages => 'لا توجد صور محفوظة لهذا المنتج بعد.';

  @override
  String get imageFullFrame => 'الإطار الكامل';

  @override
  String get imageCropped => 'مقصوصة';

  @override
  String get cropImage => 'قص الصورة';

  @override
  String get productImages => 'الصور';

  @override
  String get productImagesBody =>
      'رتّب المعرض، واختر الصورة الرئيسية، وأضف صورك الخاصة. لا يُطبَّق أي تغيير قبل حفظ المسودة.';

  @override
  String get productImagesReadOnlyBody =>
      'المعرض كما هو الآن. لا يمكن تعديله إلا بينما المنتج مسودة.';

  @override
  String imagePosition(int position, int total) {
    return 'الصورة $position من $total';
  }

  @override
  String get makeHeroImage => 'اجعلها الصورة الرئيسية';

  @override
  String get dragImagesToReorder =>
      'اسحب الصورة من المقبض لإعادة ترتيب المعرض.';

  @override
  String get dragImageHandle => 'اسحب لإعادة الترتيب';

  @override
  String get moveImageEarlier => 'تقديم';

  @override
  String get moveImageLater => 'تأخير';

  @override
  String get hideImage => 'إخفاء الصورة';

  @override
  String get showImage => 'إظهار الصورة';

  @override
  String get hiddenImageLabel => 'مخفية';

  @override
  String get productVariantsBody =>
      'تأتي الخيارات من صفحة المزوّد، فلا يمكن كتابتها هنا. رتّبها بالترتيب الذي يقرأه به المتسوّق، أو أزل ما لا يخصّ هذا المنتج. لا يُطبَّق أي تغيير قبل حفظ المسودة.';

  @override
  String get productVariantsReadOnlyBody =>
      'الخيارات كما هي الآن. لا يمكن تعديلها إلا بينما المنتج مسودة.';

  @override
  String get refreshVariants => 'إعادة قراءة الخيارات من المصدر';

  @override
  String get refreshVariantsHelp =>
      'يجلب الخيارات التي يعرضها علي إكسبرس الآن، بأسعارها وصور كل خيار. لا يمس النصوص التي كتبتها.';

  @override
  String variantsRefreshed(int added, int removed, int withImage) {
    String _temp0 = intl.Intl.pluralLogic(
      added,
      locale: localeName,
      other: 'أُضيف $added خيارًا.',
      few: 'أُضيفت $added خيارات.',
      two: 'أُضيف خياران.',
      one: 'أُضيف خيار واحد.',
      zero: 'لا خيارات جديدة.',
    );
    String _temp1 = intl.Intl.pluralLogic(
      removed,
      locale: localeName,
      other: '$removed خيارًا لم يعد يُباع.',
      few: '$removed خيارات لم تعد تُباع.',
      two: 'خياران لم يعودا يُباعان.',
      one: 'خيار واحد لم يعد يُباع.',
      zero: '',
    );
    String _temp2 = intl.Intl.pluralLogic(
      withImage,
      locale: localeName,
      other: 'صار لـ $withImage خيارًا صور خاصة بها.',
      few: 'صار لـ $withImage خيارات صور خاصة بها.',
      two: 'صار لخيارين صورتان خاصتان بهما.',
      one: 'صار لخيار واحد صورة خاصة به.',
      zero: 'لا ينشر البائع صورة لأي خيار.',
    );
    return '$_temp0 $_temp1 $_temp2';
  }

  @override
  String get variantsUnchanged => 'يعرض المصدر الخيارات نفسها التي كانت لديه.';

  @override
  String get noProductVariants => 'لم يُدرج المزوّد أي خيارات لهذا المنتج.';

  @override
  String variantPosition(int position, int total) {
    return 'الخيار $position من $total';
  }

  @override
  String get moveVariantEarlier => 'تقديم الخيار';

  @override
  String get moveVariantLater => 'تأخير الخيار';

  @override
  String get removeVariant => 'إزالة الخيار';

  @override
  String get blockerHeroImage =>
      'أضف صورة واحدة على الأقل؛ تصبح الأولى هي الرئيسية.';

  @override
  String get editorialContent => 'المحتوى التحريري';

  @override
  String get titleArLabel => 'العنوان (بالعربية)';

  @override
  String get titleArRequired => 'العنوان العربي مطلوب.';

  @override
  String get descriptionArLabel => 'الوصف (بالعربية)';

  @override
  String get editorialReasonArLabel => 'لماذا دخل المختارات (بالعربية)';

  @override
  String get prosLabel => 'نقاط القوة، سطر لكل نقطة';

  @override
  String get consLabel => 'التحفّظات، سطر لكل نقطة';

  @override
  String get useCasesLabel => 'حالات الاستخدام، سطر لكل حالة';

  @override
  String curatorRatingFieldLabel(String value) {
    return 'تقييم المنسّق: $value / 5';
  }

  @override
  String get curatorRatingHelp =>
      'تقييم داخلي من لُقطة من 0 إلى 5، ولا يُعرض أبداً كمراجعة من المتسوّقين.';

  @override
  String get saveDraftAction => 'احفظ المسودة';

  @override
  String get draftSaved => 'حُفظت المسودة.';

  @override
  String get submitForReview => 'أرسل للمراجعة';

  @override
  String get submittedForReview => 'أُرسل للمراجعة.';

  @override
  String get submissionBlockedTitle => 'غير جاهز للإرسال';

  @override
  String get blockerDescription => 'أضف وصفاً بالعربية.';

  @override
  String get blockerEditorialReason => 'أضف المبرّر التحريري بالعربية.';

  @override
  String get blockerSpecifications => 'أجب عن كل مواصفة مطلوبة.';

  @override
  String get specifications => 'المواصفات';

  @override
  String get noTemplateFields =>
      'لا يوجد قالب مواصفات لهذه الفئة بعد، فلا شيء لتعبئته.';

  @override
  String get requiredField => 'مطلوب';

  @override
  String get numberFieldInvalid => 'أدخل رقمًا.';

  @override
  String get unsupportedFieldType =>
      'هذا الإصدار لا يستطيع تحرير هذا النوع من الحقول بعد.';

  @override
  String get answerYes => 'نعم';

  @override
  String get answerNo => 'لا';

  @override
  String get editorLockedTitle => 'هذا المنتج مقفل';

  @override
  String get editorLockedBody =>
      'لا يمكن تحرير سوى مسودة أو منتج أعاده مشرف إليك.';

  @override
  String get curatorConflict =>
      'تغيّر هذا المنتج في مكان آخر. أعد تحميله قبل الحفظ مجدداً.';

  @override
  String get curatorForbidden => 'رفض الخادم هذا التغيير لحسابك.';

  @override
  String get curatorValidation => 'رفض الخادم هذه القيم.';

  @override
  String get curatorDuplicate =>
      'يوجد عنصر آخر بالعنوان نفسه. اختر عنوانًا مختلفًا وحاول مجددًا.';

  @override
  String get curatorInUse =>
      'ما زال هذا مستخدَمًا في مكان آخر، لذا لا يمكن حذفه الآن.';

  @override
  String get curatorNotFound => 'لم يعد هذا المنتج موجوداً.';

  @override
  String get curatorUnavailable => 'تعذّر إتمام التغيير.';

  @override
  String get reloadAction => 'أعد التحميل';

  @override
  String get draftCategoryLabel => 'التصنيف';

  @override
  String get draftCategoryRequired => 'اختر تصنيفاً لهذه المسودة.';

  @override
  String get reclassifyHelp =>
      'التصنيف هو ما يحدد قالب المواصفات الذي يجيب عنه هذا المنتج.';

  @override
  String get reclassifyTitle => 'نقل إلى تصنيف آخر؟';

  @override
  String get reclassifyBody =>
      'تُحفظ التغييرات غير المحفوظة أولاً. تُمسح المواصفات المسجَّلة وفق قالب هذا التصنيف ويحل محلها قالب التصنيف الجديد. ويبقى كل ما عدا ذلك: النصوص والصور والخيارات والسجل.';

  @override
  String get reclassifyConfirm => 'نقل المنتج';

  @override
  String get productReclassified =>
      'نُقل المنتج. راجع المواصفات التي يطلبها التصنيف الجديد.';

  @override
  String get templateChangedOnSave =>
      'تم الحفظ. صار لهذا التصنيف قالب مواصفات — املأ ما يطلبه ثم أرسل المنتج.';

  @override
  String get createDraftAction => 'أنشئ المسودة';

  @override
  String get draftCreated => 'أُنشئت المسودة. تابع في المحرّر.';

  @override
  String get openExistingDraft => 'افتح المسودة الموجودة';

  @override
  String get draftSourceTitleFallback => 'منتج مصدر بلا عنوان';

  @override
  String draftSlugPreview(String value) {
    return 'المعرّف العام: $value';
  }

  @override
  String get productTags => 'الوسوم';

  @override
  String get productTagsBody =>
      'الوسوم هي مرشّحات الاكتشاف المشتركة في الكتالوج. اختر ما يبحث عنه المتسوّق؛ وإنشاء وسم جديد من صلاحية المشرف وحده.';

  @override
  String get newTagLabel => 'وسم جديد';

  @override
  String get newTagHelp => 'يُضاف إلى مفردات الكتالوج لكل المنسّقين.';

  @override
  String get addTagAction => 'إضافة وسم';

  @override
  String get tagCreated => 'أُضيف الوسم إلى الكتالوج.';

  @override
  String get noTagsAvailable => 'لا توجد وسوم بعد، فلا شيء لإسناده.';

  @override
  String get otherLanguages => 'لغات أخرى';

  @override
  String get otherLanguagesBody =>
      'العربية مكتوبة أعلاه وتبقى نصّ المنتج الأساسي. تحتاج كل لغة إلى عنوان كي تُنشر؛ اترك العنوان فارغاً فلا تُنشر تلك اللغة.';

  @override
  String translationFor(String language) {
    return 'النص بلغة $language';
  }

  @override
  String get titleLabel => 'العنوان';

  @override
  String get descriptionLabel => 'الوصف';

  @override
  String get editorialReasonLabel => 'سبب الاختيار';

  @override
  String get discoverProducts => 'اكتشف منتجات';

  @override
  String get discoverBody =>
      'ابحث في علي إكسبريس عن مرشّحين يمكن شحنهم إلى سوقك، مرتّبين حسب العمولة التي يدفعونها.';

  @override
  String get discoverFeedsUnavailable =>
      'خلاصتا المنتجات الرائجة والعروض غير متاحتين لمفتاح التطبيق هذا، لذا يبحث الاكتشاف في كتالوج المنتجات فقط.';

  @override
  String get discoverKeywords => 'كلمات البحث';

  @override
  String get discoverSearchAction => 'ابحث';

  @override
  String get minimumOrders => 'أدنى عدد طلبات · ٣٠ يوماً';

  @override
  String get minimumCommission => 'أدنى عمولة ٪';

  @override
  String get minimumDiscount => 'أدنى خصم ٪';

  @override
  String get includeZeroCommission => 'أدرج المنتجات التي لا تدفع عمولة';

  @override
  String get discoverEmptyTitle => 'لا مرشّحين مطابقين';

  @override
  String get discoverEmptyBody =>
      'وسّع كلمات البحث أو اخفض أحد الحدود. يُرتَّب هذا الصفحة من نتائج المزوّد فقط.';

  @override
  String get discoverFailed => 'تعذّر إتمام الاكتشاف.';

  @override
  String commissionPercent(String value) {
    return 'عمولة $value٪';
  }

  @override
  String hotProductCommission(String value) {
    return 'عمولة المنتج الرائج $value٪';
  }

  @override
  String discountPercent(String value) {
    return 'خصم $value٪';
  }

  @override
  String currencySubstituted(String requested, String used) {
    return 'لا يستطيع علي إكسبريس التسعير بـ$requested، لذا هذه الأسعار بـ$used.';
  }

  @override
  String selectedForImport(int count, int maximum) {
    return '$count من $maximum محدّد';
  }

  @override
  String get importSelected => 'استورد المحدّد';

  @override
  String get alreadyInCatalogue => 'موجود في الكتالوج';

  @override
  String importProgress(int done, int total) {
    return 'جارٍ الاستيراد $done من $total';
  }

  @override
  String importTotals(int imported, int skipped, int failed) {
    return 'استُورد $imported · تُخطّي $skipped · أخفق $failed';
  }

  @override
  String get previousPage => 'الصفحة السابقة';

  @override
  String get nextPage => 'الصفحة التالية';

  @override
  String pageNumber(int value) {
    return 'صفحة $value';
  }

  @override
  String get cancel => 'إلغاء';

  @override
  String get accountSettings => 'إعدادات الحساب';

  @override
  String get displayNameTitle => 'اسمك';

  @override
  String get displayNameBody => 'الاسم الذي يراه الآخرون في لُقطة.';

  @override
  String get displayNameSaved => 'حُفظ الاسم.';

  @override
  String get changePasswordTitle => 'كلمة المرور';

  @override
  String get changePasswordBody =>
      'كلمة المرور الحالية مطلوبة، حتى لا يقفل هاتف مُستعار حسابك دونك.';

  @override
  String get currentPasswordLabel => 'كلمة المرور الحالية';

  @override
  String get newPasswordLabel => 'كلمة المرور الجديدة';

  @override
  String get changePasswordAction => 'تغيير كلمة المرور';

  @override
  String get passwordChanged => 'تم تغيير كلمة المرور.';

  @override
  String get closeAccountTitle => 'إغلاق الحساب';

  @override
  String get closeAccountBody =>
      'تُحذف منتجاتك المحفوظة وعمليات البحث والتنبيهات. ويبقى ما نسّقته في الكتالوج ويُسلَّم إلى منسّق آخر.';

  @override
  String get closeAccountAction => 'إغلاق الحساب';

  @override
  String get closeAccountConfirmTitle => 'إغلاق حسابك؟';

  @override
  String get closeAccountConfirmBody =>
      'سيتم تسجيل خروجك، ولا يمكن التراجع عن هذا.';

  @override
  String get closeAccountDeleted => 'حُذف حسابك.';

  @override
  String get closeAccountDeactivated =>
      'أُغلق حسابك. سيعيد المشرف إسناد ما نسّقته.';

  @override
  String get reassignProducts => 'إعادة إسناد المنتجات';

  @override
  String get reassignBody =>
      'تنتقل كل منتجات هذا الحساب إلى المنسّق الذي تختاره، ويحتفظ الكتالوج بكل عنصر.';

  @override
  String get reassignConfirm => 'إعادة الإسناد';

  @override
  String get reassignDone => 'أُعيد إسناد المنتجات.';

  @override
  String get reassignNoRecipient => 'لا يوجد منسّق نشط آخر لاستلامها.';

  @override
  String get fieldCurator => 'المنسّق';

  @override
  String get delete => 'حذف';

  @override
  String get edit => 'تحرير';

  @override
  String get close => 'إغلاق';

  @override
  String get add => 'إضافة';

  @override
  String get remove => 'إزالة';

  @override
  String get hide => 'إخفاء';

  @override
  String get show => 'إظهار';

  @override
  String get hidden => 'مخفي';

  @override
  String get rescan => 'إعادة الفحص';

  @override
  String get continueLabel => 'متابعة';

  @override
  String get notYetMeasured => 'لم يُقس بعد';

  @override
  String get unnamedAccount => 'حساب بلا اسم';

  @override
  String get thisIsYou => 'هذا حسابك';

  @override
  String get accountDisabled => 'معطّل';

  @override
  String get activate => 'تفعيل';

  @override
  String get deactivate => 'تعطيل';

  @override
  String get navCategories => 'التصنيفات';

  @override
  String get navTemplates => 'القوالب';

  @override
  String get navTags => 'الوسوم';

  @override
  String get navCollections => 'المجموعات';

  @override
  String get navHomepageSections => 'أقسام الصفحة الرئيسية';

  @override
  String get navSourceMapping => 'ربط تصنيفات المصدر';

  @override
  String get navMediaHealth => 'سلامة الصور';

  @override
  String get navEngagement => 'التفاعل';

  @override
  String get engagementBody => 'ما فعله المتسوّقون بالكتالوج خلال فترة محدّدة.';

  @override
  String get navEarnings => 'الأرباح';

  @override
  String get earningsBody =>
      'ما حقّقه الكتالوج من أرباح، وإلى أين وصل المتسوّقون في طريقهم إلى الطلب.';

  @override
  String get earningsEmptyTitle => 'لا طلبات مسجّلة بعد';

  @override
  String get earningsEmptyBody => 'تظهر العمولات هنا بعد سحب الطلبات القادم.';

  @override
  String get earningsOrders => 'الطلبات';

  @override
  String get earningsSettled => 'المسوّاة';

  @override
  String get earningsInvalid => 'الملغاة';

  @override
  String get earningsPaidGmv => 'المدفوع (إجمالي المبيعات)';

  @override
  String get earningsEstimatedCommission => 'العمولة التقديرية';

  @override
  String get earningsSettledCommission => 'العمولة المسوّاة';

  @override
  String get earningsAwaitingOrders => 'بعد سحب الطلبات القادم';

  @override
  String get earningsMonthly => 'شهريًا';

  @override
  String get earningsMonthlyEmpty => 'يظهر كل شهر هنا بمجرد تسجيله طلبًا.';

  @override
  String get earningsTopProducts => 'أعلى المنتجات';

  @override
  String get earningsTopProductsEmpty =>
      'تظهر المنتجات هنا بمجرد أن يذكرها طلب.';

  @override
  String get earningsTopCurators => 'أعلى المنسّقين';

  @override
  String get earningsTopCuratorsEmpty =>
      'يظهر المنسّقون هنا بمجرد أن يذكر طلبٌ أحد منتجاتهم.';

  @override
  String get earningsUntitledProduct => 'منتج بلا عنوان';

  @override
  String get earningsUnnamedCurator => 'منسّق بلا اسم';

  @override
  String earningsOrderCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count طلب',
      many: '$count طلبًا',
      few: '$count طلبات',
      two: 'طلبان',
      one: 'طلب واحد',
      zero: 'لا طلبات',
    );
    return '$_temp0';
  }

  @override
  String get earningsFunnel => 'مسار التحويل';

  @override
  String get earningsImpressions => 'المشاهدات';

  @override
  String get earningsAffiliateClicks => 'نقرات الشراء';

  @override
  String get earningsClickThroughRate => 'معدّل النقر';

  @override
  String get earningsAttributedOrders => 'الطلبات المنسوبة';

  @override
  String get earningsAttributedCommission => 'العمولة المنسوبة';

  @override
  String get earningsAttributionUnavailable =>
      'غير مقيس: كل روابط الشراء تتشارك معرّف تتبّع واحدًا، فلا يمكن ربط أي طلب بنقرة بعينها.';

  @override
  String get earningsEstimatedPaidCommission => 'العمولة التقديرية على المدفوع';

  @override
  String get earningsEstimatedFinishedCommission =>
      'العمولة التقديرية على المكتمل';

  @override
  String get earningsPullOrders => 'اسحب أحدث الطلبات';

  @override
  String get analyticsWindow => 'فترة التقرير';

  @override
  String analyticsWindowDays(int days) {
    return 'آخر $days يوماً';
  }

  @override
  String get engagementEmptyTitle => 'لا شيء مسجّل بعد';

  @override
  String get engagementEmptyBody =>
      'تظهر المشاهدات والحفظ والنقرات الخارجية هنا مع تصفّح المتسوّقين.';

  @override
  String get statViews => 'المشاهدات';

  @override
  String get statSaves => 'الحفظ';

  @override
  String get statClicks => 'النقرات الخارجية';

  @override
  String get statShares => 'المشاركات';

  @override
  String get statReach => 'الأشخاص';

  @override
  String get statSignedInShare => 'مسجّلون';

  @override
  String get statFollowers => 'المتابعون';

  @override
  String get engagementByCountry => 'النقرات الخارجية حسب الدولة';

  @override
  String get engagementByPlacement => 'النقرات الخارجية حسب الموضع';

  @override
  String get engagementTopProducts => 'أكثر المنتجات تفاعلاً';

  @override
  String get engagementNoBreakdown => 'لا شيء في هذه الفترة.';

  @override
  String get curatorStatsTitle => 'مدى وصولك';

  @override
  String get curatorStatsBody =>
      'المشاهدات والحفظ والنقرات الخارجية عبر منتجاتك المعتمدة.';

  @override
  String get curatorStatsEmpty => 'لم تُشاهد منتجاتك بعد في هذه الفترة.';

  @override
  String lastSubmittedAt(String when) {
    return 'آخر إرسال $when';
  }

  @override
  String get neverSubmitted => 'لم يُرسل بعد';

  @override
  String get followingFeedTitle => 'من منسّقين تتابعهم';

  @override
  String get followingFeedEmpty => 'تابع منسّقاً لترى أحدث أعماله هنا.';

  @override
  String get deleteDraft => 'حذف المسودة';

  @override
  String get deleteDraftConfirm =>
      'يحذف هذا المسودة وكل ما جُهّز عليها. المنتجات المعتمدة لا تُحذف من هنا أبداً.';

  @override
  String get deleteDraftFailed => 'تعذّر حذف المسودة.';

  @override
  String get deleteDraftDone => 'حُذفت المسودة.';

  @override
  String get submitAnywayTitle => 'إرسال رغم هذه الملاحظات؟';

  @override
  String get submitAnyway => 'إرسال على أي حال';

  @override
  String get submissionWarningsTitle => 'يُستحسن معالجتها أولاً';

  @override
  String get warningNoTags => 'لا وسوم معيّنة، فلن يظهر تحت أي مرشّح وسم.';

  @override
  String get warningSingleImage => 'صورة واحدة فقط، فلا شيء يمكن تفحّصه.';

  @override
  String get warningNoTranslation =>
      'بالعربية فقط، فسيرى القارئ الإنجليزي نصاً عربياً.';

  @override
  String get addImage => 'إضافة صورة';

  @override
  String get imageUrlLabel => 'عنوان الصورة';

  @override
  String get imageUrlHelp =>
      'عنوان صورة من المزوّد. لا يُرفع شيء — تُعرض الصورة من مكانها الأصلي.';

  @override
  String get imageUrlNotApproved => 'هذا العنوان ليس على مضيف مزوّد معتمد.';

  @override
  String get roleActionsAdminTitle => 'أنت تدير هذا الكتالوج';

  @override
  String get roleActionsOwnerTitle => 'هذه المشاركة لك';

  @override
  String get roleActionsBody => 'لا يرى المتسوّقون هذه اللوحة أبداً.';

  @override
  String get openInConsole => 'فتح في لوحة الإدارة';

  @override
  String get unpublishConfirmBody =>
      'يزيل هذا المنتج من الكتالوج العام. يبقى في لوحة الإدارة ويمكن نشره مجدداً.';

  @override
  String get unpublishDone => 'أُلغي نشر المنتج.';

  @override
  String get deleteProductConfirmBody =>
      'الحذف نهائي. يُرفض حذف منتج له نقرات خارجية مسجّلة، والأولى إلغاء نشره.';

  @override
  String get sourceDriftTitle => 'تغيّرت صفحة المزوّد';

  @override
  String sourceDriftBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count من منتجاتك لم تعد مطابقة لمصدرها المسجّل. يراجع المشرف كل تغيير قبل إعادة نشر أي شيء.',
      one:
          'أحد منتجاتك لم يعد مطابقاً لمصدره المسجّل. يراجع المشرف التغيير قبل إعادة نشر أي شيء.',
    );
    return '$_temp0';
  }

  @override
  String get navCuratorMetrics => 'مؤشرات المنسّقين';

  @override
  String get navUsers => 'المستخدمون';

  @override
  String get navBroadcasts => 'الإشعارات العامة';

  @override
  String get navAudit => 'سجل الإجراءات';

  @override
  String get navSettings => 'الإعدادات';

  @override
  String get adminDashboardTitle => 'نظرة عامة على الكتالوج';

  @override
  String get adminDashboardBody =>
      'كل ما ينتظر قرارًا، وكل ثغرة تمنع الكتالوج من العمل كما ينبغي.';

  @override
  String get governanceGapsTitle => 'يحتاج انتباهًا';

  @override
  String get governanceGapsNone => 'لا توجد ثغرات في الحوكمة حاليًا.';

  @override
  String get catalogueShapeTitle => 'بنية الكتالوج';

  @override
  String get gapCategoryWithoutTemplate => 'تصنيفات بلا قالب نشط';

  @override
  String get gapApprovedWithoutHero => 'منتجات منشورة بلا صورة رئيسية';

  @override
  String get gapUnmappedSourceCategories => 'تصنيفات مصدر غير مربوطة';

  @override
  String get gapUnacknowledgedAlerts => 'تنبيهات عمولة غير مُقرّة';

  @override
  String get gapDriftedProducts => 'منتجات تغيّرت قيم مصدرها';

  @override
  String get gapFailedJobs => 'مهام مجدولة فشلت';

  @override
  String get gapDisabledAccounts => 'حسابات معطّلة';

  @override
  String oldestPendingWait(int hours) {
    return 'أقدم طلب مراجعة ينتظر منذ $hours ساعة.';
  }

  @override
  String get reviewQueueTitle => 'قائمة المراجعة';

  @override
  String get reviewQueueBody => 'طلبات تنتظر قرارًا، الأقدم أولًا.';

  @override
  String get reviewQueueEmptyTitle => 'لا شيء للمراجعة';

  @override
  String get reviewQueueEmptyBody => 'تمت مراجعة جميع الطلبات.';

  @override
  String reviewQueueMore(int count) {
    return 'عرض $count إضافية';
  }

  @override
  String get jobsSectionTitle => 'المهام';

  @override
  String get runAliSyncButton => 'تشغيل مزامنة AliExpress';

  @override
  String get runAliOrdersButton => 'سحب طلبات الأفلييت';

  @override
  String jobAliSyncOutcome(int scanned, int matched, int changed) {
    return 'تم فحص $scanned، مطابقة $matched، وتغيير $changed.';
  }

  @override
  String jobAliOrdersOutcome(int scanned, int saved) {
    return 'تم سحب $scanned، وحفظ $saved طلبًا.';
  }

  @override
  String get runRecomputeScoresButton => 'إعادة حساب درجات الاكتشاف';

  @override
  String jobRecomputeScoresOutcome(int scanned, int changed) {
    return 'تم تقييم $scanned، وتغيّرت $changed.';
  }

  @override
  String jobFailed(int failed, int scanned) {
    return 'فشل: $failed من $scanned صفًا فشل.';
  }

  @override
  String waitingForHours(int hours) {
    return 'منتظر $hours ساعة';
  }

  @override
  String get productReviewTitle => 'مراجعة المنتج';

  @override
  String reviewRevision(int revision) {
    return 'المراجعة رقم $revision';
  }

  @override
  String get reviewIdentityTitle => 'الهوية والمصدر';

  @override
  String get reviewCurator => 'المنسّق';

  @override
  String get reviewCategory => 'التصنيف';

  @override
  String get reviewSubmittedAt => 'أُرسل';

  @override
  String get reviewApprovedAt => 'نُشر';

  @override
  String get reviewRejectedAt => 'أُعيد';

  @override
  String get reviewSlug => 'المعرّف العام';

  @override
  String get reviewSourceProduct => 'منتج المصدر';

  @override
  String get reviewSeller => 'البائع';

  @override
  String get reviewNoSource => 'لا يوجد عنوان مصدر';

  @override
  String get reviewLastFeedback => 'آخر ملاحظة';

  @override
  String get reviewGalleryTitle => 'معرض الصور';

  @override
  String get reviewGalleryEmpty => 'لا توجد صور لهذا المنتج.';

  @override
  String reviewGalleryImage(int index) {
    return 'صورة المنتج $index';
  }

  @override
  String get reviewHeroImage => 'رئيسية';

  @override
  String get reviewMissingTitle => 'محتوى ناقص';

  @override
  String get reviewMissingBody =>
      'للاسترشاد فقط. قاعدة البيانات ترفض أصلًا أي طلب ينقصه الوصف أو المبرّر أو الصورة الرئيسية أو مواصفة إلزامية.';

  @override
  String get missingDescription => 'الوصف';

  @override
  String get missingEditorialReason => 'المبرّر التحريري';

  @override
  String get missingMedia => 'الصور';

  @override
  String get missingPros => 'المزايا';

  @override
  String get missingCons => 'العيوب';

  @override
  String get missingUseCases => 'حالات الاستخدام';

  @override
  String get missingPrice => 'السعر';

  @override
  String get missingPositiveFeedback => 'نسبة التقييم الإيجابي';

  @override
  String get missingOrders => 'الطلبات · ٣٠ يومًا';

  @override
  String get missingCuratorRating => 'تقييم المنسّق';

  @override
  String get reviewEditorialTitle => 'المحتوى التحريري';

  @override
  String get reviewRationale => 'سبب اختياره';

  @override
  String get reviewPros => 'المزايا';

  @override
  String get reviewCons => 'العيوب';

  @override
  String get reviewUseCases => 'حالات الاستخدام';

  @override
  String get reviewSignalsTitle => 'مؤشرات المصدر';

  @override
  String get reviewPrice => 'السعر';

  @override
  String get signalPositiveFeedback => 'التقييم الإيجابي';

  @override
  String get signalOrders30d => 'الطلبات · ٣٠ يومًا';

  @override
  String get reviewSpecificationsTitle => 'المواصفات';

  @override
  String get reviewRatingTitle => 'تقييم المنسّق';

  @override
  String reviewCuratorRating(String value) {
    return 'قيّمه المنسّق بـ $value';
  }

  @override
  String get reviewOverriddenBadge => 'تعديل إداري';

  @override
  String get reviewRationaleLabel => 'المبرّر';

  @override
  String get reviewRationaleHelp =>
      'يُسجَّل في سجل الإجراءات. مطلوب حتى عند إلغاء التعديل.';

  @override
  String get reviewSaveOverride => 'حفظ التعديل';

  @override
  String get reviewClearOverride => 'إلغاء التعديل';

  @override
  String get reviewOverrideSaved => 'تم تسجيل التقييم.';

  @override
  String get reviewDecisionsTitle => 'القرار';

  @override
  String get reviewNoteLabel => 'ملاحظة للمنسّق';

  @override
  String get reviewNoteHelp => 'مطلوبة عند إعادة المنتج.';

  @override
  String get reviewNoteRequired => 'لا يمكن إعادة المنتج بدون ملاحظة.';

  @override
  String get reviewApprove => 'الموافقة والنشر';

  @override
  String get reviewApproveConfirm => 'سيُنشر المنتج في الكتالوج العام فورًا.';

  @override
  String get reviewReject => 'إعادة إلى المنسّق';

  @override
  String get reviewRejectConfirm =>
      'سيرى المنسّق ملاحظتك ويمكنه التعديل وإعادة الإرسال.';

  @override
  String get reviewUnpublish => 'إلغاء النشر';

  @override
  String get reviewUnpublishConfirm =>
      'سيخرج المنتج من الكتالوج العام. لا يُحذف شيء ويمكن نشره مجددًا.';

  @override
  String get reviewRepublish => 'إعادة النشر';

  @override
  String get reviewRepublishConfirm => 'سيعود المنتج إلى الكتالوج العام.';

  @override
  String get reviewEditDirectly => 'تحرير مباشر';

  @override
  String get reviewDelete => 'حذف';

  @override
  String get reviewDeleteConfirm =>
      'الحذف نهائي. لا يمكن حذف منتج له سجل نقرات؛ ألغِ نشره بدلًا من ذلك.';

  @override
  String get reviewDecisionRecorded => 'تم تسجيل القرار.';

  @override
  String get adminProductsTitle => 'المنتجات';

  @override
  String get adminProductsBody => 'كل منتجات الكتالوج مهما كان منسّقها.';

  @override
  String get adminProductsSearch => 'ابحث بالعنوان أو المنسّق أو المعرّف';

  @override
  String get adminProductsEmptyTitle => 'لا توجد منتجات';

  @override
  String get adminProductsEmptyBody => 'لا شيء يطابق هذا التصفية.';

  @override
  String get driftBadge => 'تغيّرت قيم المصدر';

  @override
  String get pinProduct => 'تثبيت في الاكتشاف';

  @override
  String get unpinProduct => 'إلغاء التثبيت';

  @override
  String bulkSelected(int count) {
    return '$count محدد';
  }

  @override
  String bulkCapped(int limit) {
    return 'سيُنفَّذ الإجراء على أول $limit فقط.';
  }

  @override
  String get bulkNoteHelp => 'تُستخدم لكل منتج يُعاد في هذه الدفعة.';

  @override
  String get bulkClear => 'إلغاء التحديد';

  @override
  String bulkConfirmBody(int count) {
    return 'سيُطبَّق هذا على $count منتجًا، واحدًا تلو الآخر. وكل ما يرفضه الخادم يُذكر على حدة.';
  }

  @override
  String get bulkReportTitle => 'نتيجة الدفعة';

  @override
  String bulkTotals(int applied, int refused) {
    return 'نُفِّذ $applied · رُفض $refused';
  }

  @override
  String get categoriesBody =>
      'التسلسل التحريري الذي تُصنَّف تحته كل المنتجات.';

  @override
  String get addCategory => 'إضافة تصنيف';

  @override
  String get editCategory => 'تحرير التصنيف';

  @override
  String get deleteCategory => 'حذف التصنيف';

  @override
  String get deleteCategoryConfirm =>
      'يرفض الخادم الحذف ما دام أي منتج أو قالب أو تصنيف فرعي يعتمد عليه.';

  @override
  String get categoryInUseTitle => 'ما زال هذا التصنيف مستخدَمًا';

  @override
  String get categoryInUseBody =>
      'لا يمكن حذف تصنيف إلا بعد ألا يشير إليه شيء. عالِج ما يلي أولًا ثم احذفه.';

  @override
  String categoryInUseProducts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'يوجد $count منتجات مصنَّفة هنا. انقلها إلى تصنيف آخر أو احذفها.',
      one: 'يوجد منتج واحد مصنَّف هنا. انقله إلى تصنيف آخر أو احذفه.',
    );
    return '$_temp0';
  }

  @override
  String categoryInUseTemplates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'يرتبط به $count قوالب مواصفات. انقلها إلى تصنيف آخر من صفحة القوالب.',
      one: 'يرتبط به قالب مواصفات واحد. انقله إلى تصنيف آخر من صفحة القوالب.',
    );
    return '$_temp0';
  }

  @override
  String categoryInUseSubcategories(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'يوجد $count تصنيفات فرعية تتّخذه أبًا لها. اختر لها أبًا آخر أو احذفها أولًا.',
      one:
          'يوجد تصنيف فرعي واحد يتّخذه أبًا له. اختر له أبًا آخر أو احذفه أولًا.',
    );
    return '$_temp0';
  }

  @override
  String categoryInUseSections(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'تعتمد عليه $count أقسام في الصفحة الرئيسية. وجّهها إلى مصدر آخر من صفحة أقسام الرئيسية أو احذفها.',
      one:
          'يعتمد عليه قسم واحد في الصفحة الرئيسية. وجّهه إلى مصدر آخر من صفحة أقسام الرئيسية أو احذفه.',
    );
    return '$_temp0';
  }

  @override
  String get categoryHideInstead =>
      'إن كنت تريد إخفاءه من الكتالوج فقط، فأخفِه بدل حذفه — فذلك يُبقي كل ما هو مصنَّف تحته سليمًا.';

  @override
  String get noParent => 'بدون تصنيف أب';

  @override
  String get categoryNameEnglish => 'الاسم (بالإنجليزية)';

  @override
  String get dragToReorderHint => 'اسحب لإعادة الترتيب. يُحفظ الموضع تلقائيًا.';

  @override
  String get tagsBody =>
      'المفردات المشتركة التي يختار منها المنسّقون ولا يضيفون إليها.';

  @override
  String get tagsEmptyTitle => 'لا توجد وسوم';

  @override
  String get tagsEmptyBody => 'لا يستطيع المنسّقون إسناد وسم غير موجود هنا.';

  @override
  String get addTag => 'إضافة وسم';

  @override
  String get editTag => 'تحرير الوسم';

  @override
  String get deleteTag => 'حذف الوسم';

  @override
  String deleteTagConfirm(int count) {
    return 'سيُزال الوسم أيضًا من $count منتجًا.';
  }

  @override
  String tagProductCount(int count) {
    return '$count منتجًا';
  }

  @override
  String get slugHelp =>
      'المعرّف العام قيمة تصفية عامة؛ تغييره يغيّر رابطًا قد يكون مشاركًا.';

  @override
  String get slugTaken => 'يستخدم تصنيف آخر هذا العنوان بالفعل.';

  @override
  String get templatesBody =>
      'لكل تصنيف قالب نشط واحد تتبنّاه المسودة تلقائيًا. لا يختار المنسّق القالب.';

  @override
  String get templatesEmptyTitle => 'لا توجد قوالب';

  @override
  String get templatesEmptyBody => 'بدون قالب لا يمكن إرسال مسودات التصنيف.';

  @override
  String get addTemplate => 'إضافة قالب';

  @override
  String get deleteTemplate => 'حذف القالب';

  @override
  String get deleteTemplateConfirm =>
      'سيحذف هذا حقوله أيضًا. أرشفه بدلًا من ذلك للحفاظ على السجل.';

  @override
  String templateVersion(int version) {
    return 'الإصدار $version';
  }

  @override
  String templateFieldCount(int count) {
    return '$count حقلًا';
  }

  @override
  String get templateLive => 'نشط';

  @override
  String get templateInactive => 'غير نشط';

  @override
  String get templateArchived => 'مؤرشف';

  @override
  String get templateActivate => 'تفعيل';

  @override
  String get templateActivateConfirm =>
      'سيتوقف القالب النشط الحالي للتصنيف. وستتبنّى المسودات القائمة هذا القالب عند الحفظ التالي.';

  @override
  String get templateArchive => 'أرشفة';

  @override
  String get templateArchiveConfirm =>
      'ستتوقف المسودات الجديدة عن تبنّيه، ويبقى التصنيف بلا قالب نشط حتى تفعيل قالب آخر.';

  @override
  String get templateFields => 'الحقول';

  @override
  String templateFieldsBody(String category) {
    return 'حقول $category. وهي ما يجعل مقارنة منتجين ممكنة.';
  }

  @override
  String get templateCoverageTitle => 'تصنيفات بلا قالب نشط';

  @override
  String get templateCoverageBody =>
      'يمكن إنشاء مسودة في أيٍّ منها لكن لا يمكن إرسالها أبدًا.';

  @override
  String get addField => 'إضافة حقل';

  @override
  String get editField => 'تحرير الحقل';

  @override
  String get deleteField => 'حذف الحقل';

  @override
  String get deleteFieldConfirm =>
      'يرفض الخادم الحذف ما دام أي منتج يجيب على هذا الحقل.';

  @override
  String get fieldsEmptyTitle => 'لا توجد حقول بعد';

  @override
  String get fieldsEmptyBody => 'قالب بلا حقول لا يضيف شيئًا إلى المحرّر.';

  @override
  String get fieldName => 'الاسم';

  @override
  String get fieldTitle => 'العنوان';

  @override
  String get fieldBody => 'النص';

  @override
  String get fieldSlug => 'المعرّف العام';

  @override
  String get editLayout => 'تحرير التخطيط';

  @override
  String get editModeTitle => 'وضع التحرير';

  @override
  String get editModeExit => 'تم';

  @override
  String get editModeUndo => 'تراجع';

  @override
  String get editModeRedo => 'إعادة';

  @override
  String get editModeSave => 'حفظ المسودة';

  @override
  String get editModeSaved => 'حُفظت المسودة.';

  @override
  String get editModePublish => 'نشر';

  @override
  String get editModeDiscard => 'تجاهل التغييرات';

  @override
  String editModeUnsaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count تغييرات غير محفوظة',
      one: 'تغيير واحد غير محفوظ',
      zero: 'لا تغييرات غير محفوظة',
    );
    return '$_temp0';
  }

  @override
  String get editModeViewport => 'معاينة على';

  @override
  String get viewportPhone => 'هاتف';

  @override
  String get viewportTablet => 'لوحي';

  @override
  String get viewportDesktop => 'سطح المكتب';

  @override
  String get editModeEmptyTitle => 'لا يوجد شيء في هذه الصفحة بعد';

  @override
  String get editModeEmptyBody =>
      'أضف عنصرًا للبدء. يظل المتسوقون يرون النسخة المنشورة حتى تنشر من جديد.';

  @override
  String get blockAdd => 'إضافة عنصر';

  @override
  String get blockAddHere => 'أضف هنا';

  @override
  String get blockDelete => 'إزالة العنصر';

  @override
  String get blockDeleteConfirm =>
      'هل تريد إزالة هذا العنصر من التخطيط؟ يظل المتسوقون يرون الصفحة المنشورة حتى تنشر من جديد.';

  @override
  String get blockSettings => 'إعدادات العنصر';

  @override
  String get blockDragHandle => 'اسحب للنقل';

  @override
  String get blockResizeHandle => 'اسحب لتغيير الحجم';

  @override
  String get blockWidth => 'العرض';

  @override
  String get blockHeight => 'الارتفاع';

  @override
  String get blockWidthFull => 'كامل';

  @override
  String get blockWidthHalf => 'نصف';

  @override
  String get blockWidthThird => 'ثلث';

  @override
  String get blockWidthQuarter => 'ربع';

  @override
  String get blockIncomplete => 'يحتاج مصدرًا';

  @override
  String blockIncompleteBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'ما زال $count عناصر تحتاج إلى تحديد ما تشير إليه. اخترها قبل النشر.',
      one: 'ما زال عنصر واحد يحتاج إلى تحديد ما يشير إليه. اختره قبل النشر.',
    );
    return '$_temp0';
  }

  @override
  String get blockSourceLabel => 'يعرض';

  @override
  String get blockLookLabel => 'الشكل';

  @override
  String get publishConfirmTitle => 'نشر هذا التخطيط؟';

  @override
  String publishSummary(int added, int removed) {
    String _temp0 = intl.Intl.pluralLogic(
      added,
      locale: localeName,
      other: 'أُضيف $added عناصر',
      one: 'أُضيف عنصر واحد',
      zero: 'لم يُضف شيء',
    );
    String _temp1 = intl.Intl.pluralLogic(
      removed,
      locale: localeName,
      other: 'وحُذف $removed عناصر',
      one: 'وحُذف عنصر واحد',
      zero: 'ولم يُحذف شيء',
    );
    return '$_temp0، $_temp1.';
  }

  @override
  String get publishedNotice => 'نُشرت الصفحة الرئيسية.';

  @override
  String get sourceCategory => 'تصنيف';

  @override
  String get sourceCollection => 'مجموعة';

  @override
  String get sourceCampaign => 'حملة';

  @override
  String get sourceProduct => 'منتج واحد';

  @override
  String get sourceCurator => 'منسّق';

  @override
  String get sourceTag => 'وسم';

  @override
  String get sourceQuery => 'تلقائي';

  @override
  String get sourceStatic => 'صورة ورابط';

  @override
  String get sourceUnknown => 'غير معروف';

  @override
  String get lookTile => 'بلاطة';

  @override
  String get lookRail => 'شريط';

  @override
  String get lookGrid => 'شبكة';

  @override
  String get lookBanner => 'لافتة';

  @override
  String get lookSpotlight => 'إبراز';

  @override
  String get lookCarousel => 'دوّار';

  @override
  String get lookList => 'قائمة';

  @override
  String get lookMarquee => 'شريط متحرك';

  @override
  String get queryTrending => 'الأكثر رواجًا';

  @override
  String get queryNewest => 'الأحدث';

  @override
  String get queryMostSaved => 'الأكثر حفظًا';

  @override
  String get queryBiggestDiscount => 'أكبر خصم';

  @override
  String get blockTargetLabel => 'يشير إلى';

  @override
  String get blockTargetChoose => 'اختر ما يعرضه هذا العنصر';

  @override
  String get blockTargetNone => 'لم يُختَر شيء بعد';

  @override
  String get blockTargetEmpty => 'لا يوجد شيء من هذا النوع للاختيار بعد.';

  @override
  String get blockTitleArabic => 'العنوان (عربي)';

  @override
  String get blockTitleEnglish => 'العنوان (إنجليزي)';

  @override
  String get blockProductLimit => 'عدد المنتجات';

  @override
  String get blockSchedule => 'يظهر بين';

  @override
  String get blockScheduleFrom => 'من';

  @override
  String get blockScheduleUntil => 'حتى';

  @override
  String get blockScheduleAlways => 'دائمًا';

  @override
  String get blockStyleSection => 'المظهر';

  @override
  String get styleAccent => 'اللون المميّز';

  @override
  String get styleSurface => 'الخلفية';

  @override
  String get styleImage => 'الصورة';

  @override
  String get styleFocal => 'نقطة التركيز';

  @override
  String get styleOverlay => 'التظليل';

  @override
  String get styleTextPlacement => 'موضع العنوان';

  @override
  String get styleTextScale => 'حجم العنوان';

  @override
  String get styleAspect => 'الشكل';

  @override
  String get styleCorner => 'الزوايا';

  @override
  String get styleEmphasis => 'العمق';

  @override
  String get styleContent => 'ما يعرضه';

  @override
  String get styleOverlayLocked =>
      'يحتفظ العنوان فوق الصورة بتظليل دائمًا: هذا هو التباين الوحيد الذي لا يضمنه المظهر وحده.';

  @override
  String get accentNone => 'بلا';

  @override
  String get accentCoral => 'مرجاني';

  @override
  String get accentLime => 'ليموني';

  @override
  String get accentOlive => 'زيتوني';

  @override
  String get accentBlue => 'أزرق';

  @override
  String get accentPlum => 'برقوقي';

  @override
  String get accentTerracotta => 'طيني';

  @override
  String get surfacePaper => 'ورقي';

  @override
  String get surfaceCard => 'بطاقة';

  @override
  String get surfaceSunk => 'غائر';

  @override
  String get surfaceAccentWash => 'تدرّج مميّز';

  @override
  String get surfaceImage => 'صورة فقط';

  @override
  String get imageArtwork => 'صورته الخاصة';

  @override
  String get imageFirstProduct => 'أول منتج';

  @override
  String get imageUploaded => 'مرفوعة';

  @override
  String get fitCover => 'ملء';

  @override
  String get fitContain => 'احتواء';

  @override
  String get overlayNone => 'بلا';

  @override
  String get overlayScrim => 'متساوٍ';

  @override
  String get overlayGradientBottom => 'من الأسفل';

  @override
  String get overlayGradientStart => 'من الزاوية';

  @override
  String get placementBelow => 'تحت الصورة';

  @override
  String get placementOverTop => 'أعلى الصورة';

  @override
  String get placementOverBottom => 'أسفل الصورة';

  @override
  String get placementOverCenter => 'وسط الصورة';

  @override
  String get scaleSmall => 'صغير';

  @override
  String get scaleMedium => 'متوسط';

  @override
  String get scaleLarge => 'كبير';

  @override
  String get scaleExtraLarge => 'بارز';

  @override
  String get aspectAuto => 'تلقائي';

  @override
  String get aspectSquare => 'مربع';

  @override
  String get aspectPortrait => 'طولي';

  @override
  String get aspectLandscape => 'عرضي';

  @override
  String get aspectPanorama => 'بانورامي';

  @override
  String get cornerTheme => 'حسب المظهر';

  @override
  String get cornerSquare => 'قائمة';

  @override
  String get cornerRound => 'دائرية';

  @override
  String get emphasisFlat => 'مسطّح';

  @override
  String get emphasisLifted => 'مرتفع';

  @override
  String get showPrice => 'السعر';

  @override
  String get showCurator => 'المنسّق';

  @override
  String get showCount => 'عدد المنتجات';

  @override
  String get showViewAll => 'رابط «عرض الكل»';

  @override
  String get marketLabel => 'السوق';

  @override
  String get marketDefault => 'الافتراضي (كل الأسواق)';

  @override
  String get revisionRestore => 'استعادة';

  @override
  String get revisionRestored => 'نُسخت النسخة إلى المسودة. لم يُنشر شيء بعد.';

  @override
  String revisionPublishedAt(String date) {
    return 'نُشرت $date';
  }

  @override
  String get revisionEmpty => 'لا توجد نسخ سابقة بعد.';

  @override
  String get homepageEditorMoved =>
      'أصبحت الصفحة الرئيسية تُنسّق من داخلها. افتح الصفحة الرئيسية كمسؤول واختر «تحرير التخطيط» لترتيب العناصر وتغيير أحجامها والنشر عندما يكتمل التخطيط.';

  @override
  String get homepageEditorOpen => 'افتح الصفحة الرئيسية';

  @override
  String get fieldEmoji => 'الرمز التعبيري';

  @override
  String get emojiPickerTitle => 'اختر رمزًا تعبيريًا';

  @override
  String get emojiSuggested => 'مقترحة';

  @override
  String get emojiSearchLabel => 'ابحث عن رمز';

  @override
  String get emojiNoResults => 'لا يوجد رمز يطابق هذا البحث.';

  @override
  String get emojiNone => 'لم يُختَر أي رمز';

  @override
  String get emojiRemove => 'إزالة';

  @override
  String get fieldEmojiHelp => 'يظهر بجانب الاسم في الكتالوج.';

  @override
  String get fieldSortOrder => 'ترتيب العرض';

  @override
  String get fieldParent => 'التصنيف الأب';

  @override
  String get fieldCategory => 'التصنيف';

  @override
  String get fieldCollection => 'المجموعة';

  @override
  String get fieldLabel => 'التسمية';

  @override
  String get fieldLabelEnglish => 'التسمية (بالإنجليزية)';

  @override
  String get fieldKey => 'المفتاح';

  @override
  String get fieldKeyHelp =>
      'ثابت وبأحرف صغيرة، ولا يمكن تغييره بعد أن تجيب عليه المنتجات.';

  @override
  String get fieldType => 'النوع';

  @override
  String get fieldOptions => 'الخيارات';

  @override
  String get fieldOptionsHelp => 'خيار في كل سطر.';

  @override
  String get fieldPlaceholder => 'النص الإرشادي';

  @override
  String get fieldPlaceholderEnglish => 'النص الإرشادي (بالإنجليزية)';

  @override
  String get fieldUnit => 'الوحدة';

  @override
  String get fieldRequired => 'إلزامي';

  @override
  String get fieldRequiredHelp => 'يُمنع الإرسال حتى يجيب المنسّق عليه.';

  @override
  String get fieldFilterable => 'قابل للتصفية';

  @override
  String get fieldFilterableHelp =>
      'يظهر كخيار تصفية يستخدمه المتسوقون لتضييق النتائج.';

  @override
  String get fieldCritical => 'أساسي';

  @override
  String get fieldRole => 'الدور';

  @override
  String get fieldProductLimit => 'عدد المنتجات';

  @override
  String get fieldProductLimitHelp => 'بين ١ و٢٤.';

  @override
  String get fieldAudience => 'الجمهور';

  @override
  String get fieldDelivery => 'طريقة التوصيل';

  @override
  String get fieldInternalPath => 'رابط داخلي';

  @override
  String get fieldInternalPathHelp =>
      'اختياري. يجب أن يكون مسارًا داخل لوكتا مثل ‎/product/example.';

  @override
  String get fieldInternalPathInvalid => 'المسارات الداخلية فقط مسموح بها.';

  @override
  String sortOrderShort(int value) {
    return 'الترتيب $value';
  }

  @override
  String get collectionsBody =>
      'تجميعات تحريرية يتصفّحها المتسوّق كوجهة واحدة.';

  @override
  String get collectionsEmptyTitle => 'لا توجد مجموعات';

  @override
  String get collectionsEmptyBody =>
      'تجمع المجموعة منتجات معتمدة في صفحة عامة واحدة.';

  @override
  String get addCollection => 'إضافة مجموعة';

  @override
  String get deleteCollection => 'حذف المجموعة';

  @override
  String deleteCollectionConfirm(int count) {
    return 'سيُزال $count منتجًا من المجموعة، دون المساس بالمنتجات نفسها.';
  }

  @override
  String collectionMemberCount(int count) {
    return '$count منتجًا';
  }

  @override
  String get collectionMembersTitle => 'الأعضاء';

  @override
  String get collectionNoMembers => 'لا منتجات في هذه المجموعة بعد.';

  @override
  String collectionMemberHidden(String status) {
    return 'غير ظاهر للعامة: $status';
  }

  @override
  String get collectionAddTitle => 'إضافة منتج';

  @override
  String get collectionSearchApproved => 'ابحث في المنتجات المعتمدة';

  @override
  String get homepageSectionsBody =>
      'تتكوّن الصفحة الرئيسية العامة من الأقسام النشطة أدناه بالترتيب.';

  @override
  String get homepageEmptyTitle => 'لا توجد أقسام';

  @override
  String get homepageEmptyBody => 'أضف قسمًا للتحكّم في محتوى الصفحة الرئيسية.';

  @override
  String get homepageFallbackTitle => 'العرض الاحتياطي';

  @override
  String get homepageFallbackBody =>
      'عند غياب أي قسم نشط تعرض الصفحة الرئيسية المنتجات الرائجة، فلا تظهر فارغة أبدًا.';

  @override
  String get addSection => 'إضافة قسم';

  @override
  String get editSection => 'تحرير القسم';

  @override
  String get deleteSection => 'حذف القسم';

  @override
  String get deleteSectionConfirm => 'ستتوقف الصفحة الرئيسية عن عرضه.';

  @override
  String sectionProductLimit(int count) {
    return '$count منتجًا';
  }

  @override
  String get sectionIncomplete => 'ينقصه المرجع';

  @override
  String get sourceMappingBody =>
      'يقترح الربط وجهة أثناء الاستيراد، ولا يغيّر أبدًا تصنيفًا اختاره المنسّق.';

  @override
  String get sourceMappingEmptyTitle => 'لم يُرصد شيء بعد';

  @override
  String get sourceMappingEmptyBody =>
      'تظهر الصفوف هنا كلما رصد المستورد تصنيفات علي إكسبريس.';

  @override
  String get mappedTo => 'مربوط بـ';

  @override
  String get unmapped => 'غير مربوط';

  @override
  String lastSeen(String day) {
    return 'آخر رصد $day';
  }

  @override
  String get mediaHealthBody =>
      'يبحث عن مراجع صور معطوبة. لا يُحذف شيء أثناء الفحص، وتعيد عملية التنظيف فحص كل مرجع على الخادم أولًا.';

  @override
  String get mediaScanStart => 'بدء الفحص';

  @override
  String get mediaScanIdleTitle => 'لم يُجرَ فحص بعد';

  @override
  String get mediaScanIdleBody =>
      'يفحص المسح صور المنتجات المنشورة صفحة تلو الأخرى.';

  @override
  String get mediaScanSummaryTitle => 'هذه الصفحة';

  @override
  String get mediaChecked => 'مفحوص';

  @override
  String get mediaHealthy => 'سليم';

  @override
  String get mediaMissing => 'مفقود';

  @override
  String get mediaNeedsReview => 'يحتاج مراجعة';

  @override
  String get mediaCleanupTitle => 'تنظيف المراجع';

  @override
  String mediaCleanupSelected(int count) {
    return '$count مرجعًا محددًا. لا يمكن تحديد سوى المفقودة يقينًا.';
  }

  @override
  String get mediaCleanupStart => 'تنظيف';

  @override
  String mediaCleanupImpact(int count) {
    return 'أنت على وشك إزالة $count مرجع صورة. وأي منتج منشور يفقد آخر صورة له يُلغى نشره تلقائيًا.';
  }

  @override
  String get mediaCleanupConfirmTitle => 'بدء التنظيف';

  @override
  String get mediaCleanupConfirmBody =>
      'يعيد الخادم فحص كل مرجع أولًا ويتجاوز كل ما عاد سليمًا.';

  @override
  String get mediaCleanupReportTitle => 'نتيجة التنظيف';

  @override
  String mediaCleanupTotals(int removed, int recovered, int products) {
    return 'أُزيل $removed · تعافى وتُجوهل $recovered · منتجات تغيّرت $products';
  }

  @override
  String mediaCleanupUnpublished(int count) {
    return '$count منتجًا فقد آخر صورة له وأُلغي نشره:';
  }

  @override
  String get curatorMetricsBody =>
      'إجماليات المنتجات ونسبة الاعتماد لكل منسّق.';

  @override
  String get curatorMetricsLimitsTitle => 'ما يشمله هذا';

  @override
  String get curatorMetricsLimitsBody =>
      'محسوبة من قائمة المنتجات نفسها. أما المشاهدات والحفظ ونقرات الشراء فتحتاج دوال إحصاءات المنسّقين، وهي غير مبنية بعد.';

  @override
  String get curatorMetricsEmptyTitle => 'لا يوجد منسّقون بعد';

  @override
  String get curatorMetricsEmptyBody =>
      'تظهر المؤشرات بمجرد أن يمتلك منسّق منتجًا.';

  @override
  String get approvalRatio => 'نسبة الاعتماد';

  @override
  String get usersBody =>
      'الأدوار وحالة الحساب. كل تغيير ينفّذه الخادم ويُسجَّل في سجل الإجراءات.';

  @override
  String get usersEmptyTitle => 'لا توجد حسابات';

  @override
  String get usersEmptyBody => 'تظهر الحسابات هنا بعد أول تسجيل دخول.';

  @override
  String get changeRole => 'تغيير الدور';

  @override
  String changeRoleConfirm(String name, String role) {
    return 'سيصبح $name بدور $role. يسري هذا في الخادم لا في الواجهة فقط.';
  }

  @override
  String deactivateConfirm(String name) {
    return 'سيفقد $name صلاحيته فورًا وتُزال قوائمه المحمية.';
  }

  @override
  String activateConfirm(String name) {
    return 'سيستعيد $name صلاحيته بدوره الحالي.';
  }

  @override
  String get editDisplayName => 'تحرير الاسم';

  @override
  String get recoveryLink => 'رابط الاستعادة';

  @override
  String get recoveryLinkHelp =>
      'صالح لمرة واحدة ولمدة قصيرة. من يحمله يستطيع تعيين كلمة المرور.';

  @override
  String get broadcastsBody => 'إشعارات تُرسل إلى جمهور كامل دفعة واحدة.';

  @override
  String get broadcastComposeTitle => 'إنشاء';

  @override
  String get broadcastQueue => 'إدراج في القائمة';

  @override
  String get broadcastQueueNote =>
      'تُدرج الإشعارات في قائمة انتظار ويرسلها الخادم.';

  @override
  String broadcastQueueConfirm(String audience) {
    return 'سيُرسل هذا إلى $audience.';
  }

  @override
  String get broadcastQueued => 'أُدرج الإشعار.';

  @override
  String get broadcastHistoryTitle => 'السجل';

  @override
  String get broadcastHistoryEmpty => 'لا إشعارات بعد.';

  @override
  String broadcastRecipients(int count) {
    return '$count مستلمًا';
  }

  @override
  String get broadcastNotSent => 'لم يُرسل';

  @override
  String get audienceEveryone => 'الجميع';

  @override
  String get audienceShoppers => 'المتسوّقون';

  @override
  String get audienceCurators => 'المنسّقون';

  @override
  String get deliveryInApp => 'داخل التطبيق';

  @override
  String get deliveryDevice => 'إشعار الجهاز';

  @override
  String get deliveryBoth => 'كلاهما';

  @override
  String get settingsBody => 'الإعدادات الافتراضية للواجهة واللغة لكل قارئ.';

  @override
  String get settingsCoreTitle => 'الأساسية';

  @override
  String get settingsSupportedLanguages => 'اللغات المدعومة';

  @override
  String get settingsLanguageRemovalNote =>
      'إزالة لغة توقف عرضها في المحرّرات، وتبقى الترجمات المخزّنة كما هي.';

  @override
  String get settingsDefaultLanguage => 'اللغة الافتراضية';

  @override
  String get settingsDefaultTheme => 'المظهر الافتراضي';

  @override
  String get settingsMonitoringTitle => 'المتابعة';

  @override
  String settingsDigestHours(int hours) {
    return 'ملخّص البحث المحفوظ كل $hours ساعة';
  }

  @override
  String get settingsSaved => 'حُفظت الإعدادات.';

  @override
  String get settingsProvidersTitle => 'اتصالات المزوّدين';

  @override
  String settingsProviderConnected(String account) {
    return 'متصل باسم $account';
  }

  @override
  String get settingsProviderNotConnected =>
      'غير متصل. تكلفة الشحن ومدة التوصيل وبلد الإرسال غير متاحة حتى يتم الاتصال.';

  @override
  String settingsProviderExpires(String date) {
    return 'ينتهي الوصول في $date';
  }

  @override
  String get settingsProviderExpired => 'انتهت صلاحية الاتصال.';

  @override
  String get navTranslations => 'الترجمات';

  @override
  String get translationsBody =>
      'نصوص الكتالوج التي ينقصها لغة، تُترجم على دفعات وتُحفظ منتجًا بمنتج.';

  @override
  String get translationsMissingEnglish => 'الإنجليزية ناقصة';

  @override
  String get translationsMissingArabic => 'العربية ناقصة';

  @override
  String get translationsHeuristicNote =>
      'يُكتشف نقص العربية بالحرف لا بالحقل الفارغ: كل استيراد يخزّن عنوان المزوّد الإنجليزي في العمود العربي، فيظهر المنتج هنا حين لا يحمل عنوانه العربي أي حرف عربي. وعنوان مكوّن من أرقام أو علامات ترقيم فقط يظهر هنا أيضًا، أمّا النص الفارسي أو الأردي فلا يظهر.';

  @override
  String get translationsScopeNote =>
      'يستطيع المدير تعديل المنتج في أي حالة، لذلك تشمل القائمة المنتجات المعتمدة. وتُحفظ كل ترجمة كمراجعة خاصة بالمنتج، وإذا تغير المنتج في مكان آخر أثناء ذلك فشل وحده.';

  @override
  String get translationsRun => 'ترجمة المحدّد';

  @override
  String translationsProgress(int done, int total) {
    return 'جارٍ ترجمة $done من $total…';
  }

  @override
  String get translationsEmptyTitle => 'لا شيء للترجمة';

  @override
  String get translationsEmptyEnglish =>
      'كل منتج في الكتالوج يملك صفًا إنجليزيًا بالفعل.';

  @override
  String get translationsEmptyArabic =>
      'كل عنوان عربي في الكتالوج يحمل حروفًا عربية بالفعل.';

  @override
  String get translationsFailedTitle => 'لم تُنفّذ خدمة الترجمة';

  @override
  String grantExpiredTitle(String provider) {
    return 'انقطع الاتصال بـ $provider';
  }

  @override
  String grantExpiringTitle(String provider, int hours) {
    return 'ينقطع الاتصال بـ $provider خلال $hours ساعة';
  }

  @override
  String get grantExpiringBody =>
      'تكلفة الشحن ومدة التوصيل وبلد الإرسال غير متاحة على كل المنتجات حتى إعادة الاتصال.';

  @override
  String get settingsProviderOpenAuthorization => 'فتح صفحة التفويض';

  @override
  String get settingsProviderAuthorizationFailed => 'تعذّر فتح صفحة التفويض.';

  @override
  String get settingsProviderCodeLabel => 'رمز التفويض';

  @override
  String get settingsProviderCodeHelp =>
      'افتح صفحة التفويض بحساب التشغيل، ثم الصق الرمز من شريط العنوان.';

  @override
  String get settingsProviderCodeFromLink =>
      'أعاد تحويل التفويض هذا الرمز. تحقّق من أنه يخص حساب التشغيل، ثم اتصل.';

  @override
  String get settingsProviderConnect => 'اتصال';

  @override
  String get settingsProviderReconnect => 'إعادة الاتصال';

  @override
  String get settingsProviderConnectedNow => 'تم اتصال المزوّد.';

  @override
  String get aiAssistTitle => 'الصياغة بمساعدة الذكاء الاصطناعي';

  @override
  String get aiAssistBody =>
      'يكتب المساعد في هذا النموذج وحده. كل ما يعيده مكتوب آليًا، فاقرأه وحرّره قبل الإرسال. ولا يصل شيء إلى الكتالوج قبل أن تحفظ.';

  @override
  String get aiDraftFromSource => 'صياغة من المصدر';

  @override
  String get aiImproveField => 'إعادة صياغة بالمساعد';

  @override
  String get aiTranslateIntoArabic => 'من الإنجليزية إلى العربية';

  @override
  String get aiTranslateIntoEnglish => 'من العربية إلى الإنجليزية';

  @override
  String get aiWorking => 'المساعد يعمل الآن';

  @override
  String get aiDraftApplied => 'كُتبت المسودة في النموذج. اقرأها قبل الإرسال.';

  @override
  String get aiFieldRewritten => 'أُعيدت صياغة الحقل. اقرأه قبل الإرسال.';

  @override
  String get aiTranslationApplied =>
      'كُتبت الترجمة في النموذج. اقرأها قبل الإرسال.';

  @override
  String get aiFieldEmpty => 'هذا الحقل فارغ، فلا شيء لإعادة صياغته.';

  @override
  String get aiNothingToTranslate => 'هذا الجانب فارغ، فلا شيء لترجمته.';

  @override
  String get aiNothingReturned => 'لم يُعِد المساعد شيئًا يمكن تطبيقه.';

  @override
  String aiTagsDropped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'أُسقط $count وسمًا مقترحًا لأنه خارج مفردات وسوم الكتالوج.',
      few: 'أُسقطت $count وسوم مقترحة لأنها خارج مفردات وسوم الكتالوج.',
      two: 'أُسقط وسمان مقترحان لأنهما خارج مفردات وسوم الكتالوج.',
      one: 'أُسقط وسم مقترح واحد لأنه خارج مفردات وسوم الكتالوج.',
    );
    return '$_temp0';
  }

  @override
  String aiSpecsDropped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'أُسقطت $count مواصفة مقترحة لأنها لا تطابق حقول القالب أو خياراته.',
      few:
          'أُسقطت $count مواصفات مقترحة لأنها لا تطابق حقول القالب أو خياراته.',
      two:
          'أُسقطت مواصفتان مقترحتان لأنهما لا تطابقان حقلًا في القالب أو خياراته.',
      one:
          'أُسقطت مواصفة مقترحة واحدة لأنها لا تطابق حقلًا في القالب أو خياراته.',
    );
    return '$_temp0';
  }

  @override
  String get navAiServices => 'خدمات الذكاء الاصطناعي';

  @override
  String get aiServicesBody =>
      'المزوّد والنموذج اللذان تستدعيهما كل واجهة مدعومة بالذكاء الاصطناعي، والمفتاح المستخدم.';

  @override
  String get aiProviderConfigured =>
      'يوجد مفتاح محفوظ. استبدله أدناه، أو اترك الحقل فارغًا للإبقاء عليه.';

  @override
  String get aiProviderNotConfigured =>
      'لا يوجد مفتاح محفوظ. تعتمد هذه الواجهة على مفتاح النشر، وترفض العمل إن لم يوجد.';

  @override
  String get aiProviderNameLabel => 'المزوّد';

  @override
  String get aiProviderNameUnset =>
      'اختر مزوّدًا. لن تعمل هذه الخدمة حتى يتم تعيين واحد.';

  @override
  String get aiProviderModelLabel => 'النموذج';

  @override
  String get aiProviderKeyLabel => 'مفتاح الواجهة البرمجية';

  @override
  String get aiProviderKeyHelp =>
      'الصق مفتاحًا ليحل محل المحفوظ. لا يمكن استرجاع المفتاح المحفوظ هنا ولا في أي مكان آخر.';

  @override
  String get aiProviderSaved => 'تم تحديث مزوّد الذكاء الاصطناعي.';

  @override
  String get aiProviderClear => 'إزالة المفتاح';

  @override
  String get aiProviderCleared =>
      'تمت إزالة المفتاح. تعتمد هذه الواجهة الآن على مفتاح النشر.';

  @override
  String get aiAdvisory =>
      'مكتوب آليًا وعلى سبيل الاستئناس. لا يُحفظ شيء ولا يُتخذ قرار إلا بيدك.';

  @override
  String get aiUnavailable => 'خدمات الذكاء الاصطناعي غير متاحة في هذه النسخة.';

  @override
  String get aiReviewTitle => 'مراجعة مدعومة بالذكاء الاصطناعي';

  @override
  String get aiReviewRun => 'افحص هذا الطلب';

  @override
  String get aiReviewRerun => 'افحص مرة أخرى';

  @override
  String get aiReviewNothing => 'أجاب المساعد دون أي ملاحظة تستدعي التنبيه.';

  @override
  String get aiOpportunityTitle => 'لماذا جاء هذا الترتيب';

  @override
  String get aiOpportunityRun => 'اشرح هذه الدرجة';

  @override
  String get aiOpportunityRerun => 'اشرح مرة أخرى';

  @override
  String get aiOpportunityNothing => 'أجاب المساعد دون شرح.';

  @override
  String get aiOpportunityStrengths => 'نقاط القوة';

  @override
  String get aiOpportunityRisks => 'المخاطر';

  @override
  String get aiReviewBlockTitle => 'ينصح المساعد بعدم اعتماد هذا المنتج.';

  @override
  String get aiReviewBlockBody => 'مجرد رأي. تبقى كل القرارات أدناه بين يديك.';

  @override
  String get aiSeverityInfo => 'ملاحظة';

  @override
  String get aiSeverityWarning => 'تحذير';

  @override
  String get aiSeverityError => 'خطير';

  @override
  String get aiDraftTitle => 'صياغة الحقول بالذكاء الاصطناعي';

  @override
  String get aiDraftRun => 'اقترح حقولًا';

  @override
  String get aiDraftRerun => 'اقترح من جديد';

  @override
  String get aiDraftNothing =>
      'لم يقترح المساعد أي حقل تستطيع هذه النسخة إنشاءه.';

  @override
  String get aiDraftStaged =>
      'اقتراحات غير محفوظة. تكتب «إضافة» الحقل عبر المسار نفسه الذي يستخدمه نموذج إضافة حقل.';

  @override
  String get aiDraftOptionsMissing =>
      'حقل الاختيار يحتاج خيارات ولم يُقترح أي خيار، لذا لا يمكن إضافة هذا الحقل.';

  @override
  String get aiDraftAdded => 'أُضيف الحقل إلى القالب.';

  @override
  String get aiDraftUrlsLabel => 'روابط منتجات AliExpress';

  @override
  String get aiDraftUrlsHelp =>
      'رابط واحد في كل سطر. اختياري — يؤسس الاقتراحات على منتجات فعلية بدل الاعتماد على اسم التصنيف وحده.';

  @override
  String get aiDraftUrlsFailed =>
      'تعذّرت قراءة كل هذه الروابط. تحقق منها وحاول مجددًا.';

  @override
  String aiDraftUrlsSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تعذّرت قراءة $count روابط وتم تجاوزها.',
      one: 'تعذّرت قراءة رابط واحد وتم تجاوزه.',
    );
    return '$_temp0';
  }

  @override
  String get aiDiscard => 'تجاهل';

  @override
  String get auditBody =>
      'ما قبلته قاعدة البيانات، تكتبه دوال سير العمل نفسها.';

  @override
  String get auditEmptyTitle => 'لا شيء مسجّل';

  @override
  String get auditEmptyBody => 'تظهر إجراءات المسؤولين هنا فور وقوعها.';

  @override
  String get auditUnknownActor => 'حساب محذوف';

  @override
  String get aiModelCardTitle => 'النموذج التحريري';

  @override
  String get aiModelBody =>
      'كل إجراء مساعد في محرر المنتج وشاشات المراجعة يستدعي هذا النموذج وحده عبر Firebase AI Logic. لا يوجد مفتاح لللصق: التطبيق يُثبت هويته بـ App Check.';

  @override
  String get aiModelNoKeyNote =>
      'المصادقة عبر Firebase AI Logic — لا حاجة لمفتاح واجهة برمجة لهذا النموذج.';

  @override
  String get aiModelTestFailed => 'تعذّر إكمال الاختبار:';

  @override
  String get aiModelLabel => 'نموذج Gemini';

  @override
  String get aiModelListNote =>
      'وجود النموذج في القائمة لا يعني أنه يعمل — النماذج المسحوبة تبقى مدرجة وتفشل عند أول استخدام. اختبر قبل الحفظ.';

  @override
  String get aiModelListFailed => 'تعذر قراءة قائمة النماذج.';

  @override
  String get aiModelReload => 'إعادة تحميل القائمة';

  @override
  String get aiModelTest => 'اختبار';

  @override
  String get aiModelTestPassed => 'النموذج استجاب. الإجراءات المساعدة ستعمل.';

  @override
  String get aiModelSaved =>
      'تم حفظ النموذج. الإجراءات المساعدة ستستخدمه من الآن.';

  @override
  String aiModelTokenLimits(int input, int output) {
    return '$input دخل / $output خرج';
  }

  @override
  String get navSnapshots => 'انحراف اللقطة';

  @override
  String get snapshotsBody =>
      'منتجات ابتعدت قيمها الحية على AliExpress عن اللقطة التحريرية المجمّدة. القبول ينسخ القيم الحية، والتجاهل يبقي اللقطة كما كُتبت.';

  @override
  String get snapshotsEmptyTitle => 'لا يوجد انحراف';

  @override
  String get snapshotsEmptyBody =>
      'يظهر الانحراف هنا بعد مزامنة الكتالوج القادمة.';

  @override
  String get driftFieldPrice => 'السعر';

  @override
  String get driftFieldFeedback => 'التقييم الإيجابي';

  @override
  String get driftFieldOrders => 'الطلبات خلال 30 يومًا';

  @override
  String driftChangeLine(String field, String from, String to) {
    return '$field: كان $from → $to';
  }

  @override
  String driftPercentValue(String value) {
    return '$value%';
  }

  @override
  String get driftValueUnknown => 'غير مسجّل';

  @override
  String driftDetectedAt(String time) {
    return 'رُصد في $time';
  }

  @override
  String get driftDetectedUnknown => 'وقت الرصد غير مسجّل';

  @override
  String get driftAccept => 'قبول التحديث';

  @override
  String get driftDismiss => 'تجاهل';

  @override
  String get driftAccepted => 'تم تحديث اللقطة من القيم الحية.';

  @override
  String get driftDismissed => 'تم إبقاء اللقطة التحريرية.';

  @override
  String get navPromotionCalendar => 'تقويم العروض';

  @override
  String get promotionCalendarBody =>
      'نوافذ الكوبونات والحملات التي توشك على الانتهاء، الأقرب أولًا.';

  @override
  String get promotionScopeAdministrator =>
      'كل الحملات والكوبونات في الكتالوج.';

  @override
  String get promotionScopeOwn => 'حملاتك أنت، وكوبونات المنتجات التي تملكها.';

  @override
  String get promotionFilterUpcoming => 'قادمة';

  @override
  String get promotionFilterExpired => 'منتهية';

  @override
  String get promotionFilterAll => 'الكل';

  @override
  String get promotionKindCoupon => 'كوبون';

  @override
  String get promotionKindCampaign => 'حملة';

  @override
  String get promotionKindUnrecognized => 'عنصر غير معروف';

  @override
  String get promotionExpiredBadge => 'منتهٍ';

  @override
  String promotionDaysLeft(int days) {
    return '$days يوم';
  }

  @override
  String get promotionNoEndDate => 'بلا تاريخ انتهاء';

  @override
  String promotionWindowEnds(String date) {
    return 'ينتهي في $date';
  }

  @override
  String promotionWindowEnded(String date) {
    return 'انتهى في $date';
  }

  @override
  String get promotionCodeLabel => 'الرمز';

  @override
  String get promotionCountryMissing => 'السوق غير مسجّل';

  @override
  String get promotionCurrencyMissing => 'العملة غير مسجّلة';

  @override
  String promotionTruncated(int limit) {
    return 'تُعرض أول $limit عنصر فقط.';
  }

  @override
  String get promotionCalendarEmptyTitle => 'لا شيء ينتهي بعد';

  @override
  String get promotionCalendarEmptyBody =>
      'لا توجد حملة لها تاريخ انتهاء بعد، ولم يُخزَّن أي كوبون قط. غياب الكوبونات له سبب وليس مصادفة: واجهة عروض علي إكسبريس لا تدعم أي سوق خليجي، فلا تُسأل أصلًا عن الدول التي يبيع لها هذا الكتالوج. وستظهر هنا الحملات التي تجدولها.';

  @override
  String get promotionCalendarNoCoupons =>
      'لا كوبونات هنا، ولا يُتوقع ظهورها: واجهة عروض علي إكسبريس لا تدعم أي سوق خليجي، فلا يُخزَّن شيء لهذا الجمهور. هذا التقويم يعرض نوافذ الحملات.';

  @override
  String get promotionFilterEmptyTitle => 'لا شيء في هذا العرض';

  @override
  String get promotionFilterEmptyBody =>
      'اختر «الكل» لعرض كل ما يحتويه التقويم.';

  @override
  String get navAffiliateAlerts => 'تنبيهات التسويق بالعمولة';

  @override
  String get affiliateAlertsBody =>
      'تغيّرات السعر الجوهرية (5%)، وانخفاض العمولة (نقطة مئوية واحدة)، وانتهاء العروض، وتغيّرات التوفّر المؤكدة.';

  @override
  String get affiliateAlertsEmptyTitle => 'لا توجد تنبيهات بعد';

  @override
  String get affiliateAlertsEmptyBody =>
      'تظهر التنبيهات هنا بعد مزامنة الكتالوج القادمة.';

  @override
  String get alertTypePrice => 'السعر';

  @override
  String get alertTypeCommission => 'العمولة';

  @override
  String get alertTypePromotionExpiry => 'انتهاء العرض';

  @override
  String get alertTypeAvailability => 'التوفّر';

  @override
  String get alertTypeUnknown => 'تنبيه غير معروف';

  @override
  String alertChangeLine(String before, String after) {
    return 'كان $before → $after';
  }

  @override
  String get alertValueMissing => 'غير مسجّل';

  @override
  String get navAnalytics => 'تحليلات المنتجات';

  @override
  String get analyticsBody =>
      'أي المنتجات تستحق العرض، وما الذي تستطيع قاعدة البيانات إثباته فعلاً.';

  @override
  String get analyticsViewProducts => 'المنتجات';

  @override
  String get analyticsViewCountries => 'الدول';

  @override
  String get analyticsViewOpportunities => 'الفرص';

  @override
  String get analyticsViewFunnel => 'المسار';

  @override
  String get analyticsFunnelViews => 'مشاهدات المنتج';

  @override
  String get analyticsFunnelTaps => 'النقرات الخارجية';

  @override
  String get analyticsFunnelOrders => 'الطلبات';

  @override
  String get analyticsFunnelSettled => 'الطلبات المسوّاة';

  @override
  String get analyticsFunnelEmptyTitle => 'لم يمر شيء بعد';

  @override
  String get analyticsFunnelEmptyBody =>
      'لم تُسجَّل أي مشاهدة منتج أو نقرة خارجية أو طلب خلال هذه المدة، فلا يوجد مسار لرسمه.';

  @override
  String analyticsFunnelFromPrevious(String rate) {
    return '$rate من الخطوة السابقة';
  }

  @override
  String get analyticsFunnelNoRate =>
      'لم تسجّل الخطوة السابقة شيئًا، لذلك هذه ليست نسبة.';

  @override
  String get analyticsFunnelUndercount =>
      'سجّلت هذه الخطوة أكثر من الخطوة التي قبلها، ما يعني أن الخطوة السابقة تُحصي أقل من الواقع ولا يمكن قراءة الفارق بينهما كنسبة تحوّل.';

  @override
  String get analyticsFunnelInvalid => 'طلبات غير صالحة';

  @override
  String get analyticsFunnelSourceNote =>
      'المشاهدات والنقرات من سجلات هذا التطبيق نفسه، أما الطلبات والتسوية فتأتي من سحب طلبات AliExpress، لذلك يبدأ الجانبان ويتوقفان بشكل مستقل.';

  @override
  String get analyticsFilters => 'عوامل التصفية';

  @override
  String get analyticsSort => 'الترتيب حسب';

  @override
  String get analyticsSortOrders => 'الطلبات (٣٠ يوماً)';

  @override
  String get analyticsSortGrowth => 'النمو';

  @override
  String get analyticsSortEstimatedValue => 'القيمة التقديرية';

  @override
  String get analyticsSortPriceLow => 'السعر، الأقل أولاً';

  @override
  String get analyticsSortPriceHigh => 'السعر، الأعلى أولاً';

  @override
  String get analyticsGrowthPeriod => 'المقارنة عبر';

  @override
  String get analyticsPeriodWeek => 'أسبوع';

  @override
  String get analyticsPeriodMonth => 'شهر';

  @override
  String get analyticsPeriodYear => 'سنة';

  @override
  String get analyticsMinPrice => 'أدنى سعر';

  @override
  String get analyticsMaxPrice => 'أعلى سعر';

  @override
  String get analyticsMinOrders => 'أدنى عدد طلبات';

  @override
  String get analyticsMinGrowth => 'أدنى نمو ٪';

  @override
  String get analyticsMinGrowthWarning =>
      'تحديد حد أدنى للنمو يستبعد كل منتج لم يُقَس نموه، وهو اليوم كل المنتجات.';

  @override
  String get analyticsClearFilters => 'مسح عوامل التصفية';

  @override
  String get analyticsSummary => 'ضمن هذه التصفية';

  @override
  String get analyticsTrackedProducts => 'المنتجات';

  @override
  String get analyticsOrders30d => 'الطلبات (٣٠ يوماً)';

  @override
  String get analyticsProductsWithOrders => 'لديها عدد طلبات';

  @override
  String get analyticsObservations => 'القراءات';

  @override
  String get analyticsEstimatedValue => 'القيمة التقديرية';

  @override
  String get analyticsEstimatedValueNote =>
      'تقدير: السعر الحالي مضروباً في عدد الطلبات الذي تذكره AliExpress. لم يُحصَّل أي من هذا المال.';

  @override
  String get analyticsAttributedGmv => 'المبيعات المنسوبة';

  @override
  String get analyticsAttributionUnavailable =>
      'لا يمكن ربط أي طلب بالنقرة التي أنتجته: رابط الإحالة يرسل معرّف تتبع واحداً لكل المنتجات، لذا فالمبيعات المنسوبة غير مقاسة وليست صفراً.';

  @override
  String get analyticsNotMeasured => 'غير مقاس';

  @override
  String get analyticsNoPrice => 'لا سعر';

  @override
  String get analyticsPrice => 'السعر';

  @override
  String get analyticsUntitled => 'منتج بلا عنوان';

  @override
  String get analyticsPrevious => 'السابق';

  @override
  String get analyticsNext => 'التالي';

  @override
  String get analyticsEmptyTitle => 'لا منتجات بعد';

  @override
  String get analyticsEmptyBody => 'الكتالوج فارغ، فلا شيء يمكن قياسه.';

  @override
  String get analyticsFilteredEmptyTitle => 'لا شيء يطابق هذه التصفية';

  @override
  String get analyticsFilteredEmptyBody =>
      'وسّع التصفية أو امسحها لرؤية الكتالوج مرة أخرى.';

  @override
  String get analyticsGrowthNoObservations =>
      'النمو غير مقاس: لم تُشغَّل مزامنة المنتجات قط، فلا توجد قراءة ثانية للمقارنة بها.';

  @override
  String get analyticsGrowthInsufficient =>
      'النمو غير مقاس: يوجد سجل، لكن لا توجد قراءتان تفصل بينهما فترة كاملة.';

  @override
  String get analyticsGrowthUnavailable =>
      'النمو غير مقاس لكل منتج في هذا العرض.';

  @override
  String get analyticsGapNoObservations => 'لم تُشغَّل مزامنة المنتجات قط.';

  @override
  String get analyticsGapInsufficient => 'لا يوجد سجل كافٍ للمقارنة.';

  @override
  String get analyticsGapNoOrderReadings => 'لم تسجّل أي قراءة عدد طلبات.';

  @override
  String get analyticsGapZeroBaseline => 'القراءة الأقدم لم تسجّل أي طلب.';

  @override
  String get analyticsGapNotStored =>
      'هذه القيمة غير مخزّنة في قاعدة البيانات إطلاقاً.';

  @override
  String get analyticsCountriesEmptyTitle => 'لا طلبات للتصنيف';

  @override
  String get analyticsCountriesEmptyBody =>
      'لم يُستورد أي طلب إحالة، فلا توجد دولة شحن للتجميع حسبها. هذه مهمة لم تُشغَّل، وليست سوقاً لم تشترِ.';

  @override
  String get analyticsCountryTotals => 'عبر كل الدول';

  @override
  String get analyticsOrders => 'الطلبات';

  @override
  String get analyticsUnits => 'القطع';

  @override
  String get analyticsProducts => 'المنتجات';

  @override
  String get analyticsGmv => 'المبيعات';

  @override
  String get analyticsCommission => 'العمولة';

  @override
  String get analyticsCountryUnknown => 'لا دولة مسجّلة';

  @override
  String get analyticsOpportunityEmptyTitle => 'لا شيء للترتيب بعد';

  @override
  String get analyticsOpportunityEmptyBody =>
      'لا يحمل أي منتج مكوّناً قابلاً للقياس، فلا يمكن تكوين درجة.';

  @override
  String analyticsMeasuredComponents(int measured, int total) {
    return '$measured من $total مكوّنات مقاسة';
  }

  @override
  String analyticsCountrySubtitle(int orders, int units, int products) {
    return '$orders طلب · $units قطعة · $products منتج';
  }

  @override
  String analyticsOpportunityMarket(String country, String currency) {
    return 'محسوبة لـ $country، بأسعار $currency.';
  }

  @override
  String get analyticsComponentDemand => 'الطلب';

  @override
  String get analyticsComponentMomentum => 'الزخم';

  @override
  String get analyticsComponentMonetization => 'العمولة';

  @override
  String get analyticsComponentConversion => 'التحويل';

  @override
  String get analyticsComponentMarketFit => 'ملاءمة السوق';

  @override
  String get analyticsComponentStability => 'الاستقرار';

  @override
  String get analyticsComponentUnknown => 'غير معروف';

  @override
  String analyticsPageOf(int first, int last, int total) {
    return '$first–$last من $total';
  }

  @override
  String get analyticsHistoryTitle => 'سجل المنتج';

  @override
  String get analyticsHistoryBody =>
      'ما سجّلته قاعدة البيانات عن منتج واحد عبر الزمن.';

  @override
  String get analyticsHistoryEmptyTitle => 'لا شيء مسجّل بعد';

  @override
  String get analyticsHistoryEmptyBody =>
      'لم تُؤخذ أي قراءة لهذا المنتج، فلا يوجد سجل سعر أو طلب لعرضه.';

  @override
  String get analyticsConfidence => 'تغطية السجل';

  @override
  String get analyticsConfidenceLevel => 'التغطية';

  @override
  String get analyticsConfidenceReadings => 'القراءات';

  @override
  String get analyticsConfidenceSpan => 'تمتد';

  @override
  String get analyticsConfidenceMeaning =>
      'هذا يقيس المدة التي راقبت فيها قاعدة البيانات المنتج. ولا يقول شيئاً عن جودة المنتج نفسه.';

  @override
  String get analyticsConfidenceStale => 'أحدث قراءة مضى عليها أكثر من أسبوع.';

  @override
  String get analyticsConfidenceNone => 'لا شيء';

  @override
  String get analyticsConfidenceLow => 'منخفضة';

  @override
  String get analyticsConfidenceMedium => 'متوسطة';

  @override
  String get analyticsConfidenceHigh => 'عالية';

  @override
  String get analyticsReadings => 'القراءات';

  @override
  String get analyticsLowestPrice => 'أدنى سعر مرصود';

  @override
  String get analyticsHighestPrice => 'أعلى سعر مرصود';

  @override
  String analyticsDays(int days) {
    return '$days يوماً';
  }

  @override
  String get navShopAnalytics => 'تحليلات المتاجر';

  @override
  String get shopAnalyticsBody =>
      'من أي متاجر AliExpress جُلب هذا الكتالوج، وكيف تختلف عن بعضها.';

  @override
  String get shopCommissionTitle => 'نسب العمولة';

  @override
  String get shopCommissionStandard => 'النسبة القياسية';

  @override
  String get shopCommissionRelevantMarket => 'نسبة السوق المعنية';

  @override
  String get shopCommissionHotProduct => 'نسبة المنتج الرائج';

  @override
  String get shopCommissionUnknown => 'نسبة غير معروفة';

  @override
  String get shopCommissionNotStored => 'غير مخزّنة';

  @override
  String get shopCommissionExplanation =>
      'لا تُخزَّن أي نسبة عمولة في قاعدة البيانات هذه إطلاقاً. يوجد عمود لها في لقطة السوق، لكن المهمة التي تملأ ذلك الجدول لم تكتب فيه قط، والحمولة المصدرية المجمّدة لا تحمل أي حقل عمولة. ستبقى فارغة حتى يُمنح إذن الإحالة — وهذه ليست قيمة ستوفّرها مهمة قيد التشغيل.';

  @override
  String get shopCommissionWhyThree =>
      'ثلاث نسب لا واحدة، لأن المزوّد يعاملها بشكل مختلف: نسبة السوق المعنية تحل محل النسبة القياسية في أحد عشر سوقاً، ونسبة المنتج الرائج ليست النسبة الفعلية أبداً، لأن الحمولة لا تذكر قط ما إذا كان المنتج رائجاً.';

  @override
  String get shopAnalyticsOverview => 'عبر الكتالوج';

  @override
  String get shopAnalyticsShops => 'المتاجر';

  @override
  String get shopAnalyticsWithoutShop => 'منتجات بلا متجر';

  @override
  String get shopAnalyticsWithoutShopNote =>
      'تُحسب هذه المنتجات ولا تُجمَّع: لم تذكر AliExpress متجراً لها، واختلاق متجر أسوأ من تركها خارج الصفوف أدناه.';

  @override
  String get shopAnalyticsTruncated => 'تُعرض أكثر المتاجر نشاطاً فقط.';

  @override
  String get shopAnalyticsEmptyTitle => 'لا متاجر للتجميع حسبها';

  @override
  String get shopAnalyticsEmptyBody =>
      'لا يسجّل أي منتج المتجر الذي جاء منه، فلا شيء يمكن تجميعه.';

  @override
  String get shopProducts => 'المنتجات';

  @override
  String get shopApproved => 'المعتمدة';

  @override
  String get shopOrders30d => 'الطلبات (٣٠ يوماً)';

  @override
  String get shopFeedback => 'التقييم الإيجابي';

  @override
  String get shopDrift => 'متغيّرة';

  @override
  String get shopDemandNotMeasured => 'غير مقاس';

  @override
  String get shopLowestPrice => 'الأرخص';

  @override
  String get shopHighestPrice => 'الأغلى';

  @override
  String get shopCatalogueValue => 'قيمة الرف';

  @override
  String get shopNoPrice => 'لا سعر';

  @override
  String get navReports => 'التقارير المجدولة';

  @override
  String get reportsBody => 'ملخّص دوري للكتالوج، يُرسل وفق جدول تختاره.';

  @override
  String get reportsStatus => 'جدولك';

  @override
  String get reportsNoneYet =>
      'لا يوجد لديك تقرير مجدول بعد. اختر تكراراً أدناه للبدء.';

  @override
  String get reportsState => 'الحالة';

  @override
  String get reportsActive => 'يعمل';

  @override
  String get reportsPaused => 'متوقّف';

  @override
  String get reportsNextSend => 'التقرير التالي';

  @override
  String get reportsLastSend => 'آخر تقرير';

  @override
  String get reportsNotScheduled => 'غير مجدول';

  @override
  String get reportsNeverSent => 'لم يُرسل بعد';

  @override
  String reportsTimezone(String timezone) {
    return 'الأوقات بتوقيت $timezone، وتُحسب على الخادم لتبقى صحيحة عبر تغيّرات التوقيت الصيفي.';
  }

  @override
  String get reportsSchedule => 'موعد الإرسال';

  @override
  String get reportsFrequency => 'التكرار';

  @override
  String get reportsWeekly => 'كل أسبوع';

  @override
  String get reportsMonthly => 'كل شهر، في أوّله';

  @override
  String get reportsWeekday => 'اليوم';

  @override
  String get reportsHour => 'الساعة';

  @override
  String get reportsDelivery => 'الإرسال إلى';

  @override
  String get reportsDeliveryInApp => 'الإشعارات داخل التطبيق';

  @override
  String get reportsDeliveryDevice => 'هذا الجهاز';

  @override
  String get reportsDeliveryBoth => 'كلاهما';

  @override
  String get reportsSave => 'حفظ الجدول';

  @override
  String get reportsCancel => 'إيقاف التقارير';

  @override
  String get reportsContents => 'محتوى التقرير';

  @override
  String get reportsContentsBody =>
      'أعداد الكتالوج: كم منتجاً يوجد، وكم منها معتمد، وكم ينتظر المراجعة، ومن كم متجراً جاءت.';

  @override
  String get reportsContentsGap =>
      'لا يتضمّن الأرباح. لم يُستورد أي طلب إحالة قط، فلا يوجد شيء مقاس لعرضه — والملخّص يقول ذلك بدل إرسال صف من الأصفار وفق جدول.';

  @override
  String get analyticsGapNoDemandCeiling =>
      'لا يحمل أي منتج قراءة طلب للمقارنة بها.';

  @override
  String get analyticsGapNoClicks => 'لم يُنقر على شيء، فلا توجد نسبة لحسابها.';

  @override
  String get analyticsGapNoMarketSnapshot =>
      'لا توجد لقطة سوق لهذه الدولة وهذه العملة.';

  @override
  String get editImageWithAi => 'تحرير الصورة بالذكاء الاصطناعي';

  @override
  String get editImageWithAiBody =>
      'تُضاف الصورة المحرَّرة إلى المعرض كصورة جديدة تحمل علامة واضحة. الصورة الأصلية تبقى كما هي، ولا يُحفظ شيء حتى تحفظ المسودة.';

  @override
  String get editImageInstruction => 'ما الذي تريد تغييره؟';

  @override
  String get generateImage => 'إنشاء';

  @override
  String get generatedImageLabel => 'منشأة بالذكاء الاصطناعي';

  @override
  String get generatedImageCaution =>
      'تأكد أنها ما زالت تعرض المنتج الذي سيصل إلى المتسوق.';

  @override
  String get imageGeneratedNotice =>
      'أُضيفت الصورة المنشأة إلى المعرض. احفظ المسودة للاحتفاظ بها.';

  @override
  String get imageNotAddressable =>
      'لا يوجد عنوان لهذه الصورة بعد. احفظ المسودة ثم أعد المحاولة.';

  @override
  String get warningGeneratedImage =>
      'يحتوي هذا المعرض على صورة منشأة بالذكاء الاصطناعي. تأكد أنها ما زالت تمثل المنتج الحقيقي قبل الإرسال.';

  @override
  String get navJobs => 'المهام والتشغيلات';

  @override
  String get adminJobsBody =>
      'ما سجّلته مهام الخادم، وأيّها يمكن تشغيله من هنا مرة أخرى.';

  @override
  String get jobFilterJob => 'المهمة';

  @override
  String get jobFilterAnyJob => 'كل المهام';

  @override
  String get jobFilterStatus => 'الحالة';

  @override
  String get jobFilterAnyStatus => 'كل الحالات';

  @override
  String get jobFilterFailuresOnly => 'الإخفاقات فقط';

  @override
  String get jobNeedsAttention => 'يحتاج انتباهًا';

  @override
  String get jobStatusQueued => 'في الانتظار';

  @override
  String get jobStatusRunning => 'قيد التشغيل';

  @override
  String get jobStatusSucceeded => 'نجحت';

  @override
  String get jobStatusFailed => 'فشلت';

  @override
  String get jobStatusUnknown => 'حالة غير معروفة';

  @override
  String get jobRunStalled => 'بدأت ولم تُبلغ عن انتهائها.';

  @override
  String get jobRunDuration => 'المدة';

  @override
  String get jobRunIdempotencyKey => 'مفتاح عدم التكرار';

  @override
  String get jobRunErrors => 'الأخطاء التي احتفظت بها';

  @override
  String get jobRunCursorState => 'ما سجّلته';

  @override
  String get jobRunsEmptyTitle => 'لا توجد تشغيلات مسجّلة';

  @override
  String get jobRunsEmptyBody =>
      'لم تكتب أي مهمة سجل تشغيل بعد. كل مهمة تسجّل تشغيلًا الآن باسمها الخاص، لكن مهمة cron التي لا تُطلَق إطلاقًا لا تكتب شيئًا أيضًا — لذا فبقاء هذه القائمة فارغة ليس دليلًا على أنها عملت.';

  @override
  String get jobRunsEmptyFilteredBody =>
      'لا يوجد تشغيل يطابق هذه المرشّحات. وسّعها لعرض البقية.';

  @override
  String get jobCatalogueTitle => 'كل المهام';

  @override
  String get jobCatalogueBody =>
      'المهام التي يعرفها هذا الإصدار، وكيف تُشغَّل كل واحدة منها. كل واحدة منها تكتب الآن سطرها الخاص هنا، بما فيها المعالجات الست المجدولة — لكن مهمة cron التي لا تُطلَق إطلاقًا تبقى لا تترك شيئًا، لذا فغياب السطر يعني أنها لم تعمل، لا أنها عملت بلا أخطاء.';

  @override
  String get jobRecordsRuns => 'تسجّل تشغيلًا هنا.';

  @override
  String get jobCronRecordsRunsCaveat =>
      'فقط حين تُطلَق — غياب السطر يعني أنها لم تعمل، لا أنها عملت بلا أخطاء.';

  @override
  String get jobCronOnly => 'مجدولة فقط — لا يمكن لأي عميل تشغيلها.';

  @override
  String get jobNameAliSync => 'مزامنة الكتالوج وكشف الانحراف';

  @override
  String get jobNameAliOrders => 'سحب طلبات الأفلييت';

  @override
  String get jobNameRecomputeScores => 'إعادة حساب درجات الاكتشاف';

  @override
  String get jobNameCampaignSchedule => 'تحوّلات جدولة الحملات';

  @override
  String get jobNameSavedSearchDeliveries => 'إرسال عمليات البحث المحفوظة';

  @override
  String get jobNameProductWatchlists => 'تنبيهات قوائم المتابعة';

  @override
  String get jobNameFxRefresh => 'تحديث أسعار الصرف';

  @override
  String get jobNameProviderGrantAlerts => 'تنبيهات تفويض المزوّد';

  @override
  String get jobNameAnalyticsReports => 'ملخّصات التقارير المجدولة';

  @override
  String get jobNameDataRetention => 'تنظيف الذاكرة المنتهية وسجلّ التشغيل';

  @override
  String jobRunCounts(int scanned, int changed, int skipped, int failed) {
    return 'فُحص $scanned، وتغيّر $changed، وتُخطّي $skipped، وفشل $failed.';
  }

  @override
  String jobRunSeconds(int seconds) {
    return '$seconds ث';
  }

  @override
  String get navHealth => 'سلامة النظام';

  @override
  String get adminHealthBody =>
      'الفحوصات التشغيلية التي تتطلبها المرحلة 9 — المخطط، الجداول، حداثة البيانات، وتهيئة المزوّدين — تُشغَّل على قاعدة البيانات الحية بدلًا من الملفات التي تصفها.';

  @override
  String get healthRefreshTooltip => 'تحديث';

  @override
  String healthWorstStatus(String status) {
    return 'أسوأ حالة: $status.';
  }

  @override
  String healthGeneratedAt(String when) {
    return 'أُنشئ في $when.';
  }

  @override
  String healthCounts(int ok, int warning, int failed, int unmeasurable) {
    return '$ok سليمة، $warning تحذير، $failed فاشلة، $unmeasurable غير قابلة للقياس.';
  }

  @override
  String get healthStatusOk => 'سليمة';

  @override
  String get healthStatusWarning => 'تحذير';

  @override
  String get healthStatusFailed => 'فشلت';

  @override
  String get healthStatusUnmeasurable => 'غير قابلة للقياس';

  @override
  String healthObserved(int observed) {
    return 'فُحص $observed.';
  }

  @override
  String healthItemsTruncated(int shown, int failing) {
    return 'يُعرض $shown من $failing.';
  }

  @override
  String healthUnknownCheckTitle(String key) {
    return 'فحص غير معروف ($key)';
  }

  @override
  String get healthGroupAuthorization => 'التفويض';

  @override
  String get healthGroupSchema => 'المخطط';

  @override
  String get healthGroupSchedules => 'الجداول';

  @override
  String get healthGroupData => 'البيانات';

  @override
  String get healthGroupProviders => 'المزوّدون';

  @override
  String get healthGroupOther => 'أخرى';

  @override
  String get healthEmptyChecksTitle => 'لم تُعَد أي فحوصات';

  @override
  String get healthEmptyChecksBody =>
      'أجابت system_health() بلا أي من فحوصاتها الثلاثة عشر. هذا إخفاق يجب عرضه كإخفاق، لا كقائمة فارغة.';

  @override
  String get healthRowLevelSecurityTitle => 'أمان مستوى الصف';

  @override
  String get healthRowLevelSecurityExplanation =>
      'يتأكّد أن أمان مستوى الصف مفعّل على كل جدول مكشوف عبر PostgREST.';

  @override
  String get healthPolicyWithCheckTitle =>
      'سياسات التحديث تقرن USING بـ WITH CHECK';

  @override
  String get healthPolicyWithCheckExplanation =>
      'يتأكّد أن كل سياسة تحديث تقرن شرط USING بشرط WITH CHECK، حتى لا يُحدَّث صفٌّ إلى شكل ترفضه سياسته نفسها.';

  @override
  String get healthFunctionSearchPathTitle => 'مسار بحث الدوال';

  @override
  String get healthFunctionSearchPathExplanation =>
      'يتأكّد أن كل دالة SECURITY DEFINER تثبّت مسار بحث صريحًا، حتى لا تُخدَع بمخطط يسبقها في مسار المستدعي.';

  @override
  String get healthFunctionExecuteGrantsTitle => 'صلاحيات تنفيذ الدوال';

  @override
  String get healthFunctionExecuteGrantsExplanation =>
      'يتأكّد أن صلاحية EXECUTE لأي دالة لا تتجاوز الدور الذي يحتاجها فعلًا.';

  @override
  String get healthMigrationOrderTitle => 'ترتيب الترحيلات';

  @override
  String get healthMigrationOrderExplanation =>
      'يتأكّد أن أسماء ملفات الترحيل تُرتَّب بحسب ترتيب تطبيقها الفعلي، دون أي فجوة.';

  @override
  String get healthForeignKeyIndexesTitle => 'فهارس المفاتيح الأجنبية';

  @override
  String get healthForeignKeyIndexesExplanation =>
      'يتأكّد أن كل عمود مفتاح أجنبي يحمل فهرسًا داعمًا.';

  @override
  String get healthCronSchedulesTitle => 'جداول cron';

  @override
  String get healthCronSchedulesExplanation =>
      'يتأكّد أن كل معالج مجدول ما زال له سجل في pg_cron.';

  @override
  String get healthCronExecutionTitle => 'تنفيذ cron';

  @override
  String get healthCronExecutionExplanation =>
      'يتأكّد أن كل معالج مجدول قد عمل فعلًا خلال النافذة المتوقعة له.';

  @override
  String get healthJobFailuresTitle => 'إخفاقات المهام';

  @override
  String get healthJobFailuresExplanation =>
      'يتأكّد أن سجلات job_runs الأخيرة لا تُبلغ عن إخفاقات.';

  @override
  String get healthFxFreshnessTitle => 'حداثة أسعار الصرف';

  @override
  String get healthFxFreshnessExplanation =>
      'يتأكّد أن الأسعار الثابتة والأسعار العائمة حُدِّثت خلال النافذة المتوقعة لها.';

  @override
  String get healthMarketCacheFreshnessTitle => 'حداثة ذاكرة السوق المؤقتة';

  @override
  String get healthMarketCacheFreshnessExplanation =>
      'يتأكّد أن لقطات السوق المخزَّنة حُدِّثت خلال النافذة المتوقعة لها.';

  @override
  String get healthProviderGrantTitle => 'تفويض المزوّد';

  @override
  String get healthProviderGrantExplanation =>
      'يتأكّد أنه لا يوجد تفويض مزوّد على وشك الانتهاء دون تجديد قيد التنفيذ.';

  @override
  String get healthProviderConfigurationTitle => 'تهيئة المزوّد';

  @override
  String get healthProviderConfigurationExplanation =>
      'يتأكّد أن كل مزوّد مفعّل ما زال له تهيئة مسجّلة.';

  @override
  String get csvColumnProduct => 'المنتج';

  @override
  String get csvColumnStatus => 'الحالة';

  @override
  String get csvColumnCategory => 'الفئة';

  @override
  String get csvColumnShop => 'المتجر';

  @override
  String get csvColumnGrowth => 'النمو %';

  @override
  String get csvColumnCountry => 'الدولة';

  @override
  String get csvColumnScore => 'الدرجة';

  @override
  String get csvColumnMeasuredComponents => 'المكوّنات المقيسة';

  @override
  String get csvColumnClicks => 'النقرات';

  @override
  String get csvColumnLastReading => 'آخر قراءة';

  @override
  String get csvExportPageOnly => 'يصدّر الصفوف المعروضة في هذه الصفحة.';

  @override
  String get csvShareSubjectProductAnalytics => 'تحليلات منتجات Lookta';

  @override
  String get csvShareSubjectCountryAnalytics => 'طلبات Lookta حسب الدولة';

  @override
  String get csvShareSubjectOpportunities => 'لوحة فرص Lookta';

  @override
  String get csvExport => 'تصدير CSV';

  @override
  String get csvExportEmpty => 'لا يوجد ما يُصدَّر بعد';

  @override
  String get csvExportFailed => 'تعذّرت مشاركة التصدير.';

  @override
  String get csvColumnShopName => 'المتجر';

  @override
  String get csvColumnName => 'الاسم';

  @override
  String get csvColumnCommission => 'العمولة';

  @override
  String get csvColumnObservedAt => 'وقت الرصد';

  @override
  String get csvColumnAvailability => 'التوفر';

  @override
  String get csvShareSubjectShopAnalytics => 'تحليلات متاجر Lookta';

  @override
  String get csvShareSubjectEarningsTopProducts => 'أفضل منتجات Lookta';

  @override
  String get csvShareSubjectEarningsTopCurators => 'أفضل قيّمي Lookta';

  @override
  String get csvShareSubjectEarningsFunnel => 'قمع الأداء التابع لـ Lookta';

  @override
  String get csvShareSubjectProductHistory => 'سجل منتج Lookta';

  @override
  String get imageStudioTitle => 'استوديو الصور';

  @override
  String get imageStudioOriginal => 'الأصل';

  @override
  String imageStudioVersion(int index) {
    return 'النسخة $index';
  }

  @override
  String get imageStudioUseThis => 'استخدم هذه النسخة';

  @override
  String imageStudioEditing(String version) {
    return 'التعديل على: $version';
  }

  @override
  String priceRangeSemantics(String low, String high) {
    return 'السعر من $low إلى $high';
  }

  @override
  String get priceDisplayTitle => 'أي سعر يُعرض';

  @override
  String get priceDisplayBody =>
      'أسعار هذه الخيارات مختلفة، لذا يحتاج الكتالوج إلى معرفة الرقم الذي يظهر على البطاقات وفي عوامل التصفية.';

  @override
  String get priceDisplayRange => 'نطاق';

  @override
  String get priceDisplayAverage => 'المتوسط';

  @override
  String get priceDisplayVariant => 'خيار واحد';

  @override
  String get priceDisplayPinned => 'الخيار المعتمد للسعر';

  @override
  String findCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count لقطة',
      few: '$count لقطات',
      two: 'لقطتين',
      one: 'لقطة وحدة',
      zero: 'ولا لقطة',
    );
    return '$_temp0';
  }

  @override
  String get exploreByInterest => 'تصفّح بالاهتمام';

  @override
  String get exploreCollections => 'مجموعات';

  @override
  String get exploreForYou => 'على ذوقك';

  @override
  String get exploreForYouNote => 'من اهتماماتك، ويترتّب على جوالك.';

  @override
  String get exploreForYouChange => 'عدّلها';

  @override
  String get exploreShelf => 'الرف';

  @override
  String get exploreShelfNote => 'كل اللي نشرناه';

  @override
  String get shelfTrending => 'الرائج';

  @override
  String get shelfNewest => 'الأحدث';

  @override
  String get shelfCheapest => 'الأرخص';

  @override
  String get shelfTopRated => 'الأعلى تقييمًا';

  @override
  String get surpriseMe => 'فاجئني';

  @override
  String get surpriseMeBody => 'خمس لقطات، وحدة ورا الثانية. احفظ أو عدّي.';

  @override
  String get surpriseUndo => 'رجّع آخر وحدة';

  @override
  String surpriseProgress(int at, int total) {
    return 'اللقطة $at من $total';
  }

  @override
  String get surpriseChoosing => 'نختار لك';

  @override
  String get surprisePass => 'عدّيها';

  @override
  String get surpriseLook => 'شوفها';

  @override
  String get surpriseKeep => 'احفظها';

  @override
  String get surpriseDoneFive => 'هذي الخمس';

  @override
  String get surpriseDoneFew => 'هذي لقطاتك';

  @override
  String get surpriseKeptNone => 'ما حفظت شيء. عادي، ذوقك صعب.';

  @override
  String get surpriseKeptAll => 'حفظتها كلها!';

  @override
  String surpriseKeptSome(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'حفظت $count، وموجودة في لقطاتي.',
    );
    return '$_temp0';
  }

  @override
  String surpriseKeptLabel(String title) {
    return '$title، محفوظة';
  }

  @override
  String get surpriseMoreFive => 'خمس ثانية';

  @override
  String get surpriseMoreFew => 'مرة ثانية';

  @override
  String get surpriseEnough => 'يكفي اليوم';

  @override
  String get surpriseEmptyTitle => 'ما فيه لقطات نختار منها للحين';

  @override
  String get surpriseEmptyBody => 'جرّب مرة ثانية بعد ما تتحمّل اللقطات.';

  @override
  String get savedTitle => 'لقطاتي';

  @override
  String get savedNone => 'ما حفظت شيء للحين';

  @override
  String savedOnPhone(String finds) {
    return '$finds على هالجوال';
  }

  @override
  String savedOnAccount(String finds) {
    return '$finds في حسابك';
  }

  @override
  String get savedStartTitle => 'ابدأ بلقطة وحدة';

  @override
  String get savedStartBody => 'اضغط على الإطار جنب أي شيء يعجبك، وبتلقاه هنا.';

  @override
  String get savedOpenHome => 'افتح «اكتشف»';

  @override
  String get savedPhotos => 'صور';

  @override
  String get savedList => 'قائمة وملاحظات';

  @override
  String savedMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'فيه $count لقطة محفوظة مو معروضة الحين.',
      few: 'فيه $count لقطات محفوظة مو معروضة الحين.',
      two: 'فيه لقطتين محفوظة مو معروضة الحين.',
      one: 'فيه لقطة محفوظة مو معروضة الحين.',
    );
    return '$_temp0';
  }

  @override
  String get savedHoldHint => 'اضغط مطوّلًا عشان تحطّها في لوحة';

  @override
  String get recentlyOpened => 'شفتها قبل شوي';

  @override
  String get boards => 'اللوحات';

  @override
  String get boardNew => 'لوحة جديدة';

  @override
  String get boardEmpty => 'فاضية';

  @override
  String get boardEmptyTitle => 'اللوحة فاضية';

  @override
  String get boardEmptyBody => 'افتح أي لقطة واضغط على علامة اللوحات فوق.';

  @override
  String get boardGoneTitle => 'اللوحة مو موجودة';

  @override
  String get boardGoneBody => 'انحذفت، أو تخص حساب ثاني على هالجوال.';

  @override
  String get boardDelete => 'احذف اللوحة';

  @override
  String get boardDeleted => 'انحذفت اللوحة. اللقطات باقية عندك';

  @override
  String get boardRename => 'غيّر اسم اللوحة';

  @override
  String get boardName => 'اسم اللوحة';

  @override
  String get boardCreate => 'أنشئها';

  @override
  String get boardAdd => 'اللوحات والملاحظة';

  @override
  String get boardsOnPhone => 'اللوحات والملاحظات على هالجوال بس.';

  @override
  String get boardSaveFailed => 'ما انحفظ. جرّب مرة ثانية.';

  @override
  String get notePrivate => 'ملاحظة لك وحدك';

  @override
  String get noteAdd => 'اكتب ملاحظة';

  @override
  String noteEdit(String note) {
    return 'ملاحظتك: $note. عدّلها';
  }

  @override
  String get doneAction => 'تم';

  @override
  String get undoAction => 'رجّعها';

  @override
  String get youInterestsTitle => 'وش يهمّك؟';

  @override
  String get youInterestsBody =>
      'اضغط على اللي يعجبك. يغيّر «على ذوقك» و«فاجئني» بس.';

  @override
  String get youReading => 'القراءة';

  @override
  String get youQuiet => 'هدوء';

  @override
  String get youPersonal => 'رتّب «على ذوقك» لي';

  @override
  String get youPersonalNote => 'يصير على جوالك، وما يطلع منه';

  @override
  String get youAccount => 'الحساب';

  @override
  String currencyName(String code) {
    String _temp0 = intl.Intl.selectLogic(code, {
      'SAR': 'ريال سعودي',
      'AED': 'درهم إماراتي',
      'QAR': 'ريال قطري',
      'OMR': 'ريال عماني',
      'BHD': 'دينار بحريني',
      'USD': 'دولار أمريكي',
      'EUR': 'يورو',
      'GBP': 'جنيه إسترليني',
      'other': '$code',
    });
    return '$_temp0';
  }
}
