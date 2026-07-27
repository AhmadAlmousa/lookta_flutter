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
  String get home => 'الرئيسية';

  @override
  String get explore => 'استكشف';

  @override
  String get likes => 'المحفوظات';

  @override
  String get profile => 'الحساب';

  @override
  String get search => 'بحث';

  @override
  String get navigationMenu => 'التنقل الرئيسي';

  @override
  String get searchHint => 'ابحث في المختارات، لا في ممرٍ لا ينتهي';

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
  String get guestLikesTitle => 'قائمتك الهادئة';

  @override
  String get guestLikesBody =>
      'احفظ ما يعجبك بحرية. سجّل الدخول لاحقاً فقط لمزامنة القائمة بين أجهزتك.';

  @override
  String get noLikesTitle => 'لا شيء محفوظ بعد';

  @override
  String get noLikesBody => 'اضغط علامة الحفظ على أي قطعة تريد الرجوع إليها.';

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
  String get browseTitle => 'أشياء بوجهة نظر';

  @override
  String get browseBody => 'مرشحات مفيدة، وسياق بشري، ومساحة للتفكير.';

  @override
  String get searchTitle => 'ابحث عن شيء محدد';

  @override
  String get searchBody =>
      'ابحث في المنتجات والفئات والمجموعات والمنسقين المعتمدين.';

  @override
  String get searchEmpty => 'جرّب «مصباح» أو «صوت» أو «عطر» أو «سفر».';

  @override
  String get curatorStudio => 'استوديو التنسيق';

  @override
  String get adminConsole => 'لوحة الإدارة';

  @override
  String get comingInPhase =>
      'تم ربط هذه الوجهة بالتنقل، وتكتمل مع مرحلة الخلفية الآمنة الخاصة بها.';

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
  String activeFilters(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مرشحاً نشطاً',
      few: '$count مرشحات نشطة',
      two: 'مرشحان نشطان',
      one: 'مرشح نشط واحد',
    );
    return '$_temp0';
  }

  @override
  String get editFilters => 'تعديل المرشحات';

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
  String get yourEdit => 'مختاراتك';

  @override
  String get accountLikesBody =>
      'تتم مزامنة المنتجات المحفوظة في حسابك بين الأجهزة.';

  @override
  String get likesSyncFailed =>
      'تعذّرت مزامنة التغيير، فأعدنا حالة الحفظ السابقة.';

  @override
  String get preferences => 'التفضيلات';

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
  String get savedProducts => 'المنتجات المحفوظة';

  @override
  String get savedProductsUnavailableTitle =>
      'هذه المنتجات المحفوظة لم تعد متاحة';

  @override
  String get savedProductsUnavailableBody =>
      'ربما أُلغي نشرها منذ حفظها. ستبقى قائمتك المحفوظة متزامنة بين أجهزتك عند تسجيل الدخول.';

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
      'يعمل هذا الفيديو على AliExpress وليس داخل لوكتا.';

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
      'هذا القسم مخصص للمساهمين المسجّلين في لوكتا.';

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
  String get authErrorNetwork => 'تعذّر الوصول إلى لوكتا. تحقق من اتصالك.';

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
      'يمكنك متابعة استخدام لوكتا بكلمة المرور الجديدة.';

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
      'احفظ بحثًا من شاشة البحث وستراقبه لوكتا بحثًا عن منتجات جديدة.';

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
  String get revisionHistory => 'سجل المراجعات';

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
  String get moveImageEarlier => 'تقديم';

  @override
  String get moveImageLater => 'تأخير';

  @override
  String get removeImage => 'إزالة الصورة';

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
  String get createDraftAction => 'أنشئ المسودة';

  @override
  String get draftCreated => 'أُنشئت المسودة. تابع في المحرّر.';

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
}
