package id.gugah.jadwal

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.PowerManager
import id.gugah.dering.LayananDering

/** Satu-satunya pintu masuk dering, baik dari jadwal biasa maupun setelah HP menyala. */
class PenerimaAlarm : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        // Sistem melepas wake lock begitu onReceive selesai, padahal layanan belum tentu mulai.
        context.getSystemService(PowerManager::class.java)
            .newWakeLock(PowerManager.PARTIAL_WAKE_LOCK, "gugah:penerima")
            .acquire(BATAS_MULAI_LAYANAN_MS)
        context.startForegroundService(Intent(context, LayananDering::class.java))
    }

    private companion object {
        const val BATAS_MULAI_LAYANAN_MS = 10_000L
    }
}
