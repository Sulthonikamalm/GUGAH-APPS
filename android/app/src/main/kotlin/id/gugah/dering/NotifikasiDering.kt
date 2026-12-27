package id.gugah.dering

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.content.Context
import android.os.Build
import android.os.UserManager
import id.gugah.AktivitasUtama
import id.gugah.R

/** Notifikasi layanan dering, yang sekaligus membuka aplikasi di atas layar kunci. */
class NotifikasiDering(private val konteks: Context) {
    fun buat(): Notification {
        buatKanal()
        val pembuka = AktivitasUtama.pembuka(konteks)
        return Notification.Builder(konteks, ID_KANAL)
            .setSmallIcon(android.R.drawable.ic_lock_idle_alarm)
            .setContentTitle(konteks.getString(R.string.nama_aplikasi))
            .setContentText(konteks.getString(R.string.notifikasi_dering))
            .setCategory(Notification.CATEGORY_ALARM)
            .setVisibility(Notification.VISIBILITY_PUBLIC)
            .setOngoing(true)
            .setContentIntent(pembuka)
            .apply {
                // Aktivitas belum bisa dibuka sebelum kunci pertama setelah HP menyala.
                if (konteks.getSystemService(UserManager::class.java).isUserUnlocked) {
                    setFullScreenIntent(pembuka, true)
                }
                // Tanpa ini Android 12 ke atas boleh menunda notifikasi sampai 10 detik.
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                    setForegroundServiceBehavior(Notification.FOREGROUND_SERVICE_IMMEDIATE)
                }
            }
            .build()
    }

    private fun buatKanal() {
        val kanal =
            NotificationChannel(
                ID_KANAL,
                konteks.getString(R.string.kanal_dering),
                NotificationManager.IMPORTANCE_HIGH,
            ).apply {
                // Suara dan getaran diatur layanan, bukan notifikasi.
                setSound(null, null)
                enableVibration(false)
            }
        konteks.getSystemService(NotificationManager::class.java).createNotificationChannel(kanal)
    }

    companion object {
        const val ID = 1
        private const val ID_KANAL = "dering"
    }
}
