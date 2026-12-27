package id.gugah

import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import io.flutter.embedding.android.FlutterActivity

class AktivitasUtama : FlutterActivity() {
    companion object {
        /** Dipakai notifikasi dering dan ikon alarm sistem untuk membuka aplikasi. */
        fun pembuka(konteks: Context): PendingIntent =
            PendingIntent.getActivity(
                konteks,
                0,
                Intent(konteks, AktivitasUtama::class.java).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK),
                PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
            )
    }
}
