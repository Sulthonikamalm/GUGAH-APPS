package id.gugah.jadwal

import android.app.AlarmManager
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

/**
 * Memasang jadwal lagi saat HP menyala, jam atau zona waktu berubah, aplikasi diperbarui, dan izin
 * alarm diberikan kembali. Android 12 menghapus semua alarm saat izin itu dicabut.
 */
class PenerimaSistem : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val penjadwal = PenjadwalAlarm(context)
        when (intent.action) {
            Intent.ACTION_LOCKED_BOOT_COMPLETED, Intent.ACTION_MY_PACKAGE_REPLACED -> {
                penjadwal.lanjutkanSesi()
                penjadwal.jadwalkanUlang()
            }
            Intent.ACTION_TIME_CHANGED,
            Intent.ACTION_TIMEZONE_CHANGED,
            AlarmManager.ACTION_SCHEDULE_EXACT_ALARM_PERMISSION_STATE_CHANGED ->
                penjadwal.jadwalkanUlang()
        }
    }
}
