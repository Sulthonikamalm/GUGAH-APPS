package id.gugah.tantangan

import kotlin.math.PI
import kotlin.math.max
import kotlin.math.sin
import kotlin.random.Random

/** Rekaman akselerometer buatan pada 50 sampel per detik. Diganti rekaman HP asli saat ada. */
object GerakanTiruan {
    private const val SELANG_MS = 20L
    private const val GRAVITASI = 9.81f
    private val derau = Random(3)

    class Sampel(val x: Float, val y: Float, val z: Float, val waktuMs: Long)

    private fun rekam(lamaMs: Long, gerak: (Double) -> Triple<Double, Double, Double>) =
        (0 until lamaMs step SELANG_MS).map { ms ->
            val (x, y, z) = gerak(ms / 1_000.0)
            fun kotor(nilai: Double) = (nilai + derau.nextDouble(-0.08, 0.08)).toFloat()
            Sampel(kotor(x), kotor(y), kotor(z) + GRAVITASI, ms)
        }

    private fun gelombang(hertz: Double, detik: Double) = sin(2 * PI * hertz * detik)

    fun diam(lamaMs: Long) = rekam(lamaMs) { Triple(0.0, 0.0, 0.0) }

    /** Motor bergetar jauh lebih cepat daripada tangan manusia. */
    fun bergetarDiMeja(lamaMs: Long) =
        rekam(lamaMs) { Triple(6 * gelombang(167.0, it), 5 * gelombang(163.0, it), 7 * gelombang(171.0, it)) }

    fun dikocok(lamaMs: Long, hertz: Double) =
        rekam(lamaMs) { Triple(28 * gelombang(hertz, it), 8 * gelombang(hertz, it), 4 * gelombang(hertz * 2, it)) }

    /** Setiap langkah berupa satu hentakan tubuh ke atas, diikuti ayunan pelan. */
    fun berjalan(jumlahLangkah: Int, langkahPerDetik: Double, tenaga: Double) =
        rekam((jumlahLangkah / langkahPerDetik * 1_000).toLong()) {
            val hentakan = max(0.0, gelombang(langkahPerDetik, it))
            Triple(0.4 * gelombang(langkahPerDetik / 2, it), 0.3 * hentakan, tenaga * hentakan * hentakan)
        }
}
