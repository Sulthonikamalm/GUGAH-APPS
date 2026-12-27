package id.gugah.dering

import id.gugah.data.Tahap

enum class Pemicu { WAKTU_TIBA, BATAS_BUNYI, JALAN_DARURAT }

/** Tabel transisi resmi. Pasangan yang tidak tercantum ditolak dengan hasil kosong. */
object MesinTahap {
    private val transisi =
        mapOf(
            (Tahap.TERJADWAL to Pemicu.WAKTU_TIBA) to Tahap.GOYANG,
            (Tahap.GOYANG to Pemicu.BATAS_BUNYI) to Tahap.SELESAI,
            (Tahap.GOYANG to Pemicu.JALAN_DARURAT) to Tahap.SELESAI,
        )

    fun pindah(dari: Tahap, pemicu: Pemicu): Tahap? = transisi[dari to pemicu]
}
