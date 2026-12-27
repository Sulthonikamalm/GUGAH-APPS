package id.gugah.data

import android.content.Context
import android.util.AtomicFile
import android.util.Log
import org.json.JSONException
import org.json.JSONObject
import java.io.File
import java.io.FileNotFoundException
import java.io.IOException

/**
 * Menyimpan waktu bunyi di penyimpanan terlindung perangkat, sehingga terbaca sebelum kunci
 * layar dibuka. Waktu yang sudah lewat tetapi masih tersimpan berarti alarm belum dihentikan.
 */
class PenyimpananGugah(konteks: Context) {
    private val berkas =
        AtomicFile(File(konteks.createDeviceProtectedStorageContext().filesDir, NAMA_BERKAS))

    fun simpanWaktuBunyi(waktuBunyi: Long) {
        val isi = JSONObject().put(KUNCI_VERSI, VERSI).put(KUNCI_WAKTU_BUNYI, waktuBunyi)
        val aliran = berkas.startWrite()
        try {
            aliran.write(isi.toString().toByteArray())
            berkas.finishWrite(aliran)
        } catch (kesalahan: IOException) {
            berkas.failWrite(aliran)
            throw kesalahan
        }
    }

    fun ambilWaktuBunyi(): Long? =
        try {
            JSONObject(String(berkas.readFully())).getLong(KUNCI_WAKTU_BUNYI)
        } catch (_: FileNotFoundException) {
            null // Belum ada alarm yang dijadwalkan.
        } catch (kesalahan: JSONException) {
            Log.e(LABEL_LOG, "Berkas waktu bunyi rusak", kesalahan)
            null
        }

    fun hapusWaktuBunyi() = berkas.delete()

    private companion object {
        const val LABEL_LOG = "Gugah.Penyimpanan"
        const val NAMA_BERKAS = "gugah.json"
        const val VERSI = 1
        const val KUNCI_VERSI = "versi"
        const val KUNCI_WAKTU_BUNYI = "waktuBunyi"
    }
}
