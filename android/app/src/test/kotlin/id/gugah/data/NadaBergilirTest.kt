package id.gugah.data

import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

class NadaBergilirTest {
    private val daftar = List(17) { "nada$it" }

    private fun setahun(daftarId: List<String>) =
        (20_000L until 20_365L).map { NadaBergilir.pilih(daftarId, it) }

    @Test
    fun `tidak pernah sama dua hari berturut-turut`() {
        for (jumlah in 3..17) {
            assertTrue("$jumlah nada", setahun(daftar.take(jumlah)).zipWithNext().all { (a, b) -> a != b })
        }
    }

    @Test
    fun `semua nada diputar sebelum ada yang terulang`() {
        val awalPutaran = 17L * 1_200
        val satuPutaran = (0L until 17).map { NadaBergilir.pilih(daftar, awalPutaran + it) }
        assertEquals(daftar.toSet(), satuPutaran.toSet())
    }

    @Test
    fun `hari yang sama selalu memberi nada yang sama`() {
        assertEquals(setahun(daftar), setahun(daftar))
    }

    @Test
    fun `tetap berjalan walaupun hanya ada satu nada`() {
        assertEquals(setOf("nada0"), setahun(daftar.take(1)).toSet())
    }
}
