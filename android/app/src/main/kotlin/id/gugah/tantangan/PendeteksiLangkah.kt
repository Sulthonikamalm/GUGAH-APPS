package id.gugah.tantangan

/**
 * Mengenali langkah dari akselerometer, untuk HP tanpa sensor langkah atau tanpa izinnya.
 * Menerima [SaringanGerak.tegak], supaya satu langkah tidak terhitung naik dan turun.
 */
class PendeteksiLangkah {
    private var terakhirMs = -JARAK_MINIMAL_MS
    private var sudahReda = true

    /** @return benar saat satu hentakan kaki terasa. */
    fun terima(gerak: Float, waktuMs: Long): Boolean {
        if (gerak < BATAS_REDA) sudahReda = true
        if (!sudahReda || gerak < BATAS_LANGKAH || waktuMs - terakhirMs < JARAK_MINIMAL_MS) return false
        sudahReda = false
        terakhirMs = waktuMs
        return true
    }

    private companion object {
        const val BATAS_LANGKAH = 1.3f
        const val BATAS_REDA = 0.8f
        const val JARAK_MINIMAL_MS = 280L
    }
}
