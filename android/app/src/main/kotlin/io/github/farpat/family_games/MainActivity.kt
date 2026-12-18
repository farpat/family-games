package io.github.farpat.family_games

import android.Manifest
import android.app.Presentation
import android.content.Context
import android.content.pm.PackageManager
import android.hardware.display.DisplayManager
import android.graphics.Color
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.view.Display
import android.view.View
import android.view.ViewGroup
import android.view.WindowManager
import io.flutter.FlutterInjector
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.android.FlutterView
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.dart.DartExecutor
import io.flutter.embedding.engine.renderer.FlutterUiDisplayListener
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var tvEngine: FlutterEngine? = null
    private var tvChannel: MethodChannel? = null
    private var presentation: TvPresentation? = null
    private var lastTvState: Any? = null
    private val handler = Handler(Looper.getMainLooper())
    private var voice: Voice? = null

    /// True while a secret word can be on the phone.
    private var secret = false
    private val clearSecure = Runnable {
        window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
    }
    private val dismissTv = Runnable { hideTv() }

    /// Hides the phone while a TV that has just been plugged in gets its board.
    private var curtain: View? = null

    private val displayListener = object : DisplayManager.DisplayListener {
        override fun onDisplayAdded(displayId: Int) = coverNewTv()
        override fun onDisplayRemoved(displayId: Int) = Unit
        override fun onDisplayChanged(displayId: Int) = Unit
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        getSystemService(DisplayManager::class.java)
            .registerDisplayListener(displayListener, handler)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // The screen is the game board on the TV: it never dims nor turns off
        // while the app is open.
        window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
        // A secret word must not show on the TV: a secure window is black
        // in screen mirroring and in screenshots. A cable TV can still show a
        // secure window, so the TV also gets its own board, below.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "family_games/secure")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "enable" -> {
                        secret = true
                        handler.removeCallbacks(clearSecure)
                        handler.removeCallbacks(dismissTv)
                        window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
                        // Answers once the flag is on screen: the word is
                        // drawn after that.
                        handler.postDelayed({ result.success(null) }, APPLY_MS)
                    }
                    "disable" -> {
                        secret = false
                        // The last frame with the word leaves the screen first.
                        handler.removeCallbacks(clearSecure)
                        handler.postDelayed(clearSecure, LEAVE_MS)
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
        // When the phone casts as a second screen, the TV gets its own board.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "family_games/tv")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "show" -> {
                        handler.removeCallbacks(dismissTv)
                        showTv(call.arguments) { result.success(null) }
                    }
                    "hide" -> {
                        handler.removeCallbacks(dismissTv)
                        handler.postDelayed(dismissTv, LEAVE_MS)
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
        // The car games are read aloud.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "family_games/voice")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "say" -> {
                        val voice = voice ?: Voice(this, handler).also { voice = it }
                        voice.say(call.arguments as String) { result.success(it) }
                    }
                    "stop" -> {
                        voice?.stop()
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
        // Qui suis-je ?: the player tilts the phone on the forehead.
        EventChannel(flutterEngine.dartExecutor.binaryMessenger, "family_games/tilt")
            .setStreamHandler(Tilt(this))
        // Devinettes: the phone hears the answer of the team that buzzed.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "family_games/ears")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    // Asks for the microphone before the game, not at the buzz.
                    "prepare" -> withMicrophone { result.success(it) }
                    "listen" -> withMicrophone { allowed ->
                        if (!allowed) return@withMicrophone result.success(null)
                        val ears = ears ?: Ears(this).also { ears = it }
                        ears.listen { result.success(it) }
                    }
                    "stop" -> {
                        ears?.stop()
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private var ears: Ears? = null
    private val waitingForMicrophone = mutableListOf<(Boolean) -> Unit>()

    private fun withMicrophone(then: (Boolean) -> Unit) {
        if (checkSelfPermission(Manifest.permission.RECORD_AUDIO) ==
            PackageManager.PERMISSION_GRANTED
        ) {
            return then(true)
        }
        waitingForMicrophone.add(then)
        if (waitingForMicrophone.size == 1) {
            requestPermissions(arrayOf(Manifest.permission.RECORD_AUDIO), MICROPHONE)
        }
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode != MICROPHONE) return
        val allowed = grantResults.firstOrNull() == PackageManager.PERMISSION_GRANTED
        val waiting = waitingForMicrophone.toList()
        waitingForMicrophone.clear()
        waiting.forEach { it(allowed) }
    }

    private fun tvDisplay(): Display? = getSystemService(DisplayManager::class.java)
        .getDisplays(DisplayManager.DISPLAY_CATEGORY_PRESENTATION)
        .firstOrNull()

    /// Calls [onCovered] once the TV shows its board, or when there is no TV.
    private fun showTv(state: Any?, onCovered: () -> Unit) {
        lastTvState = state
        val display = tvDisplay()
        if (display == null) {
            hideTv()
            return onCovered()
        }
        if (presentation?.display?.displayId == display.displayId) {
            tvChannel?.invokeMethod("state", state)
            return onCovered()
        }
        hideTv()
        var answered = false
        val answer = Runnable {
            if (!answered) {
                answered = true
                onCovered()
            }
        }
        val board = TvPresentation(this, display, tvEngine()) {
            handler.postDelayed(answer, APPLY_MS)
        }
        board.setOnDismissListener { if (presentation === board) presentation = null }
        try {
            board.show()
            presentation = board
            tvChannel?.invokeMethod("state", state)
            // The game never waits for a TV that does not answer.
            handler.postDelayed(answer, TV_TIMEOUT_MS)
        } catch (_: WindowManager.InvalidDisplayException) {
            // Unplugged in the meantime.
            answer.run()
        }
    }

    /// A TV comes while a word is on the phone: the phone goes black until
    /// the TV has its board.
    private fun coverNewTv() {
        val state = lastTvState
        if (!secret || state == null || tvDisplay() == null || presentation != null) return
        if (curtain == null) {
            curtain = View(this).also {
                it.setBackgroundColor(Color.BLACK)
                addContentView(
                    it,
                    ViewGroup.LayoutParams(
                        ViewGroup.LayoutParams.MATCH_PARENT,
                        ViewGroup.LayoutParams.MATCH_PARENT,
                    ),
                )
            }
        }
        showTv(state) {
            curtain?.let { (it.parent as? ViewGroup)?.removeView(it) }
            curtain = null
        }
    }

    override fun onStart() {
        super.onStart()
        // The board left the TV in onStop, but the word may still be here.
        coverNewTv()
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

    /// Quitting also takes the app out of the recent apps.
    override fun finish() = finishAndRemoveTask()

    override fun onStop() {
        // The TV mirrors the phone again while the app is in the background.
        hideTv()
        super.onStop()
    }

    override fun onDestroy() {
        getSystemService(DisplayManager::class.java).unregisterDisplayListener(displayListener)
        handler.removeCallbacksAndMessages(null)
        hideTv()
        voice?.release()
        voice = null
        ears?.release()
        ears = null
        tvEngine?.destroy()
        tvEngine = null
        super.onDestroy()
    }

    private companion object {
        /// Time for a window change to reach the screen.
        const val APPLY_MS = 80L

        /// Time for the last frame with the word to leave the screen.
        const val LEAVE_MS = 150L
        const val TV_TIMEOUT_MS = 2000L
        const val MICROPHONE = 1
    }
}

/// The TV window, which shows the TV engine.
private class TvPresentation(
    context: Context,
    display: Display,
    private val engine: FlutterEngine,
    private val onFirstFrame: () -> Unit,
) : Presentation(context, display) {
    private var view: FlutterView? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        window?.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
        val flutterView = FlutterView(context)
        flutterView.addOnFirstFrameRenderedListener(object : FlutterUiDisplayListener {
            override fun onFlutterUiDisplayed() = onFirstFrame()
            override fun onFlutterUiNoLongerDisplayed() = Unit
        })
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
