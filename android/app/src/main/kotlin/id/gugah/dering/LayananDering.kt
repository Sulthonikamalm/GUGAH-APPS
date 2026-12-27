package id.gugah.dering

import android.annotation.SuppressLint
import android.app.Service
import android.content.Intent
import android.media.AudioAttributes
import android.os.IBinder
import android.os.PowerManager
import android.util.Log
import id.gugah.data.PenyimpananGugah

/** Merangkai notifikasi, suara, dan getaran selama alarm berbunyi. */
class LayananDering : Service() {
    private lateinit var kunciBangun: PowerManager.WakeLock
    private lateinit var pemutarNada: PemutarNada
    private lateinit var penggetarIrama: PenggetarIrama

    // Wake lock tanpa batas waktu karena masa hidupnya sama dengan layanan ini.
    @SuppressLint("WakelockTimeout")
    override fun onCreate() {
        super.onCreate()
        startForeground(NotifikasiDering.ID, NotifikasiDering(this).buat())

        kunciBangun =
            getSystemService(PowerManager::class.java)
                .newWakeLock(PowerManager.PARTIAL_WAKE_LOCK, "gugah:dering")
        kunciBangun.acquire()

        val atributAlarm =
            AudioAttributes.Builder()
                .setUsage(AudioAttributes.USAGE_ALARM)
                .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                .build()
        pemutarNada = PemutarNada(this, atributAlarm).apply { mulai() }
        penggetarIrama = PenggetarIrama(this, atributAlarm).apply { mulai() }

        catatKeterlambatan()
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int = START_STICKY

    override fun onDestroy() {
        penggetarIrama.berhenti()
        pemutarNada.berhenti()
        kunciBangun.release()
        super.onDestroy()
    }

    override fun onBind(intent: Intent?): IBinder? = null

    private fun catatKeterlambatan() {
        val waktuBunyi = PenyimpananGugah(this).ambilWaktuBunyi() ?: return
        val terlambatMs = System.currentTimeMillis() - waktuBunyi
        Log.i(LABEL_LOG, "Alarm berbunyi, terlambat $terlambatMs ms dari jadwal")
    }

    private companion object {
        const val LABEL_LOG = "Gugah.Dering"
    }
}
