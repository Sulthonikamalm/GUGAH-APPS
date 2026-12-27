package id.gugah.data

import android.content.Context
import android.content.res.AssetFileDescriptor
import android.media.MediaMetadataRetriever
import android.net.Uri
import android.os.ParcelFileDescriptor
import android.provider.OpenableColumns
import android.system.ErrnoException
import android.system.OsConstants
import android.util.Log
import id.gugah.R
import java.io.File
import java.io.FileNotFoundException
import java.io.IOException
import java.time.Instant
import java.time.ZoneId
import java.util.UUID
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext
import org.json.JSONArray

/** Nada bawaan dari aset, ditambah salinan lagu yang dipilih pemilik dari HP. */
class KoleksiNada(private val konteks: Context, private val penyimpanan: PenyimpananGugah) {
    /** Folder lagu boleh tidak ada, karena hanya disertakan di APK pribadi pemilik. */
    private val jalurAset: Map<Nada, String> by lazy {
        FOLDER_ASET.flatMap { folder ->
            bacaDaftar(folder).map { it to "$folder/${it.id}.ogg" }
        }.toMap()
    }

    fun semua(): List<Nada> {
        val nyata = penyimpanan.ambilSalinanNada() + jalurAset.keys
        val hariIni = tentukan(NadaBergilir.ID, System.currentTimeMillis())
        val bergilir =
            Nada(
                id = NadaBergilir.ID,
                nama = konteks.getString(R.string.nada_bergilir),
                durasiMs = nyata.first { it.id == hariIni }.durasiMs,
                bawaan = true,
            )
        return listOf(bergilir) + nyata
    }

    fun ada(id: String) =
        id == NadaBergilir.ID || jalurAset.keys.any { it.id == id } || penyimpanan.berkasNada(id).exists()

    /** Nada sebenarnya untuk waktu tertentu. Nada yang hilang diganti dengan yang selalu ada. */
    fun tentukan(id: String?, waktu: Long): String =
        when {
            id == NadaBergilir.ID -> {
                val hariKe = Instant.ofEpochMilli(waktu).atZone(ZoneId.systemDefault()).toLocalDate()
                NadaBergilir.pilih(yangBergilir(), hariKe.toEpochDay())
            }
            id != null && ada(id) -> id
            else -> ID_CADANGAN
        }

    /** Dipakai alur dering, jadi daftar lagu yang rusak tidak boleh membungkam alarm. */
    fun yangBergilir(): List<String> {
        val salinan =
            try {
                penyimpanan.ambilSalinanNada()
            } catch (rusak: DataRusak) {
                Log.e(LABEL_LOG, "Daftar lagu rusak, hanya nada bawaan yang bergilir", rusak)
                emptyList()
            }
        return (jalurAset.keys + salinan).map { it.id } - TERLALU_LEMBUT
    }

    /** @throws IOException saat berkas nada tidak bisa dibuka. */
    fun buka(id: String): AssetFileDescriptor {
        val jalur = jalurAset.entries.find { it.key.id == id }?.value
        if (jalur != null) return konteks.assets.openFd(jalur)
        val berkas =
            ParcelFileDescriptor.open(penyimpanan.berkasNada(id), ParcelFileDescriptor.MODE_READ_ONLY)
        return AssetFileDescriptor(berkas, 0, AssetFileDescriptor.UNKNOWN_LENGTH)
    }

    /** Menyalin lagu ke penyimpanan terlindung, supaya tetap ada saat berkas asli dihapus. */
    suspend fun salin(asal: Uri): Nada =
        withContext(Dispatchers.IO) {
            val id = UUID.randomUUID().toString()
            val salinan = penyimpanan.berkasNada(id)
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
        if (NadaBergilir.ID in idDipakai) return // Semua lagu ikut giliran.
        val (dipakai, sisa) = penyimpanan.ambilSalinanNada().partition { it.id in idDipakai }
        if (sisa.isEmpty()) return
        penyimpanan.simpanSalinanNada(dipakai)
        sisa.forEach {
            penyimpanan.berkasNada(it.id).delete()
            penyimpanan.berkasEnergi(it.id).delete()
        }
    }

    private fun bacaDaftar(folder: String): List<Nada> =
        try {
            val isi = konteks.assets.open("$folder/daftar.json").bufferedReader().use { it.readText() }
            PemetaJson.dariLarik(JSONArray(isi), PemetaJson::nada)
        } catch (_: FileNotFoundException) {
            emptyList()
        }

    private fun salinIsi(asal: Uri, tujuan: File) {
        try {
            val masuk =
                konteks.contentResolver.openInputStream(asal)
                    ?: throw KesalahanGugah(KodeKesalahan.FORMAT_TIDAK_DIDUKUNG)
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
            if (bersuara == null || durasi == null || durasi.toLong() < DURASI_MINIMUM_MS) {
                throw KesalahanGugah(KodeKesalahan.FORMAT_TIDAK_DIDUKUNG)
            }
            return durasi.toLong()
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

    companion object {
        /** Selalu ada, jadi dipakai saat nada pilihan rusak atau hilang. */
        const val ID_CADANGAN = "gugah"
        private const val LABEL_LOG = "Gugah.Koleksi"
        private const val UKURAN_MAKSIMUM = 20L * 1024 * 1024
        private const val DURASI_MINIMUM_MS = 1_000L
        private val FOLDER_ASET = listOf("lagu", "nada")

        /** Dimulai pelan, jadi tidak ikut giliran membangunkan. */
        private val TERLALU_LEMBUT = setOf("fajar")
    }
}
