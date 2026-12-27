package id.gugah.dering

import id.gugah.data.Tahap
import org.junit.Assert.assertEquals
import org.junit.Test

class MesinTahapTest {
    private val resmi =
        mapOf(
            (Tahap.TERJADWAL to Pemicu.WAKTU_TIBA) to Tahap.GOYANG,
            (Tahap.GOYANG to Pemicu.BATAS_BUNYI) to Tahap.SELESAI,
            (Tahap.GOYANG to Pemicu.JALAN_DARURAT) to Tahap.SELESAI,
        )

    @Test
    fun `hanya transisi resmi yang diterima dan sisanya ditolak`() {
        for (tahap in Tahap.entries) {
            for (pemicu in Pemicu.entries) {
                assertEquals("$tahap + $pemicu", resmi[tahap to pemicu], MesinTahap.pindah(tahap, pemicu))
            }
        }
    }
}
