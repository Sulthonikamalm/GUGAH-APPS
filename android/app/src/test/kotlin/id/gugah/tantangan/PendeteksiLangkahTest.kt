package id.gugah.tantangan

import id.gugah.tantangan.GerakanTiruan.Sampel
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

class PendeteksiLangkahTest {
    /** Rangkaian yang sama dengan di HP: saringan, pendeteksi, lalu penyaring curang. */
    private fun hitung(rekaman: List<Sampel>): Int {
        val saringan = SaringanGerak()
        val pendeteksi = PendeteksiLangkah()
        val penghitung = PenghitungLangkah()
        return rekaman.sumOf {
            saringan.terima(it.x, it.y, it.z, it.waktuMs)
            if (saringan.besar > PenghitungGoyangan.BATAS_KERAS) penghitung.guncangan(it.waktuMs)
            if (pendeteksi.terima(saringan.tegak, it.waktuMs)) penghitung.langkah(it.waktuMs) else 0
        }
    }

    @Test
    fun `jalan biasa 30 langkah terbaca 24 sampai 36`() {
        val jumlah = hitung(GerakanTiruan.berjalan(30, 1.8, 6.0))
        assertTrue("$jumlah", jumlah in 24..36)
    }

    @Test
    fun `jalan pelan 30 langkah terbaca 24 sampai 36`() {
        val jumlah = hitung(GerakanTiruan.berjalan(30, 1.2, 4.0))
        assertTrue("$jumlah", jumlah in 24..36)
    }

    @Test
    fun `HP diam tidak menghasilkan langkah`() = assertEquals(0, hitung(GerakanTiruan.diam(30_000)))

    @Test
    fun `HP dikocok 30 detik paling banyak lima langkah`() {
        for (hertz in listOf(1.5, 2.0, 3.0, 4.0)) {
            val jumlah = hitung(GerakanTiruan.dikocok(30_000, hertz))
            assertTrue("$hertz Hz: $jumlah", jumlah <= 5)
        }
    }
}
