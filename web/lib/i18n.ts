export const locales = ['ar', 'en'] as const

export type Locale = (typeof locales)[number]

export function isLocale(value: string): value is Locale {
  return locales.includes(value as Locale)
}

const copy = {
  ar: {
    tagline: 'اختيارات قليلة، محسوبة، وتستحق مكانها.',
    explore: 'استكشف التشكيلة',
    folio: 'دفتر لوكتا',
    journal: 'مختارات يومية للبيت، المكتب، والحياة الهادئة.',
    positiveFeedback: 'تقييم إيجابي على AliExpress',
    orders: 'طلبات · 30 يوماً',
    curatorRating: 'تقييم المنسّق',
    openDeal: 'افتح العرض على AliExpress',
    dealUnavailable: 'الرابط الموثّق غير متاح الآن',
    whySelected: 'لماذا اخترناه',
    details: 'التفاصيل',
    backHome: 'العودة للرئيسية',
    unavailable: 'هذه الصفحة غير متاحة حالياً.',
    curatedBy: 'اختيار',
  },
  en: {
    tagline: 'Fewer finds. Better considered.',
    explore: 'Explore the edit',
    folio: 'The Lookta folio',
    journal: 'Daily edits for home, desk, and quieter living.',
    positiveFeedback: 'Positive feedback on AliExpress',
    orders: 'Orders · 30 days',
    curatorRating: 'Curator rating',
    openDeal: 'Open deal on AliExpress',
    dealUnavailable: 'A validated link is unavailable',
    whySelected: 'Why it made the edit',
    details: 'The details',
    backHome: 'Back home',
    unavailable: 'This page is not currently available.',
    curatedBy: 'Curated by',
  },
} satisfies Record<Locale, Record<string, string>>

export function dictionary(locale: Locale) {
  return copy[locale]
}
