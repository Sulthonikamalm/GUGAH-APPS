package id.gugah.kesiapan

import android.app.AlarmManager
import android.app.NotificationManager
import android.content.ActivityNotFoundException
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.PowerManager
import android.provider.Settings
import android.util.Log
import id.gugah.data.HasilPeriksa
import id.gugah.data.JenisSyarat
import id.gugah.data.StatusSyarat
import id.gugah.tantangan.PembacaSensor

/** Memeriksa izin Android. Izin yang belum dikenal versi lama dianggap terpenuhi. */
class PemeriksaKesiapan(private val konteks: Context) {
    private val notifikasi = konteks.getSystemService(NotificationManager::class.java)
    private val alamatAplikasi = Uri.fromParts("package", konteks.packageName, null)

    fun periksa(): List<HasilPeriksa> =
        JenisSyarat.entries.map { jenis ->
            HasilPeriksa(jenis, if (terpenuhi(jenis)) StatusSyarat.TERPENUHI else StatusSyarat.BELUM)
        }

    fun syaratWajibLengkap() = SYARAT_WAJIB.all(::terpenuhi)

    fun bukaPengaturan(jenis: JenisSyarat) {
        try {
            buka(halaman(jenis))
        } catch (sebab: ActivityNotFoundException) {
            Log.w(LABEL_LOG, "Halaman $jenis tidak ada, dialihkan ke info aplikasi", sebab)
            buka(Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, alamatAplikasi))
        }
    }

    private fun terpenuhi(jenis: JenisSyarat): Boolean =
        when (jenis) {
            JenisSyarat.ALARM_TEPAT ->
                Build.VERSION.SDK_INT < Build.VERSION_CODES.S ||
                    konteks.getSystemService(AlarmManager::class.java).canScheduleExactAlarms()
            JenisSyarat.NOTIFIKASI -> notifikasi.areNotificationsEnabled()
            JenisSyarat.LAYAR_PENUH ->
                Build.VERSION.SDK_INT < Build.VERSION_CODES.UPSIDE_DOWN_CAKE ||
                    notifikasi.canUseFullScreenIntent()
            JenisSyarat.SENSOR_LANGKAH -> PembacaSensor.bolehMembacaLangkah(konteks)
            JenisSyarat.BATERAI ->
                konteks.getSystemService(PowerManager::class.java)
                    .isIgnoringBatteryOptimizations(konteks.packageName)
            JenisSyarat.JANGAN_GANGGU ->
                notifikasi.currentInterruptionFilter != NotificationManager.INTERRUPTION_FILTER_NONE
        }

    private fun halaman(jenis: JenisSyarat): Intent =
        when {
            jenis == JenisSyarat.ALARM_TEPAT && Build.VERSION.SDK_INT >= Build.VERSION_CODES.S ->
                Intent(Settings.ACTION_REQUEST_SCHEDULE_EXACT_ALARM, alamatAplikasi)
            jenis == JenisSyarat.NOTIFIKASI ->
                Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS)
                    .putExtra(Settings.EXTRA_APP_PACKAGE, konteks.packageName)
            jenis == JenisSyarat.LAYAR_PENUH &&
                Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE ->
                Intent(Settings.ACTION_MANAGE_APP_USE_FULL_SCREEN_INTENT, alamatAplikasi)
            jenis == JenisSyarat.BATERAI ->
                Intent(Settings.ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS)
            jenis == JenisSyarat.JANGAN_GANGGU ->
                Intent(Settings.ACTION_ZEN_MODE_PRIORITY_SETTINGS)
            else -> Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, alamatAplikasi)
        }

    private fun buka(tujuan: Intent) =
        konteks.startActivity(tujuan.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))

    private companion object {
        const val LABEL_LOG = "Gugah.Kesiapan"
        val SYARAT_WAJIB =
            setOf(JenisSyarat.ALARM_TEPAT, JenisSyarat.NOTIFIKASI, JenisSyarat.LAYAR_PENUH)
    }
}
