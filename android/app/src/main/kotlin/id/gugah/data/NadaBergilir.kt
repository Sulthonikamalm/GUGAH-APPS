package id.gugah.data

import kotlin.random.Random

/**
 * Memilih nada yang berbeda setiap hari, supaya otak tidak terbiasa dengan satu suara.
 *
 * Seperti kocokan kartu: semua nada diputar sekali dulu, baru dikocok ulang. Hasilnya hanya
 * bergantung pada tanggal, jadi nadanya tetap sama walaupun HP menyala ulang saat berdering.
 */
object NadaBergilir {
    const val ID = "bergilir"

    fun pilih(daftarId: List<String>, hariKe: Long): String {
        val putaran = Math.floorDiv(hariKe, daftarId.size.toLong())
        return kocokan(daftarId, putaran)[Math.floorMod(hariKe, daftarId.size.toLong()).toInt()]
    }

    private fun kocokan(daftarId: List<String>, putaran: Long): List<String> {
        val kini = daftarId.shuffled(Random(putaran))
        val terakhirKemarin = daftarId.shuffled(Random(putaran - 1)).last()
        // Pergantian putaran bisa mempertemukan nada yang sama dua hari berturut-turut.
        val berulang = kini.size > 2 && kini.first() == terakhirKemarin
        return if (berulang) listOf(kini[1], kini[0]) + kini.drop(2) else kini
    }
}
