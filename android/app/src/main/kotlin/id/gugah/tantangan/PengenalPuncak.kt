package id.gugah.tantangan

/** Mengenali satu puncak gerakan. Gerakan harus mereda dulu sebelum puncak berikutnya dihitung. */
abstract class PengenalPuncak(private val batas: Float, private val batasReda: Float) {
    private var terakhirMs = -JARAK_MINIMAL_MS
    private var sudahReda = true

    /** @return benar tepat satu kali untuk setiap puncak. */
    fun terima(gerak: Float, waktuMs: Long): Boolean {
        if (gerak < batasReda) sudahReda = true
        if (!sudahReda || gerak < batas || waktuMs - terakhirMs < JARAK_MINIMAL_MS) return false
        sudahReda = false
        terakhirMs = waktuMs
        return true
    }

    private companion object {
        const val JARAK_MINIMAL_MS = 280L
    }
}
