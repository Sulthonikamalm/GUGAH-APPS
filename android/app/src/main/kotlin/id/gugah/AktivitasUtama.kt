package id.gugah

import android.Manifest
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.Bundle
import id.gugah.dering.LayananDering
import id.gugah.jadwal.PenjadwalAlarm
import id.gugah.jembatan.LayananJembatan
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class AktivitasUtama : FlutterActivity() {
    private var jembatan: LayananJembatan? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        // Paksa berhenti menghapus semua jadwal, jadi dipasang lagi begitu aplikasi dibuka.
        val penjadwal = PenjadwalAlarm(this)
        penjadwal.jadwalkanUlang()
        if (LayananDering.keadaan.value == null) penjadwal.lanjutkanSesi()
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        jembatan = LayananJembatan(this, flutterEngine.dartExecutor.binaryMessenger)
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        jembatan?.tutup()
        jembatan = null
        super.cleanUpFlutterEngine(flutterEngine)
    }

    override fun onStop() {
        jembatan?.hentikanPratinjau()
        super.onStop()
    }

    /** Bila ditolak, langkah dihitung dari akselerometer. */
    fun mintaIzinLangkah() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            requestPermissions(arrayOf(Manifest.permission.ACTIVITY_RECOGNITION), KODE_IZIN_LANGKAH)
        }
    }

    fun bukaPemilihNada() {
        val pemilih =
            Intent(Intent.ACTION_OPEN_DOCUMENT)
                .addCategory(Intent.CATEGORY_OPENABLE)
                .setType("audio/*")
        @Suppress("DEPRECATION") // FlutterActivity belum menyediakan pengganti berbasis kontrak.
        startActivityForResult(pemilih, KODE_PILIH_NADA)
    }

    @Deprecated("Pasangan startActivityForResult di FlutterActivity.")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode == KODE_PILIH_NADA) jembatan?.terimaBerkas(data?.data)
    }

    companion object {
        private const val KODE_PILIH_NADA = 1
        private const val KODE_IZIN_LANGKAH = 2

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
