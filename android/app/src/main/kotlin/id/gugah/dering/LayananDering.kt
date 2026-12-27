package id.gugah.dering

import android.annotation.SuppressLint
import android.app.Service
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.os.PowerManager
import android.util.Log
import id.gugah.data.Alarm
import id.gugah.data.CatatanBangun
import id.gugah.data.HasilSesi
import id.gugah.data.KeadaanDering
import id.gugah.data.KoleksiNada
import id.gugah.data.PengaturanGetar
import id.gugah.data.PenyimpananGugah
import id.gugah.data.SesiDering
import id.gugah.data.Tahap
import id.gugah.getaran.AnalisisNada
import id.gugah.jadwal.PenjadwalAlarm
import id.gugah.tantangan.PembacaSensor
import java.io.IOException
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow

/** Pemilik sesi dering. Hanya merangkai, keputusan pindah tahap ada di [MesinTahap]. */
class LayananDering : Service() {
    private val penunda = Handler(Looper.getMainLooper())
    private val suaraPenuhLagi = Runnable { pengeluarIrama.redam(false) }
    private lateinit var kunciBangun: PowerManager.WakeLock
    private lateinit var notifikasi: NotifikasiDering
    private lateinit var penyimpanan: PenyimpananGugah
    private lateinit var penjadwal: PenjadwalAlarm
    private lateinit var penjagaVolume: PenjagaVolume
    private lateinit var pengeluarIrama: PengeluarIrama
    private lateinit var pembacaSensor: PembacaSensor
    private var sesi: SesiDering? = null
    private var alarm: Alarm? = null

    // Wake lock tanpa batas waktu karena masa hidupnya sama dengan layanan ini.
    @SuppressLint("WakelockTimeout")
    override fun onCreate() {
        super.onCreate()
        notifikasi = NotifikasiDering(this)
        notifikasi.tampilkan(null)
        kunciBangun =
            getSystemService(PowerManager::class.java)
                .newWakeLock(PowerManager.PARTIAL_WAKE_LOCK, "gugah:dering")
        kunciBangun.acquire()
        penyimpanan = PenyimpananGugah(this)
        penjadwal = PenjadwalAlarm(this)
        penjagaVolume = PenjagaVolume(this)
        val koleksiNada = KoleksiNada(this, penyimpanan)
        pengeluarIrama = PengeluarIrama(this, koleksiNada, AnalisisNada(koleksiNada, penyimpanan))
        pembacaSensor = PembacaSensor(this, ::gerakanSah)
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        when (intent?.action) {
            AKSI_DARURAT -> pindah(Pemicu.JALAN_DARURAT)
            AKSI_JAWAB -> pindah(Pemicu.DIJAWAB)
            else -> alarmTiba(intent?.data?.schemeSpecificPart)
        }
        return START_STICKY
    }

    override fun onDestroy() {
        penunda.removeCallbacksAndMessages(null)
        pembacaSensor.berhenti()
        penjagaVolume.berhenti()
        pengeluarIrama.berhenti()
        siaran.value = null
        kunciBangun.release()
        super.onDestroy()
    }

    override fun onBind(intent: Intent?): IBinder? = null

    private fun alarmTiba(idAlarm: String?) {
        val berjalan = sesi
        when {
            berjalan == null -> mulaiAtauLanjutkan(idAlarm)
            berjalan.tahap == Tahap.JEDA_CEK && berjalan.idAlarm == idAlarm -> pindah(Pemicu.JEDA_HABIS)
            else -> {
                Log.w(LABEL_LOG, "Alarm $idAlarm dilewati karena sesi lain masih berjalan")
                penjadwal.jadwalkanUlang()
            }
        }
    }

    /** Sesi tersimpan didahulukan, supaya HP yang dimatikan tidak membungkam alarm. */
    private fun mulaiAtauLanjutkan(idAlarm: String?) {
        val tujuan = penyimpanan.ambilSesi() ?: idAlarm?.let(::sesiAwal)
        if (tujuan == null) {
            stopSelf()
            return
        }
        alarm = penyimpanan.cariAlarm(tujuan.idAlarm)
        masuk(tujuan)
    }

