package id.gugah.tantangan

import id.gugah.tantangan.GerakanTiruan.Sampel
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

class PenghitungGoyanganTest {
    private fun hitung(rekaman: List<Sampel>): Int {
        val saringan = SaringanGerak()
        val penghitung = PenghitungGoyangan()
        return rekaman.count {
            saringan.terima(it.x, it.y, it.z, it.waktuMs)
            penghitung.terima(saringan.besar, it.waktuMs)
        }
    }

    @Test
    fun `ayunan keras tiga kali per detik dihitung satu per satu`() {
        val jumlah = hitung(GerakanTiruan.dikocok(10_000, 3.0))
        assertTrue("$jumlah", jumlah in 28..32)
    }

    @Test
    fun `HP yang hanya bergetar di atas meja menghasilkan nol`() =
        assertEquals(0, hitung(GerakanTiruan.bergetarDiMeja(30_000)))

    @Test
    fun `berjalan biasa bukan goyangan`() =
        assertEquals(0, hitung(GerakanTiruan.berjalan(40, 1.8, 6.0)))

    @Test
    fun `dua puncak yang terlalu rapat dihitung satu`() {
        val penghitung = PenghitungGoyangan()
        val puncak = listOf(0L to 15f, 60L to 2f, 120L to 15f, 180L to 2f, 400L to 15f)
        assertEquals(2, puncak.count { (waktu, gerak) -> penghitung.terima(gerak, waktu) })
    }
}
