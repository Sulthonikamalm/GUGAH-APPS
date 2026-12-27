package id.gugah.jadwal

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import id.gugah.data.PenyimpananGugah

/** Memasang alarm lagi setelah HP menyala, karena sistem menghapus semua jadwal saat mati. */
class PenerimaSistem : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action != Intent.ACTION_LOCKED_BOOT_COMPLETED) return
        val waktuBunyi = PenyimpananGugah(context).ambilWaktuBunyi() ?: return
        // Alarm yang terlewat atau belum dihentikan dibunyikan beberapa detik lagi.
        val palingCepat = System.currentTimeMillis() + JEDA_SETELAH_MENYALA_MS
        PenjadwalAlarm(context).jadwalkan(maxOf(waktuBunyi, palingCepat))
    }

    private companion object {
        const val JEDA_SETELAH_MENYALA_MS = 5_000L
    }
}
