package id.gugah.dering

import android.content.Context
import android.media.AudioAttributes
import android.media.MediaPlayer
import android.net.Uri
import android.os.Handler
import android.os.Looper
import android.util.Log
import id.gugah.getaran.ParameterGetar
import java.io.IOException

/** Memutar nada berulang di jalur alarm, dengan nada cadangan saat berkasnya bermasalah. */
class PemutarNada(
    private val konteks: Context,
    private val atributAlarm: AudioAttributes,
    private val cadangan: Uri,
) {
    private val penunda = Handler(Looper.getMainLooper())
    private var pemutar: MediaPlayer? = null
    private var volume = VOLUME_PENUH

    /** @param bertahap menaikkan volume dari 30% ke 100% dalam 15 detik. */
    fun mulai(sumber: Uri, bertahap: Boolean) {
        berhenti()
        volume = if (bertahap) VOLUME_AWAL else VOLUME_PENUH
        if (!putar(sumber)) putar(cadangan)
        if (bertahap) penunda.postDelayed(::naikkan, SELANG_NAIK_MS)
    }

    fun berhenti() {
        penunda.removeCallbacksAndMessages(null)
        pemutar?.release()
        pemutar = null
    }

    /** Lagu panjang diulang di batas analisis, supaya getarannya tetap cocok dengan suaranya. */
    fun posisiMs(): Long? {
        val ini = pemutar ?: return null
        if (ini.currentPosition >= ParameterGetar.BATAS_ANALISIS_MS) ini.seekTo(0)
        return ini.currentPosition.toLong()
    }

    private fun putar(sumber: Uri): Boolean {
        pemutar?.release()
        val baru = MediaPlayer()
        pemutar = baru
        return try {
            baru.setAudioAttributes(atributAlarm)
            baru.setDataSource(konteks, sumber)
            baru.isLooping = true
            baru.setVolume(volume, volume)
            baru.setOnErrorListener { _, jenis, rincian ->
                Log.e(LABEL_LOG, "Pemutar gagal, jenis $jenis rincian $rincian")
                // Dialihkan lewat antrean karena pemutar tidak boleh dilepas dari panggilannya.
                penunda.post { putar(cadangan) }
                true
            }
            baru.prepare()
            baru.start()
            true
        } catch (sebab: IOException) {
            catatGagal(sumber, sebab)
        } catch (sebab: IllegalStateException) {
            catatGagal(sumber, sebab)
        } catch (sebab: SecurityException) {
            catatGagal(sumber, sebab)
        }
    }

    private fun catatGagal(sumber: Uri, sebab: Exception): Boolean {
        Log.e(LABEL_LOG, "Nada $sumber tidak bisa diputar", sebab)
        return false
    }

    private fun naikkan() {
        volume = minOf(VOLUME_PENUH, volume + KENAIKAN)
        pemutar?.setVolume(volume, volume)
        if (volume < VOLUME_PENUH) penunda.postDelayed(::naikkan, SELANG_NAIK_MS)
    }

    private companion object {
        const val LABEL_LOG = "Gugah.Nada"
        const val VOLUME_AWAL = 0.3f
        const val VOLUME_PENUH = 1f
        const val LAMA_NAIK_MS = 15_000L
        const val SELANG_NAIK_MS = 500L
        const val KENAIKAN = (VOLUME_PENUH - VOLUME_AWAL) * SELANG_NAIK_MS / LAMA_NAIK_MS
    }
}