    private fun sesiAwal(idAlarm: String): SesiDering? {
        val tahap = MesinTahap.pindah(Tahap.TERJADWAL, Pemicu.WAKTU_TIBA) ?: return null
        val sekarang = System.currentTimeMillis()
        return SesiDering(
            idAlarm = idAlarm,
            tahap = tahap,
            hitungan = 0,
            mulaiSesi = sekarang,
            mulaiPutaran = sekarang,
            putaran = 1,
            tenggat = null,
            volumeSemula = penjagaVolume.volumeSekarang,
        )
    }

    private fun pindah(pemicu: Pemicu) {
        val lama = sesi
        val tahap = lama?.let { MesinTahap.pindah(it.tahap, pemicu) }
        if (tahap == null) {
            Log.w(LABEL_LOG, "Transisi $pemicu dari ${lama?.tahap} ditolak")
            if (lama == null) stopSelf()
            return
        }
        Log.i(LABEL_LOG, "${lama.tahap} ke $tahap karena $pemicu")
        val sekarang = System.currentTimeMillis()
        val baru = lama.copy(tahap = tahap, hitungan = 0, tenggat = null)
        when (tahap) {
            Tahap.JEDA_CEK -> masuk(baru.copy(tenggat = sekarang + LAMA_JEDA_CEK_MS))
            Tahap.CEK_ULANG -> masuk(baru.copy(tenggat = sekarang + BATAS_JAWAB_MS))
            Tahap.GOYANG -> masuk(baru.copy(mulaiPutaran = sekarang, putaran = lama.putaran + 1))
            Tahap.SELESAI -> akhiri(lama, pemicu)
            else -> masuk(baru)
        }
    }

    /** Setiap perubahan tahap disimpan sebelum efeknya dijalankan. */
    private fun masuk(baru: SesiDering) {
        catat { penyimpanan.simpanSesi(baru) }
        sesi = baru
        penunda.removeCallbacksAndMessages(null)
        siarkan(baru)
        when (baru.tahap) {
            Tahap.JEDA_CEK -> {
                hening(baru)
                penjadwal.jadwalkanCekUlang(baru)
            }
            Tahap.CEK_ULANG -> {
                hening(baru)
                pengeluarIrama.ketuk()
                pindahPada(baru.tenggat ?: 0L, Pemicu.TIDAK_DIJAWAB)
            }
            else -> berbunyi(baru)
        }
    }

    private fun berbunyi(kini: SesiDering) {
        pindahPada(kini.mulaiPutaran + BATAS_BUNYI_MS, Pemicu.BATAS_BUNYI)
        penjagaVolume.jaga()
        val pengaturan = alarm?.pengaturanGetar ?: PengaturanGetar.BAWAAN
        pengeluarIrama.mulai(alarm?.idNada, kini.mulaiSesi, pengaturan, bertahap = true)
        pembacaSensor.mulai(kini.tahap)
        // Motor getar mengganggu sensor langkah, jadi pemilik diberi waktu mulai berjalan.
        if (kini.tahap == Tahap.LANGKAH) redamSebentar()
    }

    private fun hening(kini: SesiDering) {
        pembacaSensor.berhenti()
        pengeluarIrama.berhenti()
        penjagaVolume.kembalikan(kini.volumeSemula)
    }

    private fun gerakanSah(jumlah: Int) {
        val lama = sesi ?: return
        val baru = lama.copy(hitungan = lama.hitungan + jumlah)
        if (baru.hitungan >= target(baru.tahap)) {
            pindah(Pemicu.TARGET_TERCAPAI)
            return
        }
        sesi = baru
        if (baru.hitungan / SIMPAN_SETIAP != lama.hitungan / SIMPAN_SETIAP) {
            catat { penyimpanan.simpanSesi(baru) }
        }
        siarkan(baru)
        if (baru.tahap == Tahap.LANGKAH) redamSebentar()
    }

    /** Ruang HP yang penuh tidak boleh menghalangi alarm berbunyi maupun berhenti. */
    private fun catat(tulis: () -> Unit) {
        try {
            tulis()
        } catch (sebab: IOException) {
            Log.e(LABEL_LOG, "Keadaan sesi tidak bisa disimpan", sebab)
        }
    }

