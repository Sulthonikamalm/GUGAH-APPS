package id.gugah.tantangan

/** Mengenali satu ayunan keras. Menerima [SaringanGerak.besar]. */
class PenghitungGoyangan {
    private var terakhirMs = -JARAK_MINIMAL_MS
    private var sudahReda = true

    /** @return benar tepat satu kali untuk setiap ayunan keras. */
    fun terima(gerak: Float, waktuMs: Long): Boolean {
        if (gerak < BATAS_REDA) sudahReda = true
        if (!sudahReda || gerak < BATAS_KERAS || waktuMs - terakhirMs < JARAK_MINIMAL_MS) return false
        sudahReda = false
        terakhirMs = waktuMs
        return true
    }

    companion object {
        /** Gerakan sekeras ini tidak pernah terjadi saat berjalan biasa. */
        const val BATAS_KERAS = 11f
        private const val BATAS_REDA = 7f
        private const val JARAK_MINIMAL_MS = 280L
    }
}
