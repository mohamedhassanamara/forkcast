package com.hassan.forkcast

import android.content.Intent
import android.os.Bundle
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/** The native side of the channels in lib/, as AppDelegate.swift is on iOS. */
class MainActivity : FlutterFragmentActivity() {
    private val sounds by lazy { SoundPlayer(applicationContext) }
    private val labelText = lazy { LabelText() }
    private val labels by labelText
    private var system: MethodChannel? = null

    /** What arrived from outside and has not been taken yet. */
    private var link: String? = null
    private var shared: String? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        // A restored activity still carries the intent it already handed over.
        if (savedInstanceState == null) receive(intent)
        super.onCreate(savedInstanceState)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        receive(intent)
        if (link != null || shared != null) system?.invokeMethod("arrived", null)
    }

    private fun receive(intent: Intent?) {
        // Opening the app from Recents replays the old intent.
        if (intent == null || intent.flags and Intent.FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY != 0) return
        when (intent.action) {
            Intent.ACTION_SEND -> shared = intent.getStringExtra(Intent.EXTRA_TEXT)?.takeIf { it.isNotBlank() }
            Intent.ACTION_VIEW -> if (intent.data?.scheme == "forkcast") link = intent.data?.host
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val messenger = flutterEngine.dartExecutor.binaryMessenger
        MethodChannel(messenger, "forkcast/sound").setMethodCallHandler { call, result ->
            val name = call.argument<String>("name")
            if (call.method == "play" && name != null) {
                sounds.play(name, call.argument<Double>("volume") ?: 1.0)
                result.success(null)
            } else {
                result.notImplemented()
            }
        }
        MethodChannel(messenger, "forkcast/label").setMethodCallHandler { call, result ->
            val photo = call.argument<ByteArray>("photo")
            if (call.method == "read" && photo != null) {
                labels.read(photo, { result.success(it) }, { result.error("unreadable", it.message, null) })
            } else {
                result.notImplemented()
            }
        }
        system = MethodChannel(messenger, "forkcast/system").apply {
            setMethodCallHandler { call, result ->
                when (call.method) {
                    "take" -> {
                        result.success(mapOf("link" to link, "shared" to shared))
                        link = null
                        shared = null
                    }
                    "publish", "clear" -> {
                        DayWidget.publish(applicationContext, call.arguments as? String)
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
        }
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        system = null
        super.cleanUpFlutterEngine(flutterEngine)
    }

    override fun onDestroy() {
        sounds.release()
        if (labelText.isInitialized()) labelText.value.close()
        super.onDestroy()
    }
}
