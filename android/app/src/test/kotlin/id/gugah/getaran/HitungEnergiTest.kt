package id.gugah.getaran

import kotlin.math.PI
import kotlin.math.sin
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

class HitungEnergiTest {
    private val laju = 16_000

    private fun energiNada(frekuensi: Double, detik: Int): FloatArray {
        val hitung = HitungEnergi(laju)
        repeat(laju * detik) { hitung.tambah(sin(2 * PI * frekuensi * it / laju).toFloat()) }
        return hitung.hasil()
    }

    @Test
    fun `satu detik menghasilkan 50 bingkai`() = assertEquals(50, energiNada(60.0, 1).size)

    @Test
    fun `nada rendah lolos dan nada tinggi diredam`() {
        val rendah = energiNada(60.0, 1).last()
        val tinggi = energiNada(1_000.0, 1).last()
        assertTrue("rendah $rendah", rendah > 0.6f)
        assertTrue("tinggi $tinggi", tinggi < rendah / 25)
    }

    @Test
    fun `analisis berhenti di 120 detik`() {
        val hitung = HitungEnergi(1_000)
        repeat(130_000) { hitung.tambah(1f) }
        assertTrue(hitung.penuh)
        assertEquals(6_000, hitung.hasil().size)
    }
}
