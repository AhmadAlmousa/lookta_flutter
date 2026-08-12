package dev.lookta.lookta

import android.content.ActivityNotFoundException
import android.content.Intent
import android.net.Uri
import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * Hosts the Flutter UI and hands outbound links to a task of their own.
 *
 * Everything else stays in Dart. This exists only because `url_launcher`
 * calls `Activity.startActivity` with no flags, which puts the activity it
 * starts on top of Lookta's own back stack: AliExpress then opens *inside*
 * Lookta — one entry in Recents, Lookta's title on the task, and the system
 * back gesture returning to the catalogue rather than to AliExpress's own
 * screens. Lookta declares `android:taskAffinity=""`, so nothing about the
 * two apps' affinities separates them either.
 *
 * `FLAG_ACTIVITY_NEW_TASK` is what puts AliExpress in a task of its own,
 * which is where a shopper about to spend money expects to be: their session,
 * their cart, and an app they can leave and come back to without losing
 * Lookta. `FLAG_ACTIVITY_MULTIPLE_TASK` is deliberately not set, so a second
 * link joins the AliExpress task already running instead of stacking up a
 * Recents entry per product.
 */
class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            CHANNEL,
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "openInOwnTask" -> {
                    val url = call.argument<String>("url")
                    val requireApp = call.argument<Boolean>("requireApp") ?: false
                    if (url.isNullOrBlank()) {
                        result.error("invalid_url", "A URL is required.", null)
                    } else {
                        result.success(openInOwnTask(url, requireApp))
                    }
                }
                else -> result.notImplemented()
            }
        }
    }

    /**
     * Starts [url] in a task of its own, answering whether anything took it.
     *
     * With [requireApp] the browser is excluded, so an affiliate redirect that
     * only a browser can follow reports false here instead of opening one —
     * the Dart side decides what to do about that, exactly as it does when
     * `url_launcher` refuses.
     */
    private fun openInOwnTask(url: String, requireApp: Boolean): Boolean {
        val intent = Intent(Intent.ACTION_VIEW, Uri.parse(url))
            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        if (requireApp && Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            intent.addFlags(Intent.FLAG_ACTIVITY_REQUIRE_NON_BROWSER)
        }
        return try {
            startActivity(intent)
            true
        } catch (error: ActivityNotFoundException) {
            false
        }
    }

    private companion object {
        const val CHANNEL = "dev.lookta/external_link"
    }
}
