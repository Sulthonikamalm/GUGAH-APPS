package id.gugah.dering

import android.content.Context
import android.media.AudioAttributes
import id.gugah.data.KoleksiNada
import id.gugah.data.PengaturanGetar
import id.gugah.getaran.AnalisisNada
import id.gugah.getaran.PenyusunPola
import kotlinx.coroutines.Job
import kotlinx.coroutines.MainScope
import kotlinx.coroutines.launch

/** Suara dan getaran yang selalu menyala bersama, dipakai dering dan pratinjau. */
class PengeluarIrama(
    konteks: Context,
    private val koleksiNada: KoleksiNada,
    private val analisisNada: AnalisisNada,
) {
    private val atributAlarm =
        AudioAttributes.Builder()
            .setUsage(AudioAttributes.USAGE_ALARM)
            .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
            .build()
    private val pemutarNada =
        PemutarNada(konteks, atributAlarm, koleksiNada.sumber(KoleksiNada.ID_CADANGAN))
    private val penggetarIrama = PenggetarIrama(konteks, atributAlarm, pemutarNada::posisiMs)
    private val lingkup = MainScope()
    private var penyusunan: Job? = null
    private var idBerbunyi: String? = null

    /** Bila nada yang sama sedang berbunyi, hanya getarannya yang diganti. */
    fun mulai(idNada: String?, pengaturan: PengaturanGetar, bertahap: Boolean) {
        val id = idNada?.takeIf(koleksiNada::ada) ?: KoleksiNada.ID_CADANGAN
        if (id != idBerbunyi) {
            idBerbunyi = id
            pemutarNada.mulai(koleksiNada.sumber(id), bertahap)
            // Alarm langsung bergetar walaupun nadanya belum selesai dianalisis.
            penggetarIrama.mulai(PenyusunPola.susun(FloatArray(0), pengaturan))
        }
        penyusunan?.cancel()
        penyusunan = lingkup.launch { penggetarIrama.gunakan(analisisNada.pola(id, pengaturan)) }
    }

    fun berhenti() {
        idBerbunyi = null
        penyusunan?.cancel()
        penggetarIrama.berhenti()
        pemutarNada.berhenti()
    }
}
