package id.gugah.jadwal

import android.app.AlarmManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.util.Log
import id.gugah.AktivitasUtama
import java.util.Date

/** Satu-satunya pemanggil `setAlarmClock`, yang tetap tepat waktu saat HP tidur lelap. */
class PenjadwalAlarm(private val konteks: Context) {
    private val pengelolaAlarm = konteks.getSystemService(AlarmManager::class.java)
    private val pemicu =
        PendingIntent.getBroadcast(
            konteks,
            0,
            Intent(konteks, PenerimaAlarm::class.java),
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        )

    fun jadwalkan(waktuBunyi: Long) {
        pengelolaAlarm.setAlarmClock(
            AlarmManager.AlarmClockInfo(waktuBunyi, AktivitasUtama.pembuka(konteks)),
            pemicu,
        )
        Log.i(LABEL_LOG, "Alarm dijadwalkan pada ${Date(waktuBunyi)}")
    }

    fun batalkan() = pengelolaAlarm.cancel(pemicu)

    private companion object {
        const val LABEL_LOG = "Gugah.Jadwal"
    }
}
