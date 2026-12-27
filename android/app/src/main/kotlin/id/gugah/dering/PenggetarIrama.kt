package id.gugah.dering

import android.content.Context
import android.media.AudioAttributes
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.os.SystemClock
import android.os.VibrationEffect
import android.os.Vibrator
import android.os.VibratorManager
import android.util.Log
import id.gugah.getaran.ParameterGetar.JENDELA_MS
import id.gugah.getaran.PolaGetar
import kotlin.math.abs

/**
 * Menggetarkan HP mengikuti posisi suara, dikirim per jendela setengah detik.
 *
 * Sistem menghapus getaran saat layar mati, sedangkan kabarnya bisa terlambat 2 detik di HP
 * acuan. Dengan jendela pendek, getaran kembali sendiri pada jendela berikutnya.
 */
class PenggetarIrama(
    konteks: Context,
    private val atributAlarm: AudioAttributes,
    private val posisiSuaraMs: () -> Long?,
) {
    private val penggetar = ambilPenggetar(konteks)
    private val penunda = Handler(Looper.getMainLooper())
    private lateinit var pola: PolaGetar
    private var mulaiPada = 0L
    private var posisiDiharapkan: Long? = null
    private var jumlahSelisihMs = 0L
    private var jumlahJendela = 0

    fun mulai(polaAwal: PolaGetar) {
        berhenti()
        mulaiPada = SystemClock.uptimeMillis()
        gunakan(polaAwal)
        kirimJendela()
    }

    /** Mengganti pola tanpa mengulang suara. */
    fun gunakan(polaBaru: PolaGetar) {
        pola = if (penggetar.hasAmplitudeControl()) polaBaru else polaBaru.tanpaKekuatan()
    }

    fun berhenti() {
        jeda()
        if (jumlahJendela > 0) {
            Log.i(LABEL_LOG, "Selisih rata-rata dengan suara ${jumlahSelisihMs / jumlahJendela} ms")
        }
        jumlahSelisihMs = 0
        jumlahJendela = 0
    }

    fun jeda() {
        penunda.removeCallbacksAndMessages(null)
        penggetar.cancel()
        posisiDiharapkan = null
    }

    fun lanjutkan() = kirimJendela()

    /** Tiga ketukan pendek untuk meminta perhatian tanpa membunyikan alarm. */
    @Suppress("DEPRECATION")
    fun ketuk() = penggetar.vibrate(VibrationEffect.createWaveform(POLA_KETUK_MS, -1), atributAlarm)

    // Bentuk dengan AudioAttributes dipakai karena berlaku sama di semua versi sejak API 26.
    @Suppress("DEPRECATION")
    private fun kirimJendela() {
        // Posisi suara dibaca ulang setiap kali, sehingga selisih waktu tidak menumpuk.
        val posisi = posisiSuaraMs() ?: (SystemClock.uptimeMillis() - mulaiPada)
        catatSelisih(posisi)
        val ruas = pola.jendela(posisi, JENDELA_MS)
        val getaran =
            VibrationEffect.createWaveform(
                ruas.map { it.lamaMs }.toLongArray(),
                ruas.map { it.kekuatan }.toIntArray(),
                ULANG_DARI_AWAL,
            )
        penggetar.vibrate(getaran, atributAlarm)
        penunda.postDelayed(::kirimJendela, JENDELA_MS)
    }

    private fun catatSelisih(posisi: Long) {
        // Posisi yang mundur berarti nada baru saja berputar ke awal.
        posisiDiharapkan?.takeIf { posisi >= it - JENDELA_MS }?.let {
            jumlahSelisihMs += abs(posisi - it)
            jumlahJendela++
        }
        posisiDiharapkan = posisi + JENDELA_MS
    }

    private fun ambilPenggetar(konteks: Context): Vibrator =
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            konteks.getSystemService(VibratorManager::class.java).defaultVibrator
        } else {
            konteks.getSystemService(Vibrator::class.java)
        }

    private companion object {
        const val LABEL_LOG = "Gugah.Getar"

        // Sistem menolak getaran sekali jalan selama getaran alarm sebelumnya belum selesai.
        const val ULANG_DARI_AWAL = 0
        val POLA_KETUK_MS = longArrayOf(0, 250, 150, 250, 150, 250)
    }
}
