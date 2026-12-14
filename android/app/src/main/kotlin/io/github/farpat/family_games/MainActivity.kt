package io.github.farpat.family_games

import android.app.Presentation
import android.content.Context
import android.hardware.display.DisplayManager
import android.os.Bundle
import android.view.Display
import android.view.WindowManager
import io.flutter.FlutterInjector
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.android.FlutterView
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.dart.DartExecutor
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var tvEngine: FlutterEngine? = null
    private var tvChannel: MethodChannel? = null
    private var presentation: TvPresentation? = null
    private var lastTvState: Any? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // The screen is the game board on the TV: it never dims nor turns off
        // while the app is open.
        window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
        // A secret word must not show on the TV: a secure window is black
        // in screen mirroring and in screenshots.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "family_games/secure")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "enable" -> window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
                    "disable" -> window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
                    else -> return@setMethodCallHandler result.notImplemented()
                }
                result.success(null)
            }
        // When the phone casts as a second screen, the TV gets its own board.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "family_games/tv")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "show" -> showTv(call.arguments)
                    "hide" -> hideTv()
                    else -> return@setMethodCallHandler result.notImplemented()
                }
                result.success(null)
            }
    }

    private fun showTv(state: Any?) {
        lastTvState = state
        val display = getSystemService(DisplayManager::class.java)
            .getDisplays(DisplayManager.DISPLAY_CATEGORY_PRESENTATION)
            .firstOrNull()
        if (display == null) {
            hideTv()
            return
        }
        if (presentation?.display?.displayId != display.displayId) {
            hideTv()
            presentation = TvPresentation(this, display, tvEngine()).also {
                it.setOnDismissListener { presentation = null }
                it.show()
            }
        }
        tvChannel?.invokeMethod("state", state)
    }

    private fun hideTv() {
        presentation?.dismiss()
        presentation = null
    }

    /// One engine for the TV, started once and kept while the app runs.
    private fun tvEngine(): FlutterEngine = tvEngine ?: FlutterEngine(this).also { engine ->
        tvChannel = MethodChannel(engine.dartExecutor.binaryMessenger, "family_games/tv_state")
            .apply {
                setMethodCallHandler { call, result ->
                    if (call.method == "ready") result.success(lastTvState) else result.notImplemented()
                }
            }
        engine.dartExecutor.executeDartEntrypoint(
            DartExecutor.DartEntrypoint(
                FlutterInjector.instance().flutterLoader().findAppBundlePath(),
                "tvMain",
            ),
        )
        tvEngine = engine
    }

    override fun onStop() {
        // The TV mirrors the phone again while the app is in the background.
        hideTv()
        super.onStop()
    }

    override fun onDestroy() {
        hideTv()
        tvEngine?.destroy()
        tvEngine = null
        super.onDestroy()
    }
}

/// The TV window, which shows the TV engine.
private class TvPresentation(
    context: Context,
    display: Display,
    private val engine: FlutterEngine,
) : Presentation(context, display) {
    private var view: FlutterView? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        window?.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
        val flutterView = FlutterView(context)
        setContentView(flutterView)
        flutterView.attachToFlutterEngine(engine)
        engine.lifecycleChannel.appIsResumed()
        view = flutterView
    }

    override fun onStop() {
        view?.detachFromFlutterEngine()
        view = null
        super.onStop()
    }
}
