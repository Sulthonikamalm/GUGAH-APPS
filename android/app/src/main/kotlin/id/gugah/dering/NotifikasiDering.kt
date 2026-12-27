package id.gugah.dering

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.Service
import android.os.Build
import android.os.UserManager
import id.gugah.AktivitasUtama
import id.gugah.R
import id.gugah.data.KeadaanDering
import id.gugah.data.Tahap

/** Notifikasi layanan dering, yang sekaligus membuka aplikasi di atas layar kunci. */
class NotifikasiDering(private val layanan: Service) {
    private val pengelola = layanan.getSystemService(NotificationManager::class.java)
    private var idTampil = 0

    init {
        buatKanal()
    }

    /** @param keadaan kosong saat layanan baru menyala dan sesinya belum dibaca. */
    fun tampilkan(keadaan: KeadaanDering?) {
        // Nomor baru membuat sistem menganggapnya kejadian baru, sehingga layarnya dibuka lagi.
        val id = if (keadaan?.tahap == Tahap.CEK_ULANG) ID_CEK_ULANG else ID_DERING
        val notifikasi = buat(keadaan)
        if (id == idTampil) pengelola.notify(id, notifikasi) else layanan.startForeground(id, notifikasi)
        idTampil = id
    }

    private fun buat(keadaan: KeadaanDering?): Notification {
        val pembuka = AktivitasUtama.pembuka(layanan)
        val judul = keadaan?.catatan?.ifEmpty { null } ?: layanan.getString(R.string.nama_aplikasi)
        return Notification.Builder(layanan, ID_KANAL)
            .setSmallIcon(android.R.drawable.ic_lock_idle_alarm)
            .setContentTitle(judul)
            .setContentText(perintah(keadaan))
            .setCategory(Notification.CATEGORY_ALARM)
            .setVisibility(Notification.VISIBILITY_PUBLIC)
            .setOngoing(true)
            .setOnlyAlertOnce(true)
            .setContentIntent(pembuka)
            .apply {
                // Aktivitas belum bisa dibuka sebelum kunci pertama setelah HP menyala.
                if (layanan.getSystemService(UserManager::class.java).isUserUnlocked) {
                    setFullScreenIntent(pembuka, true)
                }
                // Tanpa ini Android 12 ke atas boleh menunda notifikasi sampai 10 detik.
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                    setForegroundServiceBehavior(Notification.FOREGROUND_SERVICE_IMMEDIATE)
                }
            }
            .build()
    }

    private fun perintah(keadaan: KeadaanDering?): String =
        when (keadaan?.tahap) {
            Tahap.GOYANG ->
                layanan.getString(R.string.notifikasi_goyang, keadaan.hitungan, keadaan.target)
            Tahap.HITUNG ->
                layanan.getString(R.string.notifikasi_hitung, keadaan.hitungan, keadaan.target)
            Tahap.BOLA ->
                layanan.getString(R.string.notifikasi_bola, keadaan.hitungan, keadaan.target)
            Tahap.LANGKAH ->
                layanan.getString(R.string.notifikasi_langkah, keadaan.hitungan, keadaan.target)
            Tahap.JEDA_CEK -> layanan.getString(R.string.notifikasi_jeda)
            Tahap.CEK_ULANG -> layanan.getString(R.string.notifikasi_cek_ulang)
            else -> layanan.getString(R.string.notifikasi_dering)
        }

    private fun buatKanal() {
        val kanal =
            NotificationChannel(
                ID_KANAL,
                layanan.getString(R.string.kanal_dering),
                NotificationManager.IMPORTANCE_HIGH,
            ).apply {
                // Suara dan getaran diatur layanan, bukan notifikasi.
                setSound(null, null)
                enableVibration(false)
            }
        pengelola.createNotificationChannel(kanal)
    }

    private companion object {
        const val ID_DERING = 1
        const val ID_CEK_ULANG = 2
        const val ID_KANAL = "dering"
    }
}
