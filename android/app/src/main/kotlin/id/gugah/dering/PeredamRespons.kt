package id.gugah.dering

import android.os.Handler
import android.os.Looper
import id.gugah.data.Tahap

/** Meredam alarm selama pemilik terus merespons, dan mengabarkan begitu ia berhenti. */
class PeredamRespons(
    private val pengeluarIrama: PengeluarIrama,
    private val saatBerhenti: () -> Unit,
) {
    private val penunda = Handler(Looper.getMainLooper())

    fun direspons(tahap: Tahap) {
        val redaman = REDAMAN[tahap] ?: return
        pengeluarIrama.redam(redaman.volume)
        batalkan()
        penunda.postDelayed(saatBerhenti, redaman.lamaMs)
    }

    fun bunyiPenuh() {
        batalkan()
        pengeluarIrama.redam(PengeluarIrama.SUARA_PENUH)
    }

    fun batalkan() = penunda.removeCallbacksAndMessages(null)

    /** Volume yang tersisa, dan lama menunggu sejak respons terakhir. */
    private class Redaman(val volume: Float, val lamaMs: Long)

    private companion object {
        /** Goyangan tidak meredam apa pun. Hitungan dan bola hening, karena butuh fokus. */
        val REDAMAN =
            mapOf(
                Tahap.HITUNG to Redaman(volume = 0f, lamaMs = 20_000),
                Tahap.BOLA to Redaman(volume = 0f, lamaMs = 6_000),
                Tahap.LANGKAH to Redaman(volume = 0.5f, lamaMs = 5_000),
            )
    }
}
