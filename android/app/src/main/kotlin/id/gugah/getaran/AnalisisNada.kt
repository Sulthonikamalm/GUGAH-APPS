package id.gugah.getaran

import android.os.SystemClock
import android.util.AtomicFile
import android.util.Log
import id.gugah.data.KoleksiNada
import id.gugah.data.PengaturanGetar
import id.gugah.data.PenyimpananGugah
import id.gugah.data.tulisUtuh
import java.io.File
import java.io.FileNotFoundException
import java.io.IOException
import java.nio.ByteBuffer
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.sync.Mutex
import kotlinx.coroutines.sync.withLock
import kotlinx.coroutines.withContext

/** Menganalisis setiap nada satu kali saja, lalu membaca hasilnya dari penyimpanan. */
class AnalisisNada(
    private val koleksiNada: KoleksiNada,
    private val penyimpanan: PenyimpananGugah,
) {
    private val giliran = Mutex()

    suspend fun pola(idNada: String, pengaturan: PengaturanGetar): PolaGetar =
        withContext(Dispatchers.Default) { PenyusunPola.susun(energi(idNada), pengaturan) }

    /** Deret energi nada, atau kosong saat nada tidak bisa dibaca. */
    suspend fun energi(idNada: String): FloatArray =
        withContext(Dispatchers.Default) {
            giliran.withLock {
                val berkas = penyimpanan.berkasEnergi(idNada)
                try {
                    bacaSimpanan(berkas) ?: analisis(idNada, berkas)
                } catch (sebab: IOException) {
                    Log.e(LABEL_LOG, "Nada $idNada tidak bisa dianalisis", sebab)
                    FloatArray(0)
                }
            }
        }

    private fun bacaSimpanan(berkas: File): FloatArray? =
        try {
            val isi = ByteBuffer.wrap(AtomicFile(berkas).readFully()).asFloatBuffer()
            FloatArray(isi.remaining()).also(isi::get)
        } catch (_: FileNotFoundException) {
            null // Belum pernah dianalisis.
        }

    private fun analisis(idNada: String, berkas: File): FloatArray {
        val mulai = SystemClock.elapsedRealtime()
        val energi = PembacaAudio.bacaEnergi(koleksiNada.buka(idNada))
        val isi = ByteBuffer.allocate(energi.size * Float.SIZE_BYTES)
        isi.asFloatBuffer().put(energi)
        try {
            AtomicFile(berkas).tulisUtuh(isi.array())
        } catch (sebab: IOException) {
            Log.e(LABEL_LOG, "Hasil analisis $idNada tidak bisa disimpan", sebab)
        }
        val lamaMs = SystemClock.elapsedRealtime() - mulai
        Log.i(LABEL_LOG, "Nada $idNada dianalisis dalam $lamaMs ms, ${energi.size} bingkai")
        return energi
    }

    private companion object {
        const val LABEL_LOG = "Gugah.Analisis"
    }
}
