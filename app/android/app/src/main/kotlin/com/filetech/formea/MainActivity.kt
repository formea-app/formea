package com.filetech.formea

import android.content.Intent
import android.os.Bundle
import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.BasicMessageChannel
import io.flutter.plugin.common.StandardMessageCodec

class MainActivity : FlutterActivity() {
    private var openedFiles: OpenedFilesChannel? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        if (savedInstanceState == null) openedFiles?.take(intent)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        openedFiles?.take(intent)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        VideoEncoderChannel(flutterEngine.dartExecutor.binaryMessenger)
        WebSignInChannel(this, flutterEngine.dartExecutor.binaryMessenger)
        openedFiles = OpenedFilesChannel(this, flutterEngine.dartExecutor.binaryMessenger)
        BasicMessageChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "formea/awake",
            StandardMessageCodec.INSTANCE,
        ).setMessageHandler { on, reply ->
            if (on == true) {
                window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
            } else {
                window.clearFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
            }
            reply.reply(null)
        }
    }
}
