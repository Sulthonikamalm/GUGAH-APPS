package id.gugah.dering

import android.content.Context
import android.media.AudioAttributes
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.os.VibrationEffect
import android.os.Vibrator
import android.os.VibratorManager

/**
 * Menggetarkan HP dengan pola tetap yang dikirim per jendela setengah detik.
 *
 * Sistem menghapus getaran saat layar mati, sedangkan kabarnya bisa terlambat 2 detik di HP
 * acuan. Dengan jendela pendek, getaran kembali sendiri pada jendela berikutnya.
 */
class PenggetarIrama(konteks: Context, private val atributAlarm: AudioAttributes) {
    private val penggetar = ambilPenggetar(konteks)
    private val penunda = Handler(Looper.getMainLooper())
    private var urutan = 0

    // Ketukan halus makin rapat, hening sekejap, lalu getar penuh sekitar 2 detik.
    private val ledakan =
        listOf(ketukan(4), ketukan(6), ketukan(10), jendela(0, 400, 100)) +
            List(4) { jendela(JENDELA_MS) }

    // Hentakan panjang berirama yang hampir tidak putus selama 4 detik.
    private val gemuruh =
        List(4) { listOf(jendela(355, 20, 125), jendela(230, 20, 230, 20)) }.flatten()

    private val pola = ledakan + gemuruh

    fun mulai() {
        berhenti()
        urutan = 0
        kirimJendela()
    }

    fun berhenti() {
        penunda.removeCallbacksAndMessages(null)
        penggetar.cancel()
    }

    // Bentuk dengan AudioAttributes dipakai karena berlaku sama di semua versi sejak API 26.
    @Suppress("DEPRECATION")
    private fun kirimJendela() {
        penggetar.vibrate(pola[urutan], atributAlarm)
        urutan = (urutan + 1) % pola.size
        penunda.postDelayed(::kirimJendela, JENDELA_MS)
    }

    /** Ketukan pendek yang tersebar rata dalam satu jendela. */
    private fun ketukan(jumlah: Int): VibrationEffect {
        val jeda = JENDELA_MS / jumlah - KETUKAN_MS
        return jendela(*LongArray(jumlah * 2) { if (it % 2 == 0) KETUKAN_MS else jeda })
    }

    /**
     * Lama getar dan diam bergantian, selalu dimulai dari getar. Dibuat berulang karena sistem
     * menolak getaran sekali jalan selama getaran alarm sebelumnya belum selesai.
     */
    private fun jendela(vararg durasiMs: Long): VibrationEffect =
        VibrationEffect.createWaveform(
            durasiMs,
            IntArray(durasiMs.size) { if (it % 2 == 0) KEKUATAN_PENUH else 0 },
            ULANG_DARI_AWAL,
        )

    private fun ambilPenggetar(konteks: Context): Vibrator =
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            konteks.getSystemService(VibratorManager::class.java).defaultVibrator
        } else {
            konteks.getSystemService(Vibrator::class.java)
        }

    private companion object {
        const val JENDELA_MS = 500L
        const val KETUKAN_MS = 20L
        const val KEKUATAN_PENUH = 255
        const val ULANG_DARI_AWAL = 0
    }
}
