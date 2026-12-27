package id.gugah.dering

import id.gugah.data.HasilSesi
import id.gugah.data.Tahap
import id.gugah.data.Tahap.CEK_ULANG
import id.gugah.data.Tahap.JEDA_CEK
import id.gugah.data.Tahap.SELESAI
import id.gugah.data.Tahap.TERJADWAL
import id.gugah.dering.Pemicu.BATAS_BUNYI
import id.gugah.dering.Pemicu.DIJAWAB
import id.gugah.dering.Pemicu.JALAN_DARURAT
import id.gugah.dering.Pemicu.JEDA_HABIS
import id.gugah.dering.Pemicu.TARGET_TERCAPAI
import id.gugah.dering.Pemicu.TIDAK_DIJAWAB
import id.gugah.dering.Pemicu.WAKTU_TIBA

enum class Pemicu {
    WAKTU_TIBA,
    TARGET_TERCAPAI,
    JEDA_HABIS,
    DIJAWAB,
    TIDAK_DIJAWAB,
    BATAS_BUNYI,
    JALAN_DARURAT,
}

/** Tabel transisi resmi. Pasangan yang tidak tercantum ditolak dengan hasil kosong. */
object MesinTahap {
    /** @param tantangan tantangan yang dipilih untuk alarm ini, urut pengerjaannya. */
    fun pindah(dari: Tahap, pemicu: Pemicu, tantangan: List<Tahap>): Tahap? =
        transisi(tantangan)[dari to pemicu]

    /** Catatan riwayat untuk sesi yang berakhir karena [pemicu]. */
    fun hasil(pemicu: Pemicu): HasilSesi =
        when (pemicu) {
            DIJAWAB -> HasilSesi.BANGUN
            JALAN_DARURAT -> HasilSesi.DARURAT
            else -> HasilSesi.TIDAK_TERBANGUN
        }

    private fun transisi(tantangan: List<Tahap>) = buildMap {
        put(TERJADWAL to WAKTU_TIBA, tantangan.first())
        (tantangan + JEDA_CEK).zipWithNext { ini, berikutnya ->
            put(ini to TARGET_TERCAPAI, berikutnya)
            put(ini to BATAS_BUNYI, SELESAI)
            put(ini to JALAN_DARURAT, SELESAI)
        }
        put(JEDA_CEK to JEDA_HABIS, CEK_ULANG)
        put(CEK_ULANG to DIJAWAB, SELESAI)
        put(CEK_ULANG to TIDAK_DIJAWAB, tantangan.first())
        put(CEK_ULANG to JALAN_DARURAT, SELESAI)
    }
}
