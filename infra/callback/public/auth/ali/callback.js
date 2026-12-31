// Hands AliExpress's authorization code to the Lookta app.
//
// Nothing here exchanges the code. An administrator still presses Connect or
// Reconnect in the app, because arriving at an address is not consent.

const text = {
  en: {
    brand: 'Lookta',
    title: 'Finish connecting AliExpress',
    openBody: 'Open Lookta, then press Reconnect in settings.',
    copyBody:
      'Copy this code. In Lookta, open Settings, then Provider connections, ' +
      'paste it and press Reconnect.',
    open: 'Open Lookta',
    copy: 'Copy code',
    copied: 'Code copied.',
    copyFailed: 'Copying failed. Select the code and copy it yourself.',
    label: 'Authorization code',
    note: 'The code works once and expires within 30 minutes.',
    missingTitle: 'No code in this address',
    missingBody:
      'In Lookta, open Settings, then Provider connections, and choose ' +
      'Open authorization page.',
  },
  ar: {
    brand: 'لُقطة',
    title: 'أكمل ربط علي إكسبرس',
    openBody: 'افتح لُقطة، ثم اضغط «إعادة الاتصال» في الإعدادات.',
    copyBody:
      'انسخ هذا الرمز. في لُقطة افتح الإعدادات ثم «اتصالات المزوّدين»، ' +
      'والصق الرمز واضغط «إعادة الاتصال».',
    open: 'افتح لُقطة',
    copy: 'انسخ الرمز',
    copied: 'نُسخ الرمز.',
    copyFailed: 'تعذّر النسخ. حدّد الرمز وانسخه بنفسك.',
    label: 'رمز التفويض',
    note: 'يعمل الرمز مرة واحدة وتنتهي صلاحيته خلال 30 دقيقة.',
    missingTitle: 'لا يوجد رمز في هذا العنوان',
    missingBody:
      'في لُقطة افتح الإعدادات ثم «اتصالات المزوّدين»، واختر فتح صفحة التفويض.',
  },
}

/** The code in a query string, or null when there is none worth passing on. */
export function codeFrom(search) {
  const code = new URLSearchParams(search).get('code')?.trim() ?? ''
  return /^[\w.~+/=-]{1,2048}$/.test(code) ? code : null
}

/** The address the Android app answers without needing this site. */
export function appLink(code) {
  return `lookta://auth/ali/callback?code=${encodeURIComponent(code)}`
}

function show(page, { search, userAgent, language, clipboard }) {
  const locale = language?.toLowerCase().startsWith('ar') ? 'ar' : 'en'
  const words = text[locale]
  const code = codeFrom(search)
  const canOpen = /android/i.test(userAgent)

  page.documentElement.lang = locale
  page.documentElement.dir = locale === 'ar' ? 'rtl' : 'ltr'
  const shown = {
    ...words,
    title: code ? words.title : words.missingTitle,
    body: code
      ? (canOpen ? words.openBody : words.copyBody)
      : words.missingBody,
  }
  for (const element of page.querySelectorAll('[data-text]')) {
    element.textContent = shown[element.dataset.text]
  }
  if (!code) return

  const open = page.getElementById('open')
  const copy = page.getElementById('copy')
  const field = page.getElementById('code')
  const status = page.getElementById('status')
  open.hidden = !canOpen
  open.href = appLink(code)
  copy.classList.toggle('primary', !canOpen)
  field.value = code
  field.addEventListener('focus', () => field.select())
  copy.addEventListener('click', async () => {
    try {
      await clipboard.writeText(code)
      status.textContent = words.copied
    } catch {
      status.textContent = words.copyFailed
      field.focus()
    }
  })
  page.getElementById('actions').hidden = false
}

if (typeof document !== 'undefined') {
  show(document, {
    search: location.search,
    userAgent: navigator.userAgent,
    language: navigator.language,
    clipboard: navigator.clipboard,
  })
}
