package id.gugah.dering

import android.content.res.AssetFileDescriptor
import android.media.AudioAttributes
import android.media.MediaPlayer
import android.os.Handler
import android.os.Looper
import android.util.Log
import id.gugah.getaran.ParameterGetar
import java.io.IOException

/** Memutar nada berulang di jalur alarm, dengan nada cadangan saat berkasnya bermasalah. */
class PemutarNada(
    private val atributAlarm: AudioAttributes,
    private val buka: (String) -> AssetFileDescriptor,
    private val idCadangan: String,
) {
    private val penunda = Handler(Looper.getMainLooper())
    private var pemutar: MediaPlayer? = null
    private var volume = VOLUME_PENUH
    private var peredam = 1f

    /** @param bertahap menaikkan volume dari 30% ke 100% dalam 15 detik. */
    fun mulai(idNada: String, bertahap: Boolean) {
        berhenti()
        peredam = 1f
        volume = if (bertahap) VOLUME_AWAL else VOLUME_PENUH
        if (!putar(idNada)) putar(idCadangan)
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

    private fun putar(idNada: String): Boolean {
        pemutar?.release()
        val baru = MediaPlayer()
        pemutar = baru
        return try {
            baru.setAudioAttributes(atributAlarm)
            buka(idNada).use(baru::setDataSource)
            baru.isLooping = true
            baru.setVolume(volume * peredam, volume * peredam)
            baru.setOnErrorListener { _, jenis, rincian ->
                Log.e(LABEL_LOG, "Pemutar gagal, jenis $jenis rincian $rincian")
                // Dialihkan lewat antrean karena pemutar tidak boleh dilepas dari panggilannya.
                penunda.post { putar(idCadangan) }
                true
            }
            baru.prepare()
            baru.start()
            true
        } catch (sebab: IOException) {
            catatGagal(idNada, sebab)
        } catch (sebab: IllegalStateException) {
            catatGagal(idNada, sebab)
        } catch (sebab: SecurityException) {
            catatGagal(idNada, sebab)
        }
    }

    private fun catatGagal(idNada: String, sebab: Exception): Boolean {
        Log.e(LABEL_LOG, "Nada $idNada tidak bisa diputar", sebab)
        return false
    }

    fun redam(aktif: Boolean) {
        peredam = if (aktif) VOLUME_REDAM else 1f
        terapkanVolume()
    }

    private fun terapkanVolume() {
        pemutar?.setVolume(volume * peredam, volume * peredam)
    }

    private fun naikkan() {
        volume = minOf(VOLUME_PENUH, volume + KENAIKAN)
        terapkanVolume()
        if (volume < VOLUME_PENUH) penunda.postDelayed(::naikkan, SELANG_NAIK_MS)
    }

    private companion object {
        const val LABEL_LOG = "Gugah.Nada"
        const val VOLUME_AWAL = 0.3f
        const val VOLUME_PENUH = 1f
        const val VOLUME_REDAM = 0.5f
        const val LAMA_NAIK_MS = 15_000L
        const val SELANG_NAIK_MS = 500L
        const val KENAIKAN = (VOLUME_PENUH - VOLUME_AWAL) * SELANG_NAIK_MS / LAMA_NAIK_MS
    }
}
