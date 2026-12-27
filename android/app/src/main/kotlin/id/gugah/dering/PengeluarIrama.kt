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
        PemutarNada(atributAlarm, koleksiNada::buka, KoleksiNada.ID_CADANGAN)
    private val penggetarIrama = PenggetarIrama(konteks, atributAlarm, pemutarNada::posisiMs)
    private val lingkup = MainScope()
    private var penyusunan: Job? = null
    private var idBerbunyi: String? = null
    private var peredam = SUARA_PENUH

    /**
     * Bila nada yang sama sedang berbunyi, hanya getarannya yang diganti.
     * [waktu] menentukan nada mana yang mendapat giliran.
     */
    fun mulai(idNada: String?, waktu: Long, pengaturan: PengaturanGetar, bertahap: Boolean) {
        val id = koleksiNada.tentukan(idNada, waktu)
        if (id != idBerbunyi) {
            idBerbunyi = id
            pemutarNada.mulai(id, bertahap)
            // Alarm langsung bergetar walaupun nadanya belum selesai dianalisis.
            penggetarIrama.mulai(PenyusunPola.susun(FloatArray(0), pengaturan))
        }
        penyusunan?.cancel()
        penyusunan = lingkup.launch { penggetarIrama.gunakan(analisisNada.pola(id, pengaturan)) }
    }

    /** @param bagian volume yang tersisa. Di bawah [SUARA_PENUH] getarannya ikut berhenti. */
    fun redam(bagian: Float) {
        if (bagian == peredam || idBerbunyi == null) return
        val sudahJeda = peredam < SUARA_PENUH
        peredam = bagian
        pemutarNada.redam(bagian)
        if (bagian == SUARA_PENUH) penggetarIrama.lanjutkan() else if (!sudahJeda) penggetarIrama.jeda()
    }

    fun ketuk() = penggetarIrama.ketuk()

    fun berhenti() {
        if (idBerbunyi == null) return
        idBerbunyi = null
        peredam = SUARA_PENUH
        penyusunan?.cancel()
        penggetarIrama.berhenti()
        pemutarNada.berhenti()
    }

    companion object {
        const val SUARA_PENUH = 1f
    }
}
