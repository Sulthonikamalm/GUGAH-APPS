package id.gugah.getaran

import kotlin.math.PI
import kotlin.math.cos
import kotlin.math.sin
import kotlin.math.sqrt

/** Mengubah sampel mono menjadi deret energi nada rendah, satu nilai untuk setiap 20 ms. */
class HitungEnergi(laju: Int) {
    private val sampelPerBingkai = (laju * ParameterGetar.BINGKAI_MS / 1_000).toInt()
    private val deret = FloatArray((ParameterGetar.BATAS_ANALISIS_MS / ParameterGetar.BINGKAI_MS).toInt())
    private var jumlahBingkai = 0
    private var jumlahSampel = 0
    private var jumlahKuadrat = 0.0

    // Saringan lolos rendah Butterworth orde dua.
    private val sudut = 2 * PI * BATAS_FREKUENSI / laju
    private val redaman = sin(sudut) / sqrt(2.0)
    private val pembagi = 1 + redaman
    private val b = (1 - cos(sudut)) / 2 / pembagi
    private val a1 = -2 * cos(sudut) / pembagi
    private val a2 = (1 - redaman) / pembagi
    private var x1 = 0.0
    private var x2 = 0.0
    private var y1 = 0.0
    private var y2 = 0.0

    val penuh get() = jumlahBingkai == deret.size

    fun tambah(sampel: Float) {
        if (penuh) return
        val x = sampel.toDouble()
        val y = b * (x + 2 * x1 + x2) - a1 * y1 - a2 * y2
        x2 = x1
        x1 = x
        y2 = y1
        y1 = y
        jumlahKuadrat += y * y
        if (++jumlahSampel == sampelPerBingkai) {
            deret[jumlahBingkai++] = sqrt(jumlahKuadrat / sampelPerBingkai).toFloat()
            jumlahSampel = 0
            jumlahKuadrat = 0.0
        }
    }

    fun hasil(): FloatArray = deret.copyOf(jumlahBingkai)

    private companion object {
        const val BATAS_FREKUENSI = 150.0
    }
}
