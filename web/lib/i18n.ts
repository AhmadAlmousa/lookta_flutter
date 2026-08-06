export const locales = ['ar', 'en'] as const

export type Locale = (typeof locales)[number]

export function isLocale(value: string): value is Locale {
  return locales.includes(value as Locale)
}

const copy = {
  ar: {
    tagline: 'اختيارات قليلة، محسوبة، وتستحق مكانها.',
    explore: 'استكشف التشكيلة',
    folio: 'دفتر لقطة',
    journal: 'مختارات يومية للبيت، المكتب، والحياة الهادئة.',
    positiveFeedback: 'تقييم إيجابي على AliExpress',
    orders: 'طلبات · 30 يوماً',
    marketplaceRating: 'تقييم المشترين على AliExpress',
    marketplaceReviews: 'تقييماً',
    curatorRating: 'تقييم المنسّق',
    openDeal: 'افتح العرض على AliExpress',
    dealUnavailable: 'الرابط الموثّق غير متاح الآن',
    whySelected: 'لماذا اخترناه',
    details: 'التفاصيل',
    backHome: 'العودة للرئيسية',
    unavailable: 'هذه الصفحة غير متاحة حالياً.',
    curatedBy: 'اختيار',
    displayCurrency: 'عملة العرض',
    shippingCountry: 'الشحن إلى',
    highlights: 'أبرز الاستخدامات',
    prosTitle: 'ما يميزه',
    consTitle: 'ما يجدر معرفته',
    specifications: 'المواصفات',
    tags: 'الوسوم',
    relatedTitle: 'المزيد من هذا الاختيار',
    share: 'مشاركة',
    shareCopied: 'نُسخ الرابط',
    shareFailed: 'المشاركة غير متاحة الآن.',
    skipToContent: 'تخطَّ إلى المحتوى',
    emptyEdit: 'لا توجد مختارات منشورة هنا بعد.',
  },
  en: {
    tagline: 'Fewer finds. Better considered.',
    explore: 'Explore the edit',
    folio: 'The Lookta folio',
    journal: 'Daily edits for home, desk, and quieter living.',
    positiveFeedback: 'Positive feedback on AliExpress',
    orders: 'Orders · 30 days',
    marketplaceRating: 'Buyer rating on AliExpress',
    marketplaceReviews: 'reviews',
    curatorRating: 'Curator rating',
    openDeal: 'Open deal on AliExpress',
    dealUnavailable: 'A validated link is unavailable',
    whySelected: 'Why it made the edit',
    details: 'The details',
    backHome: 'Back home',
    unavailable: 'This page is not currently available.',
    curatedBy: 'Curated by',
    displayCurrency: 'Display currency',
    shippingCountry: 'Ship to',
    highlights: 'Highlights',
    prosTitle: 'What works',
    consTitle: 'Worth knowing',
    specifications: 'Specifications',
    tags: 'Tags',
    relatedTitle: 'More from this edit',
    share: 'Share',
    shareCopied: 'Link copied',
    shareFailed: 'Sharing is unavailable right now.',
    skipToContent: 'Skip to content',
    emptyEdit: 'Nothing is published here yet.',
  },
} satisfies Record<Locale, Record<string, string>>

export function dictionary(locale: Locale) {
  return copy[locale]
}
