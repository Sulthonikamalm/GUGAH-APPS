package id.gugah.tantangan

import kotlin.math.sqrt

/**
 * Memisahkan gerakan tangan dari gravitasi dan dari getaran motor HP.
 * Dipakai penghitung goyangan dan pendeteksi langkah, jadi perhitungannya hanya ada di sini.
 */
class SaringanGerak {
    private val gravitasi = FloatArray(3)
    private val halus = FloatArray(3)
    private var waktuLaluMs = -1L

    /** Besar gerakan ke segala arah dalam m/s², tanpa gravitasi. */
    var besar = 0f
        private set

    /** Gerakan searah gravitasi. Positif saat tubuh terdorong ke atas. */
    var tegak = 0f
        private set

    fun terima(x: Float, y: Float, z: Float, waktuMs: Long) {
        val nilai = floatArrayOf(x, y, z)
        if (waktuLaluMs < 0) {
            nilai.copyInto(gravitasi)
            nilai.copyInto(halus)
        }
        val selangMs = (waktuMs - waktuLaluMs).coerceIn(0, SELANG_TERLAMA_MS).toFloat()
        waktuLaluMs = waktuMs
        var kuadratGerak = 0f
        var kuadratGravitasi = 0f
        var searah = 0f
        for (i in 0..2) {
            gravitasi[i] += (nilai[i] - gravitasi[i]) * selangMs / (LAMA_GRAVITASI_MS + selangMs)
            halus[i] += (nilai[i] - halus[i]) * selangMs / (LAMA_HALUS_MS + selangMs)
            val gerak = halus[i] - gravitasi[i]
            kuadratGerak += gerak * gerak
            kuadratGravitasi += gravitasi[i] * gravitasi[i]
            searah += gerak * gravitasi[i]
        }
        besar = sqrt(kuadratGerak)
        tegak = if (kuadratGravitasi > 0) searah / sqrt(kuadratGravitasi) else 0f
    }

    private companion object {
        const val LAMA_GRAVITASI_MS = 800f

        /** Cukup panjang untuk meredam motor getar, cukup pendek untuk ayunan tangan. */
        const val LAMA_HALUS_MS = 40f
        const val SELANG_TERLAMA_MS = 200L
    }
}
