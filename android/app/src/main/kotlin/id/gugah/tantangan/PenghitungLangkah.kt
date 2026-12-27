package id.gugah.tantangan

import kotlin.math.abs

/**
 * Menyaring kejadian langkah dari sumber mana pun. Hanya langkah yang berirama yang dihitung,
 * sehingga HP yang dikocok sambil rebahan tidak menghasilkan langkah.
 */
class PenghitungLangkah {
    private var terakhirMs: Long? = null
    private var selangLaluMs: Long? = null
    private var beruntun = 0
    private var guncanganTerakhirMs: Long? = null

    /** Gerakan yang terlalu keras untuk berjalan kaki membatalkan langkah di sekitarnya. */
    fun guncangan(waktuMs: Long) {
        guncanganTerakhirMs = waktuMs
        beruntun = 0
    }

    /** @return jumlah langkah yang baru dinyatakan sah, bisa nol atau beberapa sekaligus. */
    fun langkah(waktuMs: Long): Int {
        val selang = terakhirMs?.let { waktuMs - it }
        terakhirMs = waktuMs
        if (selang != null && selang < SELANG_TERCEPAT_MS) {
            beruntun = 0 // Kaki manusia tidak secepat ini.
            return 0
        }
        val sebelumnya = selangLaluMs
        selangLaluMs = selang

        val terguncang = guncanganTerakhirMs?.let { waktuMs - it < LAMA_CURIGA_MS } ?: false
        val terputus = selang == null || selang > SELANG_TERLAMA_MS
        val timpang =
            selang != null && sebelumnya != null && sebelumnya <= SELANG_TERLAMA_MS &&
                abs(selang - sebelumnya) > sebelumnya * BATAS_TIMPANG
        beruntun =
            when {
                terguncang -> 0
                terputus || timpang -> 1
                else -> beruntun + 1
            }
        return when {
            beruntun < BERUNTUN_MINIMAL -> 0
            // Langkah awal yang sempat ditahan ikut dihitung setelah iramanya terbukti.
            beruntun == BERUNTUN_MINIMAL -> BERUNTUN_MINIMAL
            else -> 1
        }
    }

    private companion object {
        const val SELANG_TERCEPAT_MS = 280L
        const val SELANG_TERLAMA_MS = 1_500L
        const val LAMA_CURIGA_MS = 1_500L
        const val BATAS_TIMPANG = 0.6
        const val BERUNTUN_MINIMAL = 4
    }
}
