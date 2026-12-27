package id.gugah.dering

import android.content.Context
import android.media.AudioManager
import android.os.Handler
import android.os.Looper
import android.util.Log

/** Menahan volume alarm di tingkat tertinggi selama berdering, lalu mengembalikannya. */
class PenjagaVolume(konteks: Context) {
    private val pengelolaAudio = konteks.getSystemService(AudioManager::class.java)
    private val penunda = Handler(Looper.getMainLooper())

    val volumeSekarang get() = pengelolaAudio.getStreamVolume(AudioManager.STREAM_ALARM)

    fun jaga() {
        berhenti()
        val tertinggi = pengelolaAudio.getStreamMaxVolume(AudioManager.STREAM_ALARM)
        if (volumeSekarang != tertinggi) atur(tertinggi)
        penunda.postDelayed(::jaga, SELANG_PERIKSA_MS)
    }

    fun kembalikan(volumeSemula: Int) {
        berhenti()
        atur(volumeSemula)
    }

    fun berhenti() = penunda.removeCallbacksAndMessages(null)

    private fun atur(volume: Int) {
        try {
            pengelolaAudio.setStreamVolume(AudioManager.STREAM_ALARM, volume, 0)
        } catch (sebab: SecurityException) {
            Log.e(LABEL_LOG, "Volume alarm dikunci mode Jangan Ganggu", sebab)
        }
    }

    private companion object {
        const val LABEL_LOG = "Gugah.Volume"
        const val SELANG_PERIKSA_MS = 500L
    }
}
