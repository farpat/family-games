package io.github.farpat.family_games

import android.content.Context
import android.media.AudioManager
import android.os.Handler
import android.speech.tts.TextToSpeech
import android.speech.tts.UtteranceProgressListener
import java.util.Locale

/// Reads one text at a time, in French. The music of the car gets quieter
/// meanwhile.
class Voice(context: Context, private val handler: Handler) {
    private enum class State { STARTING, READY, MISSING }

    private val audio = context.getSystemService(AudioManager::class.java)
    private var state = State.STARTING
    private var lastId = 0

    /// Told once when the current text is over.
    private var onDone: ((Boolean) -> Unit)? = null

    /// The text asked before the engine was ready.
    private var waiting: String? = null

    private val engine: TextToSpeech = TextToSpeech(context) { status ->
        handler.post { start(status == TextToSpeech.SUCCESS) }
    }

    private fun start(works: Boolean) {
        if (state != State.STARTING) return
        val french = works &&
            engine.setLanguage(Locale.FRANCE) >= TextToSpeech.LANG_AVAILABLE
        state = if (french) State.READY else State.MISSING
        engine.setOnUtteranceProgressListener(object : UtteranceProgressListener() {
            override fun onStart(id: String) = Unit
            override fun onDone(id: String) = end(id, true)
            override fun onStop(id: String, interrupted: Boolean) = end(id, true)
            override fun onError(id: String, code: Int) = end(id, false)

            @Deprecated("Asked by the interface")
            override fun onError(id: String) = end(id, false)
        })
        waiting?.let { speak(it) }
        waiting = null
    }

    /// [done] gets false when the phone cannot speak French.
    fun say(text: String, done: (Boolean) -> Unit) {
        finish(true)
        onDone = done
        if (state == State.STARTING) waiting = text else speak(text)
    }

    fun stop() {
        waiting = null
        engine.stop()
        finish(true)
    }

    fun release() {
        onDone = null
        waiting = null
        state = State.MISSING
        quiet(false)
        engine.shutdown()
    }

    private fun speak(text: String) {
        if (state == State.MISSING) return finish(false)
        quiet(true)
        val id = "${++lastId}"
        val asked = engine.speak(text, TextToSpeech.QUEUE_FLUSH, null, id)
        if (asked != TextToSpeech.SUCCESS) finish(false)
    }

    /// The engine answers on its own thread, also for a text already replaced.
    private fun end(id: String, said: Boolean) {
        handler.post { if (id == "$lastId") finish(said) }
    }

    private fun finish(said: Boolean) {
        val done = onDone ?: return
        onDone = null
        quiet(false)
        done(said)
    }

    @Suppress("DEPRECATION")
    private fun quiet(on: Boolean) {
        if (on) {
            audio.requestAudioFocus(
                null,
                AudioManager.STREAM_MUSIC,
                AudioManager.AUDIOFOCUS_GAIN_TRANSIENT_MAY_DUCK,
            )
        } else {
            audio.abandonAudioFocus(null)
        }
    }
}
