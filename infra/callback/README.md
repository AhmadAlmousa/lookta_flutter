# AliExpress callback page

The static page behind `https://lookta.almou.sa/auth/ali/callback`, where
AliExpress returns an administrator after approving the Dropshipping connection.
On Android it opens the app with the code filled in. Elsewhere it offers the code
to copy. It never exchanges the code: somebody still presses **Reconnect**.

It is a Cloudflare Worker with no server code, only files. Cloudflare owns the
DNS record and certificate, so do not add a record for `lookta` by hand.

```shell
node --test callback.test.mjs
npx wrangler@4.177.0 deploy
```

On a machine reached over SSH, sign in with `npx wrangler login --device`.

Every page on `almou.sa` gets a bot-check script from Cloudflare. The content
security policy blocks it here, which shows as one console error and is intended.

**When the public website is ready,** it has to serve this same path before it
takes the domain over. The address is registered with AliExpress and set as
`ALIEXPRESS_DS_REDIRECT_URI`, and the two must match exactly.
