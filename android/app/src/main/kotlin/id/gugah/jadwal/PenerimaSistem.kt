package id.gugah.jadwal

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

/** Memasang jadwal lagi saat HP menyala, jam atau zona waktu berubah, dan aplikasi diperbarui. */
class PenerimaSistem : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val penjadwal = PenjadwalAlarm(context)
        when (intent.action) {
            Intent.ACTION_LOCKED_BOOT_COMPLETED, Intent.ACTION_MY_PACKAGE_REPLACED -> {
                penjadwal.lanjutkanSesi()
                penjadwal.jadwalkanUlang()
            }
            Intent.ACTION_TIME_CHANGED, Intent.ACTION_TIMEZONE_CHANGED -> penjadwal.jadwalkanUlang()
        }
    }
}
