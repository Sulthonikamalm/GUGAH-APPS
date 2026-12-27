package id.gugah.data

import android.content.Context
import android.util.Log
import java.io.File

/** Seluruh data berada di penyimpanan terlindung perangkat, terbaca sebelum kunci dibuka. */
class PenyimpananGugah(konteks: Context) {
    private val folder = konteks.createDeviceProtectedStorageContext().filesDir
    private val berkasAlarm =
        BerkasJson<Alarm>(File(folder, "alarm.json"), PemetaJson::keJson, PemetaJson::alarm)
    private val berkasNada =
        BerkasJson<Nada>(File(folder, "nada.json"), PemetaJson::keJson, PemetaJson::nada)
    private val berkasSesi =
        BerkasJson<SesiDering>(File(folder, "sesi.json"), PemetaJson::keJson, PemetaJson::sesi)
    private val berkasRiwayat =
        BerkasJson<CatatanBangun>(File(folder, "riwayat.json"), PemetaJson::keJson, PemetaJson::catatan)

    fun berkasNada(id: String) = File(File(folder, "nada").apply { mkdirs() }, id)

    /** Hasil analisis nada. Versinya berubah bila cara menganalisisnya berubah. */
    fun berkasEnergi(id: String) = File(File(folder, "energi").apply { mkdirs() }, "$id.v1")

    fun ambilSemuaAlarm(): List<Alarm> = berkasAlarm.baca()

    /** Untuk alur dering, yang harus tetap berjalan walaupun data alarm rusak. */
    fun cariAlarm(id: String): Alarm? =
        try {
            ambilSemuaAlarm().find { it.id == id }
        } catch (rusak: DataRusak) {
            Log.e(LABEL_LOG, "Alarm $id tidak terbaca", rusak)
            null
        }

    fun simpanAlarm(alarm: Alarm) {
        val lainnya = ambilSemuaAlarm().filter { it.id != alarm.id }
        berkasAlarm.tulis((lainnya + alarm).sortedBy { it.jam * MENIT_PER_JAM + it.menit })
    }

    fun hapusAlarm(id: String) = berkasAlarm.tulis(ambilSemuaAlarm().filter { it.id != id })

    fun ambilSalinanNada(): List<Nada> = berkasNada.baca()

    fun simpanSalinanNada(daftar: List<Nada>) = berkasNada.tulis(daftar)

    fun ambilSesi(): SesiDering? = berkasSesi.bacaAtauKosong().firstOrNull()

    fun simpanSesi(sesi: SesiDering) = berkasSesi.tulis(listOf(sesi))

    fun hapusSesi() = berkasSesi.tulis(emptyList())

    fun ambilRiwayat(): List<CatatanBangun> = berkasRiwayat.bacaAtauKosong()

    fun tambahCatatan(catatan: CatatanBangun) =
        berkasRiwayat.tulis((ambilRiwayat() + catatan).takeLast(BATAS_RIWAYAT))

    private companion object {
        const val LABEL_LOG = "Gugah.Penyimpanan"
        const val MENIT_PER_JAM = 60
        const val BATAS_RIWAYAT = 90
    }
}
