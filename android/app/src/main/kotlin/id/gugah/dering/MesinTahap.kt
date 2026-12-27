package id.gugah.dering

import id.gugah.data.Tahap
import id.gugah.data.Tahap.CEK_ULANG
import id.gugah.data.Tahap.GOYANG
import id.gugah.data.Tahap.JEDA_CEK
import id.gugah.data.Tahap.LANGKAH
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
    private val transisi =
        mapOf(
            (TERJADWAL to WAKTU_TIBA) to GOYANG,
            (GOYANG to TARGET_TERCAPAI) to LANGKAH,
            (LANGKAH to TARGET_TERCAPAI) to JEDA_CEK,
            (JEDA_CEK to JEDA_HABIS) to CEK_ULANG,
            (CEK_ULANG to DIJAWAB) to SELESAI,
            (CEK_ULANG to TIDAK_DIJAWAB) to GOYANG,
            (GOYANG to BATAS_BUNYI) to SELESAI,
            (LANGKAH to BATAS_BUNYI) to SELESAI,
            (GOYANG to JALAN_DARURAT) to SELESAI,
            (LANGKAH to JALAN_DARURAT) to SELESAI,
            (CEK_ULANG to JALAN_DARURAT) to SELESAI,
        )

    fun pindah(dari: Tahap, pemicu: Pemicu): Tahap? = transisi[dari to pemicu]
}