    private fun target(tahap: Tahap): Int =
        when (tahap) {
            Tahap.GOYANG -> alarm?.targetGoyangan ?: Alarm.TARGET_GOYANGAN
            Tahap.LANGKAH -> alarm?.targetLangkah ?: Alarm.TARGET_LANGKAH
            else -> 0
        }

    /** Selama pemilik berjalan, getaran berhenti dan suara mengecil sebagai hadiahnya. */
    private fun redamSebentar() {
        pengeluarIrama.redam(true)
        penunda.removeCallbacks(suaraPenuhLagi)
        penunda.postDelayed(suaraPenuhLagi, LAMA_REDAM_MS)
    }

    private fun pindahPada(waktu: Long, pemicu: Pemicu) {
        val sisaMs = maxOf(0L, waktu - System.currentTimeMillis())
        penunda.postDelayed({ pindah(pemicu) }, sisaMs)
    }

    private fun siarkan(kini: SesiDering) {
        val sisaMs = kini.tenggat?.let { maxOf(0L, it - System.currentTimeMillis()) }
        val keadaan =
            KeadaanDering(
                tahap = kini.tahap,
                hitungan = kini.hitungan,
                target = target(kini.tahap),
                sisaDetik = sisaMs?.let { (it / MS_PER_DETIK).toInt() },
                catatan = alarm?.catatan.orEmpty(),
            )
        siaran.value = keadaan
        notifikasi.tampilkan(keadaan)
    }

    private fun akhiri(lama: SesiDering, pemicu: Pemicu) {
        val hasil =
            when (pemicu) {
                Pemicu.DIJAWAB -> HasilSesi.BANGUN
                Pemicu.JALAN_DARURAT -> HasilSesi.DARURAT
                else -> HasilSesi.TIDAK_TERBANGUN
            }
        val sekarang = System.currentTimeMillis()
        val catatan = CatatanBangun(lama.idAlarm, lama.mulaiSesi, sekarang, lama.putaran, hasil)
        catat { penyimpanan.tambahCatatan(catatan) }
        penyimpanan.cariAlarm(lama.idAlarm)?.takeIf { it.sekaliPakai }?.let {
            catat { penyimpanan.simpanAlarm(it.copy(aktif = false)) }
        }
        penyimpanan.hapusSesi()
        sesi = null
        hening(lama)
        penjadwal.jadwalkanUlang(sesiBerakhir = sekarang)
        Log.i(LABEL_LOG, "Sesi ${lama.idAlarm} selesai dengan hasil $hasil")
        stopSelf()
    }

    companion object {
        private const val LABEL_LOG = "Gugah.Dering"
        private const val AKSI_DARURAT = "id.gugah.DARURAT"
        private const val AKSI_JAWAB = "id.gugah.JAWAB"
        private const val MS_PER_DETIK = 1_000L
        private const val BATAS_BUNYI_MS = 60 * 60 * MS_PER_DETIK
        private const val LAMA_JEDA_CEK_MS = 5 * 60 * MS_PER_DETIK
        private const val BATAS_JAWAB_MS = 60 * MS_PER_DETIK
        private const val LAMA_REDAM_MS = 5 * MS_PER_DETIK
        private const val SIMPAN_SETIAP = 5
        private val siaran = MutableStateFlow<KeadaanDering?>(null)

        /** Kosong berarti tidak ada sesi yang sedang berjalan. */
        val keadaan: StateFlow<KeadaanDering?> = siaran.asStateFlow()

        fun bunyikan(konteks: Context, idAlarm: String): Intent =
            Intent(konteks, LayananDering::class.java)
                .setData(Uri.fromParts("gugah", idAlarm, null))

        fun jalanDarurat(konteks: Context): Intent =
            Intent(konteks, LayananDering::class.java).setAction(AKSI_DARURAT)

        fun jawabCekUlang(konteks: Context): Intent =
            Intent(konteks, LayananDering::class.java).setAction(AKSI_JAWAB)
    }
}
