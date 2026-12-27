package id.gugah.jadwal

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.util.Log
import id.gugah.data.PenyimpananGugah
import id.gugah.dering.LayananDering

/** Pengganti layar pengaturan pada tahap 0. Dihapus saat layar alarm dibuat di tahap 1. */
class PerintahUji : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        when (intent.action) {
            AKSI_JADWALKAN -> jadwalkan(context, intent.getIntExtra(DETIK_LAGI, 0))
            AKSI_HENTIKAN -> hentikan(context)
            else -> Log.w(LABEL_LOG, "Perintah tidak dikenal: ${intent.action}")
        }
    }

    private fun jadwalkan(konteks: Context, detikLagi: Int) {
        if (detikLagi <= 0) {
            Log.w(LABEL_LOG, "$DETIK_LAGI harus lebih dari 0")
            return
        }
        val waktuBunyi = System.currentTimeMillis() + detikLagi * MS_PER_DETIK
        PenyimpananGugah(konteks).simpanWaktuBunyi(waktuBunyi)
        PenjadwalAlarm(konteks).jadwalkan(waktuBunyi)
    }

    private fun hentikan(konteks: Context) {
        PenyimpananGugah(konteks).hapusWaktuBunyi()
        PenjadwalAlarm(konteks).batalkan()
        konteks.stopService(Intent(konteks, LayananDering::class.java))
        Log.i(LABEL_LOG, "Alarm dihentikan lewat adb")
    }

    private companion object {
        const val LABEL_LOG = "Gugah.Uji"
        const val AKSI_JADWALKAN = "id.gugah.JADWALKAN"
        const val AKSI_HENTIKAN = "id.gugah.HENTIKAN"
        const val DETIK_LAGI = "detikLagi"
        const val MS_PER_DETIK = 1_000L
    }
}
