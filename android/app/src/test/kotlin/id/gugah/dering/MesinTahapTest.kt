package id.gugah.dering

import id.gugah.data.Tahap
import org.junit.Assert.assertEquals
import org.junit.Test

class MesinTahapTest {
    /** Disalin dari tabel transisi resmi di PRD bagian 4. */
    private val resmi =
        """
        TERJADWAL WAKTU_TIBA GOYANG
        GOYANG TARGET_TERCAPAI LANGKAH
        LANGKAH TARGET_TERCAPAI JEDA_CEK
        JEDA_CEK JEDA_HABIS CEK_ULANG
        CEK_ULANG DIJAWAB SELESAI
        CEK_ULANG TIDAK_DIJAWAB GOYANG
        GOYANG BATAS_BUNYI SELESAI
        LANGKAH BATAS_BUNYI SELESAI
        GOYANG JALAN_DARURAT SELESAI
        LANGKAH JALAN_DARURAT SELESAI
        CEK_ULANG JALAN_DARURAT SELESAI
        """
            .trim().lines().map { it.trim().split(" ") }
            .associate { (dari, pemicu, ke) -> (dari to pemicu) to ke }

    @Test
    fun `hanya transisi resmi yang diterima dan sisanya ditolak`() {
        for (tahap in Tahap.entries) {
            for (pemicu in Pemicu.entries) {
                val hasil = MesinTahap.pindah(tahap, pemicu)?.name
                assertEquals("$tahap + $pemicu", resmi[tahap.name to pemicu.name], hasil)
            }
        }
    }
}
