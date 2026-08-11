import { NextResponse } from 'next/server'

/**
 * Digital Asset Links, which is what makes an https link open the Android app.
 *
 * Android verifies `https://<site>/.well-known/assetlinks.json` against the
 * certificate the installed app was signed with. Until this file is served and
 * verified, every `lookta.almou.sa` link opens a browser instead of Lookta,
 * including the AliExpress authorization redirect — which is the reason the
 * app also answers to the `lookta://` scheme, which needs no origin at all.
 *
 * The fingerprint is configuration rather than a constant because it differs
 * per signing key: the Play upload key, the Play app-signing key Google
 * re-signs with, and a locally built debug artifact are three different
 * certificates, and a device only accepts the one it actually installed.
 * `LOOKTA_ANDROID_CERT_FINGERPRINTS` takes them comma-separated so a build can
 * name all of them.
 *
 * When nothing is configured this answers 404 rather than an empty statement
 * list. The two are not the same to Android: an empty list is a deliberate
 * "this origin vouches for no application", which is a worse answer than
 * silence and is cached as a refusal.
 */
export function GET() {
  const packageName =
    process.env.LOOKTA_ANDROID_PACKAGE_NAME || 'dev.lookta.lookta'
  const fingerprints = (process.env.LOOKTA_ANDROID_CERT_FINGERPRINTS || '')
    .split(',')
    .map((value) => value.trim())
    .filter((value) => value.length > 0)

  if (fingerprints.length === 0) {
    return new NextResponse('Not configured', { status: 404 })
  }

  return NextResponse.json(
    [
      {
        relation: ['delegate_permission/common.handle_all_urls'],
        target: {
          namespace: 'android_app',
          package_name: packageName,
          sha256_cert_fingerprints: fingerprints,
        },
      },
    ],
    {
      headers: {
        'content-type': 'application/json',
        // Verification runs at install time and again on demand. A short cache
        // keeps a corrected fingerprint from taking a day to take effect.
        'cache-control': 'public, max-age=300',
      },
    },
  )
}
