package id.gugah.getaran

import id.gugah.data.Hentakan
import kotlin.math.exp
import kotlin.random.Random
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

class PencariHentakanTest {
    private fun cari(energi: FloatArray, kerapatan: Int = 4, kekuatan: Int = 3): List<Hentakan> =
        PencariHentakan(
            energi,
            ParameterGetar.kerapatan(kerapatan),
            ParameterGetar.kekuatan(kekuatan),
        ).cari()

    /** Dentuman yang meluruh setiap 500 ms, sama dengan 120 ketukan per menit. */
    private val ketukan120 = FloatArray(500) { 0.8f * exp(-(it % 25) / 4f) }

    @Test
    fun `ketukan 120 BPM menghasilkan satu hentakan per ketukan`() {
        val hentakan = cari(ketukan120)
        assertEquals((0L until 10_000 step 500).toList(), hentakan.map { it.mulaiMs })
        assertTrue(hentakan.all { it.durasiMs == 220L && it.kekuatan == 255 })
    }

    @Test
    fun `kerapatan rendah melewatkan ketukan yang terlalu dekat`() {
        val jarak = cari(ketukan120, kerapatan = 1).zipWithNext { a, b -> b.mulaiMs - a.mulaiMs }
        assertTrue("$jarak", jarak.all { it >= 1_000 })
    }

    @Test
    fun `lagu senyap tetap bergetar dengan denyut tetap`() {
        val hentakan = cari(FloatArray(500))
        assertEquals(setOf(300L), hentakan.zipWithNext { a, b -> b.mulaiMs - a.mulaiMs }.toSet())
        assertTrue(hentakan.last().mulaiMs > 9_000)
    }

    @Test
    fun `lagu bising merata tidak pernah hening lebih dari dua detik`() {
        val acak = Random(1)
        val hentakan = cari(FloatArray(1_000) { 0.5f + acak.nextFloat() * 0.05f })
        val hening = hentakan.zipWithNext { a, b -> b.mulaiMs - a.mulaiMs - a.durasiMs }
        assertTrue("$hening", hening.all { it <= 2_000 })
        assertTrue(hentakan.last().mulaiMs > 17_000)
    }

    @Test
    fun `bagian yang keras terus-menerus tetap dikenali`() {
        val hentakan = cari(FloatArray(500) { if (it % 25 < 2) 0.1f else 0.8f })
        val hening = hentakan.zipWithNext { a, b -> b.mulaiMs - a.mulaiMs - a.durasiMs }
        assertEquals(20, hentakan.size)
        assertTrue("$hening", hening.all { it <= 60 })
    }

    @Test
    fun `dentuman panjang menjadi hentakan panjang sesuai kekuatan`() {
        val energi = FloatArray(400) { if (it in 100 until 175) 0.6f else 0f }
        fun terpanjang(kekuatan: Int) = cari(energi, kekuatan = kekuatan).maxOf { it.durasiMs }
        assertEquals(1_500L, terpanjang(3))
        assertEquals(900L, terpanjang(2))
        assertEquals(240L, terpanjang(1))
    }

    @Test
    fun `hentakan lemah diberi kekuatan lebih kecil`() {
        val energi = FloatArray(400) { if (it % 50 < 5) (if (it < 100) 0.2f else 0.8f) else 0f }
        val hentakan = cari(energi, kekuatan = 1)
        assertTrue(hentakan.first().kekuatan < hentakan.last().kekuatan)
        assertTrue(hentakan.all { it.kekuatan in 120..255 })
    }
}
