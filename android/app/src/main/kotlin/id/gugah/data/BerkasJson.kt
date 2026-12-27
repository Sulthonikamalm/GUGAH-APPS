package id.gugah.data

import android.util.AtomicFile
import android.util.Log
import org.json.JSONException
import org.json.JSONObject
import java.io.File
import java.io.FileNotFoundException
import java.io.IOException

/** Berkas tidak bisa dibaca. Isinya belum dibuang sampai [BerkasJson.singkirkan] dipanggil. */
class DataRusak(val berkas: BerkasJson<*>, sebab: Exception) : Exception(sebab)

/** Menulis seluruh [isi]. Bila gagal, isi lama tetap utuh. */
fun AtomicFile.tulisUtuh(isi: ByteArray) {
    val aliran = startWrite()
    try {
        aliran.write(isi)
        finishWrite(aliran)
    } catch (sebab: IOException) {
        failWrite(aliran)
        throw sebab
    }
}

/** Satu daftar data dalam satu berkas, ditulis utuh supaya tidak pernah tersimpan setengah. */
class BerkasJson<T>(
    private val lokasi: File,
    private val keJson: (T) -> JSONObject,
    private val dariJson: (JSONObject) -> T,
) {
    private val berkas = AtomicFile(lokasi)

    /** @throws DataRusak saat isi berkas tidak sesuai kontrak. */
    fun baca(): List<T> =
        try {
            val isi = JSONObject(String(berkas.readFully()))
            require(isi.getInt(KUNCI_VERSI) == VERSI) { "Versi berkas tidak dikenal" }
            PemetaJson.dariLarik(isi.getJSONArray(KUNCI_ISI), dariJson)
        } catch (_: FileNotFoundException) {
            emptyList() // Belum pernah ada data.
        } catch (sebab: JSONException) {
            throw DataRusak(this, sebab)
        } catch (sebab: IllegalArgumentException) {
            throw DataRusak(this, sebab)
        }

    /** Untuk data yang boleh dimulai dari kosong tanpa bertanya, seperti sesi dan riwayat. */
    fun bacaAtauKosong(): List<T> =
        try {
            baca()
        } catch (rusak: DataRusak) {
            singkirkan()
            Log.e(LABEL_LOG, "${lokasi.name} rusak dan dimulai dari kosong", rusak)
            emptyList()
        }

    fun tulis(daftar: List<T>) {
        val isi =
            JSONObject().put(KUNCI_VERSI, VERSI).put(KUNCI_ISI, PemetaJson.keLarik(daftar, keJson))
        berkas.tulisUtuh(isi.toString().toByteArray())
    }

    /** Tetap berhasil saat ruang HP penuh, tidak seperti menulis daftar kosong. */
    fun hapus() = berkas.delete()

    /** Menyimpan berkas rusak dengan akhiran `.rusak` supaya masih bisa diperiksa. */
    fun singkirkan() {
        if (!lokasi.renameTo(File(lokasi.path + ".rusak"))) hapus()
    }

    private companion object {
        const val LABEL_LOG = "Gugah.Penyimpanan"
        const val VERSI = 1
        const val KUNCI_VERSI = "versi"
        const val KUNCI_ISI = "isi"
    }
}
