package id.gugah.jadwal

import android.app.AlarmManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.util.Log
import id.gugah.AktivitasUtama
import id.gugah.data.Alarm
import id.gugah.data.DataRusak
import id.gugah.data.PenyimpananGugah
import java.time.ZoneId
import java.util.Date

/** Satu-satunya pemanggil `setAlarmClock`, yang tetap tepat waktu saat HP tidur lelap. */
class PenjadwalAlarm(private val konteks: Context) {
    private val pengelolaAlarm = konteks.getSystemService(AlarmManager::class.java)
    private val penyimpanan = PenyimpananGugah(konteks)

    /** Memasang ulang semua alarm aktif. Aman dipanggil berkali-kali. */
    fun jadwalkanUlang() {
        val sekarang = System.currentTimeMillis()
        val sesi = penyimpanan.ambilSesi()
        val ditanganiSampai =
            if (sesi != null) sekarang
            else penyimpanan.ambilRiwayat().maxOfOrNull { it.selesaiSesi } ?: 0L
        val semuaAlarm =
            try {
                penyimpanan.ambilSemuaAlarm()
            } catch (rusak: DataRusak) {
                Log.e(LABEL_LOG, "Jadwal tidak bisa dihitung ulang", rusak)
                return
            }
        semuaAlarm.filter { it.id != sesi?.idAlarm }.forEach { alarm ->
            if (alarm.aktif) pasangAlarm(alarm, ditanganiSampai, sekarang) else batalkan(alarm.id)
        }
    }

    /** Membunyikan lagi sesi yang terputus karena proses atau HP mati. */
    fun lanjutkanSesi() {
        val sesi = penyimpanan.ambilSesi() ?: return
        pasang(sesi.idAlarm, System.currentTimeMillis() + JEDA_SEGERA_MS)
    }

    fun batalkan(idAlarm: String) = pengelolaAlarm.cancel(pemicu(idAlarm))

    private fun pasangAlarm(alarm: Alarm, ditanganiSampai: Long, sekarang: Long) {
        val jadwal =
            HitungJadwal.jadwalAktif(alarm, ditanganiSampai, sekarang, ZoneId.systemDefault())
        if (jadwal == null) {
            Log.w(LABEL_LOG, "Alarm sekali pakai ${alarm.id} sudah lewat, dinonaktifkan")
            batalkan(alarm.id)
            penyimpanan.simpanAlarm(alarm.copy(aktif = false))
        } else {
            pasang(alarm.id, maxOf(jadwal, sekarang + JEDA_SEGERA_MS))
        }
    }

    private fun pasang(idAlarm: String, waktuBunyi: Long) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S && !pengelolaAlarm.canScheduleExactAlarms()) {
            Log.e(LABEL_LOG, "Izin alarm tepat waktu dicabut, alarm $idAlarm tidak terpasang")
            return
        }
        pengelolaAlarm.setAlarmClock(
            AlarmManager.AlarmClockInfo(waktuBunyi, AktivitasUtama.pembuka(konteks)),
            pemicu(idAlarm),
        )
        Log.i(LABEL_LOG, "Alarm $idAlarm dijadwalkan pada ${Date(waktuBunyi)}")
    }

    // Data dibedakan per alarm, karena sistem menyamakan PendingIntent yang hanya beda extra.
    private fun pemicu(idAlarm: String): PendingIntent =
        PendingIntent.getBroadcast(
            konteks,
            0,
            Intent(konteks, PenerimaAlarm::class.java).setData(Uri.fromParts("gugah", idAlarm, null)),
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        )

    private companion object {
        const val LABEL_LOG = "Gugah.Jadwal"
        const val JEDA_SEGERA_MS = 3_000L
    }
}
