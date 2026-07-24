import Link from 'next/link'

export default function NotFound() {
  return (
    <main className="not-found shell">
      <p className="eyebrow">404</p>
      <h1>هذه الصفحة غادرت الدفتر.</h1>
      <p>This page has left the folio.</p>
      <Link className="text-cta" href="/ar">العودة إلى لوكتا</Link>
    </main>
  )
}
