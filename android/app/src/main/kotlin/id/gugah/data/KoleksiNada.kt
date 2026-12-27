package id.gugah.data

import android.content.Context
import android.media.MediaMetadataRetriever
import android.net.Uri
import android.provider.OpenableColumns
import android.system.ErrnoException
import android.system.OsConstants
import id.gugah.R
import java.io.File
import java.io.IOException
import java.util.UUID
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext

/** Nada bawaan ditambah salinan lagu yang dipilih pemilik dari HP. */
class KoleksiNada(private val konteks: Context, private val penyimpanan: PenyimpananGugah) {
    fun semua(): List<Nada> =
        BAWAAN.map { (id, nada) ->
            Nada(id, konteks.getString(nada.nama), DURASI_BAWAAN_MS, bawaan = true)
        } + penyimpanan.ambilSalinanNada()

    /** Nada yang tidak dikenal dialihkan ke nada bawaan pertama. */
    fun sumber(idNada: String?): Uri {
        val salinan = idNada?.let { File(penyimpanan.folderNada, it) }
        return when {
            idNada in BAWAAN -> sumberBawaan(BAWAAN.getValue(idNada!!).berkas)
            salinan != null && salinan.exists() -> Uri.fromFile(salinan)
            else -> cadangan
        }
    }

    val cadangan: Uri get() = sumberBawaan(BAWAAN.values.first().berkas)

    /** Menyalin lagu ke penyimpanan terlindung, supaya tetap ada saat berkas asli dihapus. */
    suspend fun salin(asal: Uri): Nada =
        withContext(Dispatchers.IO) {
            val id = UUID.randomUUID().toString()
            val salinan = File(penyimpanan.folderNada, id)
            try {
                salinIsi(asal, salinan)
                val nada = Nada(id, namaBerkas(asal), bacaDurasi(salinan), bawaan = false)
                penyimpanan.simpanSalinanNada(penyimpanan.ambilSalinanNada() + nada)
                nada
            } catch (sebab: Exception) {
                salinan.delete()
                throw sebab
            }
        }

    fun hapusYangTidakDipakai(idDipakai: Set<String>) {
        val (dipakai, sisa) = penyimpanan.ambilSalinanNada().partition { it.id in idDipakai }
        if (sisa.isEmpty()) return
        penyimpanan.simpanSalinanNada(dipakai)
        sisa.forEach { File(penyimpanan.folderNada, it.id).delete() }
    }

    private fun salinIsi(asal: Uri, tujuan: File) {
        val masuk =
            konteks.contentResolver.openInputStream(asal)
                ?: throw KesalahanGugah(KodeKesalahan.FORMAT_TIDAK_DIDUKUNG)
        try {
            masuk.use { sumber ->
                tujuan.outputStream().use { keluar ->
                    val penyangga = ByteArray(DEFAULT_BUFFER_SIZE)
                    var total = 0L
                    while (true) {
                        val jumlah = sumber.read(penyangga)
                        if (jumlah < 0) break
                        total += jumlah
                        if (total > UKURAN_MAKSIMUM) throw KesalahanGugah(KodeKesalahan.RUANG_PENUH)
                        keluar.write(penyangga, 0, jumlah)
                    }
                }
            }
        } catch (sebab: IOException) {
            val penuh = (sebab.cause as? ErrnoException)?.errno == OsConstants.ENOSPC
            val kode = if (penuh) KodeKesalahan.RUANG_PENUH else KodeKesalahan.FORMAT_TIDAK_DIDUKUNG
            throw KesalahanGugah(kode, sebab)
        }
    }

    private fun bacaDurasi(berkas: File): Long {
        val pembaca = MediaMetadataRetriever()
        try {
            pembaca.setDataSource(berkas.path)
            val bersuara = pembaca.extractMetadata(MediaMetadataRetriever.METADATA_KEY_HAS_AUDIO)
            val durasi = pembaca.extractMetadata(MediaMetadataRetriever.METADATA_KEY_DURATION)
            if (bersuara != null && durasi != null) return durasi.toLong()
            throw KesalahanGugah(KodeKesalahan.FORMAT_TIDAK_DIDUKUNG)
        } catch (sebab: RuntimeException) {
            // setDataSource melempar RuntimeException polos untuk berkas yang bukan media.
            throw KesalahanGugah(KodeKesalahan.FORMAT_TIDAK_DIDUKUNG, sebab)
        } finally {
            pembaca.release()
        }
    }

    private fun namaBerkas(asal: Uri): String {
        val kolom = arrayOf(OpenableColumns.DISPLAY_NAME)
        val nama =
            konteks.contentResolver.query(asal, kolom, null, null, null)?.use {
                if (it.moveToFirst()) it.getString(0) else null
            }
        return nama?.substringBeforeLast('.') ?: konteks.getString(R.string.nada_tanpa_nama)
    }

    private fun sumberBawaan(berkas: Int): Uri =
        Uri.parse("android.resource://${konteks.packageName}/$berkas")

    private class NadaBawaan(val nama: Int, val berkas: Int)

    private companion object {
        const val DURASI_BAWAAN_MS = 8_000L
        const val UKURAN_MAKSIMUM = 20L * 1024 * 1024

        val BAWAAN =
            linkedMapOf(
                "gugah" to NadaBawaan(R.string.nada_gugah, R.raw.nada_gugah),
                "sirene" to NadaBawaan(R.string.nada_sirene, R.raw.nada_sirene),
                "genderang" to NadaBawaan(R.string.nada_genderang, R.raw.nada_genderang),
                "klakson" to NadaBawaan(R.string.nada_klakson, R.raw.nada_klakson),
                "arkade" to NadaBawaan(R.string.nada_arkade, R.raw.nada_arkade),
                "lonceng" to NadaBawaan(R.string.nada_lonceng, R.raw.nada_lonceng),
                "gamelan" to NadaBawaan(R.string.nada_gamelan, R.raw.nada_gamelan),
                "fajar" to NadaBawaan(R.string.nada_fajar, R.raw.nada_fajar),
            )
    }
}
