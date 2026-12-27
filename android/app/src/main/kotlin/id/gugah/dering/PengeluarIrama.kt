package id.gugah.dering

import android.content.Context
import android.media.AudioAttributes
import id.gugah.data.KoleksiNada

/** Suara dan getaran yang selalu menyala bersama, dipakai dering dan pratinjau. */
class PengeluarIrama(konteks: Context, private val koleksiNada: KoleksiNada) {
    private val atributAlarm =
        AudioAttributes.Builder()
            .setUsage(AudioAttributes.USAGE_ALARM)
            .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
            .build()
    private val pemutarNada = PemutarNada(konteks, atributAlarm, koleksiNada.cadangan)
    private val penggetarIrama = PenggetarIrama(konteks, atributAlarm)

    fun mulai(idNada: String?, bertahap: Boolean) {
        pemutarNada.mulai(koleksiNada.sumber(idNada), bertahap)
        penggetarIrama.mulai()
    }

    fun berhenti() {
        penggetarIrama.berhenti()
        pemutarNada.berhenti()
    }
}
