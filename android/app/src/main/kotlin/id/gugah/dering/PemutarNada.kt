package id.gugah.dering

import android.content.Context
import android.media.AudioAttributes
import android.media.AudioManager
import android.media.MediaPlayer
import android.util.Log
import id.gugah.R

/** Memutar nada bawaan berulang di jalur alarm. */
class PemutarNada(
    private val konteks: Context,
    private val atributAlarm: AudioAttributes,
) {
    private var pemutar: MediaPlayer? = null

    fun mulai() {
        val idSesiAudio =
            konteks.getSystemService(AudioManager::class.java).generateAudioSessionId()
        pemutar = MediaPlayer.create(konteks, R.raw.nada_bawaan, atributAlarm, idSesiAudio)
        pemutar?.apply {
            isLooping = true
            setOnErrorListener { _, jenis, rincian ->
                Log.e(LABEL_LOG, "Pemutar gagal, jenis $jenis rincian $rincian")
                true
            }
            start()
        } ?: Log.e(LABEL_LOG, "Nada bawaan tidak bisa dibuka")
    }

    fun berhenti() {
        pemutar?.release()
        pemutar = null
    }

    private companion object {
        const val LABEL_LOG = "Gugah.Nada"
    }
}
