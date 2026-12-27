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
import id.gugah.data.JadwalBerikutnya
import id.gugah.data.PenyimpananGugah
import id.gugah.data.SesiDering
import java.io.IOException
import java.time.ZoneId
import java.util.Date

/** Satu-satunya pemanggil `setAlarmClock`, yang tetap tepat waktu saat HP tidur lelap. */
class PenjadwalAlarm(private val konteks: Context) {
    private val pengelolaAlarm = konteks.getSystemService(AlarmManager::class.java)
    private val penyimpanan = PenyimpananGugah(konteks)

    /**
     * Memasang ulang semua alarm aktif. Aman dipanggil berkali-kali.
     *
     * [sesiBerakhir] diisi saat sesi baru selesai, supaya alarmnya tidak langsung berbunyi lagi
     * walaupun riwayatnya gagal ditulis karena ruang HP penuh.
     */
    fun jadwalkanUlang(sesiBerakhir: Long = 0L) {
        val sesi = penyimpanan.ambilSesi()
        val hitung = penghitung(sesi, sesiBerakhir)
        val semuaAlarm =
            try {
                penyimpanan.ambilSemuaAlarm()
            } catch (rusak: DataRusak) {
                Log.e(LABEL_LOG, "Jadwal tidak bisa dihitung ulang", rusak)
                return
            }
        semuaAlarm.filter { it.id != sesi?.idAlarm }.forEach { alarm ->
            if (alarm.aktif) pasangAlarm(alarm, hitung(alarm)) else batalkan(alarm.id)
        }
    }

    /** @throws DataRusak saat daftar alarm tidak terbaca. */
    fun jadwalBerikutnya(): JadwalBerikutnya? {
        val hitung = penghitung(penyimpanan.ambilSesi(), sesiBerakhir = 0L)
        return penyimpanan.ambilSemuaAlarm()
            .filter { it.aktif }
            .mapNotNull { alarm -> hitung(alarm)?.let { JadwalBerikutnya(alarm.id, it) } }
            .minByOrNull { it.waktuBunyi }
    }

    fun jadwalkanCekUlang(sesi: SesiDering) = pasang(sesi.idAlarm, sesi.tenggat ?: 0L)

    /** Membunyikan lagi sesi yang terputus karena proses atau HP mati. */
    fun lanjutkanSesi() {
        val sesi = penyimpanan.ambilSesi() ?: return
        pasang(sesi.idAlarm, System.currentTimeMillis())
    }

    fun batalkan(idAlarm: String) = pengelolaAlarm.cancel(pemicu(idAlarm))

    /** Sesi dan riwayat dibaca sekali saja untuk semua alarm. */
    private fun penghitung(sesi: SesiDering?, sesiBerakhir: Long): (Alarm) -> Long? {
        val sekarang = System.currentTimeMillis()
        val tercatat = penyimpanan.ambilRiwayat().maxOfOrNull { it.selesaiSesi } ?: 0L
        val ditanganiSampai = if (sesi != null) sekarang else maxOf(sesiBerakhir, tercatat)
        val zona = ZoneId.systemDefault()
        return { alarm -> HitungJadwal.jadwalAktif(alarm, ditanganiSampai, sekarang, zona) }
    }

    private fun pasangAlarm(alarm: Alarm, jadwal: Long?) {
        if (jadwal == null) {
            Log.w(LABEL_LOG, "Alarm sekali pakai ${alarm.id} sudah lewat, dinonaktifkan")
            batalkan(alarm.id)
            try {
                penyimpanan.simpanAlarm(alarm.copy(aktif = false))
            } catch (sebab: IOException) {
                Log.e(LABEL_LOG, "Alarm ${alarm.id} belum tercatat nonaktif", sebab)
            }
        } else {
            pasang(alarm.id, jadwal)
        }
    }

    /** Waktu yang sudah lewat dibunyikan beberapa detik lagi. */
    private fun pasang(idAlarm: String, jadwal: Long) {
        val waktuBunyi = maxOf(jadwal, System.currentTimeMillis() + JEDA_SEGERA_MS)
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
