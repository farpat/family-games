package io.github.farpat.family_games

import android.content.Context
import android.content.Intent
import android.os.Bundle
import android.speech.RecognitionListener
import android.speech.RecognizerIntent
import android.speech.SpeechRecognizer

/// Listens to one answer, in French. Gives what the phone heard, or null when
/// it heard nothing or cannot listen.
class Ears(private val context: Context) {
    private var recognizer: SpeechRecognizer? = null
    private var onHeard: ((List<String>?) -> Unit)? = null

    fun listen(heard: (List<String>?) -> Unit) {
        finish(null)
        if (!SpeechRecognizer.isRecognitionAvailable(context)) return heard(null)
        onHeard = heard
        val recognizer = recognizer ?: SpeechRecognizer.createSpeechRecognizer(context)
            .also { recognizer = it }
        recognizer.setRecognitionListener(object : RecognitionListener {
            override fun onResults(results: Bundle) = finish(
                results.getStringArrayList(SpeechRecognizer.RESULTS_RECOGNITION),
            )
            override fun onError(error: Int) = finish(null)
            override fun onReadyForSpeech(params: Bundle?) = Unit
            override fun onBeginningOfSpeech() = Unit
            override fun onRmsChanged(rmsdB: Float) = Unit
            override fun onBufferReceived(buffer: ByteArray?) = Unit
            override fun onEndOfSpeech() = Unit
            override fun onPartialResults(partialResults: Bundle?) = Unit
            override fun onEvent(eventType: Int, params: Bundle?) = Unit
        })
        recognizer.startListening(
            Intent(RecognizerIntent.ACTION_RECOGNIZE_SPEECH)
                .putExtra(
                    RecognizerIntent.EXTRA_LANGUAGE_MODEL,
                    RecognizerIntent.LANGUAGE_MODEL_FREE_FORM,
                )
                .putExtra(RecognizerIntent.EXTRA_LANGUAGE, "fr-FR")
                .putExtra(RecognizerIntent.EXTRA_MAX_RESULTS, 5),
        )
    }

    fun stop() {
        recognizer?.cancel()
        finish(null)
    }

    fun release() {
        onHeard = null
        recognizer?.destroy()
        recognizer = null
    }

    private fun finish(heard: List<String>?) {
        val done = onHeard ?: return
        onHeard = null
        done(heard)
    }
}
