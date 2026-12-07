package com.example.payspeaker

import android.content.Context
import android.media.AudioManager
import android.speech.tts.TextToSpeech
import java.util.Locale

object PaymentSpeaker {
    private var tts: TextToSpeech? = null
    private var ready = false

    fun init(context: Context) {
        if (tts != null) return
        tts = TextToSpeech(context.applicationContext) { status ->
            ready = status == TextToSpeech.SUCCESS
            if (ready) {
                val engine = tts ?: return@TextToSpeech
                val pe = Locale("es", "PE")
                val result = engine.setLanguage(pe)
                if (result == TextToSpeech.LANG_MISSING_DATA || result == TextToSpeech.LANG_NOT_SUPPORTED) {
                    engine.setLanguage(Locale("es", "ES"))
                }
            }
        }
    }

    fun speak(context: Context, payerName: String, amount: Double) {
        init(context)
        val settings = CaptureBridge.settings
        if (!settings.live) return

        if (settings.forceMaxVolume) {
            val audio = context.getSystemService(Context.AUDIO_SERVICE) as AudioManager
            val max = audio.getStreamMaxVolume(AudioManager.STREAM_MUSIC)
            audio.setStreamVolume(AudioManager.STREAM_MUSIC, max, 0)
        }

        val engine = tts ?: return
        engine.setSpeechRate(settings.speechRate.toFloat())
        engine.setPitch(1.0f)
        val spokenName = payerName.replace("*", "").replace(Regex("""\s+"""), " ").trim()
        engine.speak(phrase(spokenName, amount, settings.phraseId), TextToSpeech.QUEUE_FLUSH, null, "pay-${System.currentTimeMillis()}")
    }

    private fun phrase(name: String, amount: Double, phraseId: String): String {
        val spoken = spokenAmount(amount)
        return when (phraseId) {
            "yapeo" -> "Yapeo recibido de $name, $spoken"
            "abono" -> "Abono confirmado: $spoken de $name"
            else -> "Pago recibido de $name por $spoken"
        }
    }

    private fun spokenAmount(amount: Double): String {
        val totalCents = Math.round(amount * 100.0).toInt()
        val soles = totalCents / 100
        val cents = totalCents % 100
        if (soles == 0) return "$cents céntimos"
        val solesText = if (soles == 1) "1 sol" else "$soles soles"
        return if (cents == 0) solesText else "$solesText con $cents céntimos"
    }
}
