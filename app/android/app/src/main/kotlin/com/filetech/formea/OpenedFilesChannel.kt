package com.filetech.formea

import android.app.Activity
import android.content.Intent
import android.net.Uri
import android.provider.OpenableColumns
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream
import java.io.InputStream
import kotlin.concurrent.thread

class OpenedFilesChannel(private val activity: Activity, messenger: BinaryMessenger) {
    private val channel = MethodChannel(messenger, "formea/opened_files")
    private var ready = false
    private val waiting = mutableListOf<Map<String, Any?>>()

    init {
        channel.setMethodCallHandler { call, result ->
            if (call.method != "ready") {
                result.notImplemented()
                return@setMethodCallHandler
            }
            result.success(null)
            ready = true
            waiting.forEach { channel.invokeMethod("open", it) }
            waiting.clear()
        }
    }

    fun take(intent: Intent?) {
        val uri = intent?.data ?: return
        if (intent.action != Intent.ACTION_VIEW || uri.scheme != "content") return
        if (intent.flags and Intent.FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY != 0) return
        thread(name = "opened-file") {
            val file = mapOf("name" to nameOf(uri), "bytes" to read(uri))
            activity.runOnUiThread {
                if (ready) channel.invokeMethod("open", file) else waiting.add(file)
            }
        }
    }

    private fun nameOf(uri: Uri): String {
        val columns = arrayOf(OpenableColumns.DISPLAY_NAME)
        val name = try {
            activity.contentResolver.query(uri, columns, null, null, null)?.use {
                if (it.moveToFirst()) it.getString(0) else null
            }
        } catch (e: RuntimeException) {
            null
        }
        return name ?: uri.lastPathSegment ?: ""
    }

    private fun read(uri: Uri): ByteArray? = try {
        activity.contentResolver.openInputStream(uri)?.use(::readAtMost)
    } catch (e: java.io.IOException) {
        null
    } catch (e: RuntimeException) {
        null
    }

    private fun readAtMost(input: InputStream): ByteArray? {
        val out = ByteArrayOutputStream()
        val chunk = ByteArray(64 * 1024)
        while (true) {
            val n = input.read(chunk)
            if (n < 0) return out.toByteArray()
            if (out.size() + n > MAX_BYTES) return null
            out.write(chunk, 0, n)
        }
    }

    private companion object {
        const val MAX_BYTES = 256 * 1024 * 1024
    }
}
