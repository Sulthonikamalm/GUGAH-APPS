package id.gugah.tantangan

import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

class PenghitungLangkahTest {
    private fun hitung(waktuLangkah: List<Long>, guncangan: List<Long> = emptyList()): Int {
        val penghitung = PenghitungLangkah()
        val kejadian = waktuLangkah.map { it to false } + guncangan.map { it to true }
        return kejadian.sortedBy { it.first }.sumOf { (waktu, terguncang) ->
            if (terguncang) 0.also { penghitung.guncangan(waktu) } else penghitung.langkah(waktu)
        }
    }

    @Test
    fun `tiga puluh langkah biasa dihitung tiga puluh`() {
        // Selang langkah manusia tidak pernah persis sama.
        val waktu = (0 until 30).runningFold(0L) { lalu, i -> lalu + 520 + (i * 37) % 90 }.take(30)
        assertEquals(30, hitung(waktu))
    }

    @Test
    fun `HP dikocok selama 30 detik paling banyak lima langkah`() {
        val palsu = (0L until 30_000 step 500).toList()
        val guncangan = (0L until 30_000 step 330).toList()
        assertTrue(hitung(palsu, guncangan) <= 5)
    }

    @Test
    fun `langkah yang terlalu rapat diabaikan`() =
        assertEquals(0, hitung((0L until 6_000 step 100).toList()))

    @Test
    fun `gerakan sesekali tanpa irama tidak dihitung`() =
        assertEquals(0, hitung(listOf(0L, 400, 2_600, 3_000, 6_000, 9_000, 9_500, 12_000)))

    @Test
    fun `berhenti sebentar lalu berjalan lagi tetap dihitung`() {
        val sebelum = List(10) { it * 550L }
        val sesudah = List(10) { 12_000 + it * 550L }
        assertEquals(20, hitung(sebelum + sesudah))
    }
}
