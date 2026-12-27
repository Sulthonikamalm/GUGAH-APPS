package id.gugah.getaran

import id.gugah.data.Hentakan
import id.gugah.getaran.ParameterGetar.BINGKAI_MS
import id.gugah.getaran.ParameterGetar.Kekuatan
import id.gugah.getaran.ParameterGetar.Kerapatan

/** Mengubah deret energi lagu menjadi hentakan. Bagian yang tenang diisi denyut tetap. */
class PencariHentakan(
    private val energi: FloatArray,
    private val kerapatan: Kerapatan,
    private val kekuatan: Kekuatan,
) {
    private val rataRata = rataRataBergerak()
    private val keras = persentil(PERSENTIL_KERAS)
    private val jarakMinimal = (kerapatan.jarakMinimalMs / BINGKAI_MS).toInt()
    private val terpanjang = (kekuatan.terpanjangMs / BINGKAI_MS).toInt()

    fun cari(): List<Hentakan> = isiYangKosong(if (keras > SENYAP) ikutiLagu() else emptyList())

    private fun ikutiLagu(): List<Hentakan> {
        val hasil = mutableListOf<Hentakan>()
        var awal = 0
        var masihDitahan = false
        while (awal < energi.size) {
            if (!masihDitahan && !melonjak(awal)) {
                awal++
                continue
            }
            val akhir = akhirDentuman(awal)
            hasil += hentakan(awal, akhir)
            // Dentuman yang lebih panjang dari batas diteruskan sebagai hentakan baru.
            masihDitahan = akhir - awal == terpanjang && akhir < energi.size
            awal = maxOf(akhir, awal + jarakMinimal)
        }
        return hasil
    }

    /** Hentakan bertahan selama dentumannya masih terasa, atau sampai lonjakan berikutnya. */
    private fun akhirDentuman(awal: Int): Int {
        var puncak = energi[awal]
        for (i in awal + 1 until minOf(energi.size, awal + terpanjang)) {
            if (energi[i] < puncak * BATAS_TAHAN) return i
            if (i - awal >= jarakMinimal && melonjak(i)) return i
            puncak = maxOf(puncak, energi[i])
        }
        return minOf(energi.size, awal + terpanjang)
    }

    /**
     * Lonjakan dibandingkan dengan sekitarnya, atau dengan bagian terkeras lagu. Tanpa yang kedua,
     * bagian yang keras terus-menerus tidak pernah dianggap melonjak.
     */
    private fun melonjak(i: Int): Boolean {
        val sebelum = if (i < 2) 0f else energi[i - 2]
        val cukupKeras = minOf(rataRata[i], keras * BAGIAN_KERAS) * kerapatan.ambang
        return energi[i] > keras * LANTAI &&
            energi[i] > cukupKeras &&
            energi[i] > sebelum * KENAIKAN
    }

    private fun hentakan(awal: Int, akhir: Int): Hentakan {
        var puncak = 0f
        for (i in awal until akhir) puncak = maxOf(puncak, energi[i])
        val bagian = minOf(1f, puncak / keras)
        val rentang = ParameterGetar.KEKUATAN_PENUH - kekuatan.batasBawah
        return Hentakan(
            mulaiMs = awal * BINGKAI_MS,
            durasiMs = maxOf(kekuatan.panjangMs, (akhir - awal) * BINGKAI_MS),
            kekuatan = kekuatan.batasBawah + (rentang * bagian).toInt(),
        )
    }

    private fun isiYangKosong(hentakan: List<Hentakan>): List<Hentakan> {
        val panjang = energi.size * BINGKAI_MS
        val selang =
            maxOf(kerapatan.jarakMinimalMs, kekuatan.panjangMs + ParameterGetar.JEDA_MINIMAL_MS)
        val hasil = mutableListOf<Hentakan>()
        var terisiSampai = 0L
        for (batas in hentakan.map { it.mulaiMs } + panjang) {
            if (batas - terisiSampai > ParameterGetar.KOSONG_TERLAMA_MS) {
                for (mulai in terisiSampai until batas - kekuatan.panjangMs step selang) {
                    hasil += Hentakan(mulai, kekuatan.panjangMs, kekuatan.batasBawah)
                }
            }
            val ini = hentakan.getOrNull(hentakan.binarySearchBy(batas) { it.mulaiMs }) ?: continue
            hasil += ini
            terisiSampai = ini.mulaiMs + ini.durasiMs + selang
        }
        return hasil
    }

    private fun rataRataBergerak(): FloatArray {
        val kumulatif = DoubleArray(energi.size + 1)
        for (i in energi.indices) kumulatif[i + 1] = kumulatif[i] + energi[i]
        return FloatArray(energi.size) { i ->
            val dari = maxOf(0, i - SETENGAH_DETIK)
            val sampai = minOf(energi.size, i + SETENGAH_DETIK)
            ((kumulatif[sampai] - kumulatif[dari]) / (sampai - dari)).toFloat()
        }
    }

    private fun persentil(bagian: Float): Float =
        if (energi.isEmpty()) 0f else energi.sortedArray()[((energi.size - 1) * bagian).toInt()]

    private companion object {
        const val PERSENTIL_KERAS = 0.95f
        const val SENYAP = 0.002f
        const val LANTAI = 0.10f
        const val BAGIAN_KERAS = 0.5f
        const val KENAIKAN = 1.10f
        const val BATAS_TAHAN = 0.55f
        const val SETENGAH_DETIK = 25
    }
}
