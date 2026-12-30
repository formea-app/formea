package com.filetech.formea

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.Intent
import android.net.Uri
import android.os.Bundle
import androidx.browser.customtabs.CustomTabsIntent
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel

class WebSignInChannel(private val activity: Activity, messenger: BinaryMessenger) {
    private val channel = MethodChannel(messenger, "formea/web_sign_in")

    init {
        current = this
        channel.setMethodCallHandler { call, result ->
            if (call.method != "open") {
                result.notImplemented()
                return@setMethodCallHandler
            }
            val url = (call.argument<String>("url"))?.let { Uri.parse(it) }
            if (url == null || url.scheme != "https") {
                result.error("bad_args", "An https url is required.", null)
                return@setMethodCallHandler
            }
            if (pending) {
                result.error("busy", "A sign-in is already open.", null)
                return@setMethodCallHandler
            }
            pending = true
            activity.startActivity(
                Intent(activity, WebSignInActivity::class.java)
                    .putExtra(EXTRA_URL, url.toString())
                    .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK),
            )
            result.success(null)
        }
    }

    fun deliver(uri: Uri) {
        if (!pending) return
        pending = false
        channel.invokeMethod("callback", uri.toString())
    }

    fun cancel(reason: String = "cancelled") {
        if (!pending) return
        pending = false
        channel.invokeMethod(reason, null)
    }

    companion object {
        var current: WebSignInChannel? = null

        var pending = false

        const val EXTRA_URL = "formea.signin.url"
        const val SCHEME = "formea"
        const val HOST = "signin"
    }
}

class WebSignInActivity : Activity() {
    private var started = false

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        started = savedInstanceState?.getBoolean(KEY_STARTED, false) ?: false
    }

    override fun onResume() {
        super.onResume()
        if (started) {
            WebSignInChannel.current?.cancel()
            finish()
            return
        }
        started = true
        val url = intent?.getStringExtra(WebSignInChannel.EXTRA_URL)?.let { Uri.parse(it) }
        if (url == null) {
            WebSignInChannel.current?.cancel("failed")
            finish()
            return
        }
        try {
            CustomTabsIntent.Builder().build().launchUrl(this, url)
        } catch (e: ActivityNotFoundException) {
            try {
                startActivity(Intent(Intent.ACTION_VIEW, url))
            } catch (e: ActivityNotFoundException) {
                WebSignInChannel.current?.cancel("failed")
                finish()
            }
        }
    }

    override fun onSaveInstanceState(outState: Bundle) {
        super.onSaveInstanceState(outState)
        outState.putBoolean(KEY_STARTED, started)
    }

    private companion object {
        const val KEY_STARTED = "started"
    }
}

class WebSignInCallbackActivity : Activity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val uri = intent?.data
        if (uri != null && uri.scheme == WebSignInChannel.SCHEME && uri.host == WebSignInChannel.HOST) {
            WebSignInChannel.current?.deliver(uri)
        }
        startActivity(
            Intent(this, WebSignInActivity::class.java)
                .addFlags(Intent.FLAG_ACTIVITY_CLEAR_TOP or Intent.FLAG_ACTIVITY_SINGLE_TOP),
        )
        finish()
    }
}
