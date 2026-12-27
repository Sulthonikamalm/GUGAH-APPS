package id.gugah.getaran

import id.gugah.data.Hentakan
import id.gugah.data.PengaturanGetar
import id.gugah.data.TambahanGetar
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

class PenyusunPolaTest {
    /** Satu dentuman pada detik pertama dan kedua, dalam nada empat detik. */
    private val energi = FloatArray(200) { if (it in 50 until 60 || it in 100 until 110) 0.8f else 0f }

    private fun susun(vararg tambahan: TambahanGetar) =
        PenyusunPola.susun(energi, PengaturanGetar(4, 3, tambahan.toList())).hentakan

    private fun jeda(hentakan: List<Hentakan>) =
        hentakan.zipWithNext { a, b -> b.mulaiMs - a.mulaiMs - a.durasiMs }

    @Test
    fun `tanpa tambahan hanya berisi hentakan lagu`() {
        assertEquals(listOf(1_000L, 2_000L), susun().map { it.mulaiMs })
    }

    @Test
    fun `tambahan berulang mengisi sampai akhir nada`() {
        // Pada 1.000 dan 2.200 ms tambahannya bertumpuk dengan dentuman lagu.
        val tambahan = susun(TambahanGetar(200, 50, 100, 400)).filter { it.kekuatan == 100 }
        assertEquals(listOf(200L, 600, 1_400, 1_800, 2_600, 3_000, 3_400, 3_800), tambahan.map { it.mulaiMs })
    }

    @Test
    fun `tambahan sekali saja muncul satu kali`() {
        assertEquals(1, susun(TambahanGetar(3_000, 100, 90, null)).count { it.kekuatan == 90 })
    }

    @Test
    fun `tumpang tindih memakai kekuatan terbesar`() {
        val hentakan = susun(TambahanGetar(1_100, 400, 40, null))
        val bertumpuk = hentakan.single { it.mulaiMs == 1_100L }
        assertEquals(255, bertumpuk.kekuatan)
        assertEquals(400L, bertumpuk.durasiMs)
    }

    @Test
    fun `selalu ada jeda minimal sebelum hentakan berikutnya`() {
        val hentakan = susun(TambahanGetar(0, 1_000, 255, 200), TambahanGetar(1_010, 300, 80, null))
        assertTrue("${jeda(hentakan)}", jeda(hentakan).all { it >= ParameterGetar.JEDA_MINIMAL_MS })
        assertTrue(hentakan.all { it.mulaiMs + it.durasiMs <= 4_000 })
    }

    @Test
    fun `jendela menyambung dari akhir ke awal nada`() {
        val pola = PolaGetar(listOf(Hentakan(0, 100, 255), Hentakan(900, 100, 200)), 1_000)
        assertEquals(
            listOf(Ruas(50, 0), Ruas(100, 200), Ruas(100, 255), Ruas(250, 0)),
            pola.jendela(posisiMs = 2_850, lamaMs = 500),
        )
    }

    @Test
    fun `jendela di tengah hentakan panjang tetap bergetar`() {
        val pola = PolaGetar(listOf(Hentakan(0, 2_000, 255)), 4_000)
        assertEquals(listOf(Ruas(500, 255)), pola.jendela(700, 500))
    }

    @Test
    fun `motor tanpa kendali kekuatan membedakan lewat lama getar`() {
        val pola = PolaGetar(listOf(Hentakan(0, 200, 255), Hentakan(500, 200, 128)), 1_000)
        assertEquals(listOf(200L, 100L), pola.tanpaKekuatan().hentakan.map { it.durasiMs })
        assertTrue(pola.tanpaKekuatan().hentakan.all { it.kekuatan == 255 })
    }

    @Test
    fun `nada yang tidak terbaca tetap menghasilkan getaran`() {
        assertTrue(PenyusunPola.susun(FloatArray(0), PengaturanGetar(4, 3, emptyList())).hentakan.size > 10)
    }
}
