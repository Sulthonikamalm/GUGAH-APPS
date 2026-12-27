package id.gugah.tantangan

import android.Manifest
import android.content.Context
import android.content.pm.PackageManager
import android.hardware.Sensor
import android.hardware.SensorEvent
import android.hardware.SensorEventListener
import android.hardware.SensorManager
import android.os.Build
import android.util.Log
import id.gugah.data.Tahap

/** Membaca sensor hanya selama tantangan, lalu melaporkan jumlah gerakan yang sah. */
class PembacaSensor(
    private val konteks: Context,
    private val saatSah: (jumlah: Int) -> Unit,
) : SensorEventListener {
    private val pengelola = konteks.getSystemService(SensorManager::class.java)
    private var tahap = Tahap.GOYANG
    private var pakaiSensorLangkah = false
    private var saringan = SaringanGerak()
    private var penghitungGoyangan = PenghitungGoyangan()
    private var pendeteksiLangkah = PendeteksiLangkah()
    private var penghitungLangkah = PenghitungLangkah()

    fun mulai(tahapBaru: Tahap) {
        berhenti()
        if (tahapBaru.diLayar) return
        tahap = tahapBaru
        saringan = SaringanGerak()
        penghitungGoyangan = PenghitungGoyangan()
        pendeteksiLangkah = PendeteksiLangkah()
        penghitungLangkah = PenghitungLangkah()
        if (!dengarkan(Sensor.TYPE_ACCELEROMETER)) Log.e(LABEL_LOG, "Akselerometer tidak tersedia")
        pakaiSensorLangkah =
            tahapBaru == Tahap.LANGKAH && bolehMembacaLangkah(konteks) &&
                dengarkan(Sensor.TYPE_STEP_DETECTOR)
        Log.i(LABEL_LOG, "Tahap $tahapBaru, sensor langkah asli: $pakaiSensorLangkah")
    }

    fun berhenti() = pengelola.unregisterListener(this)

    override fun onSensorChanged(kejadian: SensorEvent) {
        val waktuMs = kejadian.timestamp / NANO_PER_MILI
        if (kejadian.sensor.type == Sensor.TYPE_STEP_DETECTOR) {
            hitungLangkah(waktuMs)
            return
        }
        val (x, y, z) = kejadian.values
        saringan.terima(x, y, z, waktuMs)
        if (tahap == Tahap.GOYANG) {
            if (penghitungGoyangan.terima(saringan.besar, waktuMs)) saatSah(1)
            return
        }
        if (saringan.besar > PenghitungGoyangan.BATAS_KERAS) penghitungLangkah.guncangan(waktuMs)
        if (!pakaiSensorLangkah && pendeteksiLangkah.terima(saringan.tegak, waktuMs)) {
            hitungLangkah(waktuMs)
        }
    }

    override fun onAccuracyChanged(sensor: Sensor, ketelitian: Int) = Unit

    private fun hitungLangkah(waktuMs: Long) {
        val sah = penghitungLangkah.langkah(waktuMs)
        if (sah > 0) saatSah(sah)
    }

    private fun dengarkan(jenis: Int): Boolean =
        pengelola.getDefaultSensor(jenis)?.let {
            pengelola.registerListener(this, it, SensorManager.SENSOR_DELAY_GAME)
        } ?: false

    companion object {
        private const val LABEL_LOG = "Gugah.Sensor"
        private const val NANO_PER_MILI = 1_000_000L

        /** Izin baru ada sejak Android 10. */
        fun bolehMembacaLangkah(konteks: Context) =
            Build.VERSION.SDK_INT < Build.VERSION_CODES.Q ||
                konteks.checkSelfPermission(Manifest.permission.ACTIVITY_RECOGNITION) ==
                PackageManager.PERMISSION_GRANTED
    }
}
