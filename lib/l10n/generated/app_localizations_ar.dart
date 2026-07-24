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
  String get dealActionUnavailable =>
      'روابط AliExpress المباشرة غير متاحة بعد.';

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
}
