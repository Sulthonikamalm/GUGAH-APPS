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
import id.gugah.data.CatatanBangun
import id.gugah.data.HasilSesi
import id.gugah.data.KoleksiNada
import id.gugah.data.PengaturanGetar
import id.gugah.data.PenyimpananGugah
import id.gugah.data.SesiDering
import id.gugah.data.Tahap
import id.gugah.getaran.AnalisisNada
import id.gugah.jadwal.PenjadwalAlarm
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow

/** Pemilik sesi dering. Hanya merangkai, keputusan pindah tahap ada di [MesinTahap]. */
class LayananDering : Service() {
    private val penunda = Handler(Looper.getMainLooper())
    private lateinit var kunciBangun: PowerManager.WakeLock
    private lateinit var penyimpanan: PenyimpananGugah
    private lateinit var penjadwal: PenjadwalAlarm
    private lateinit var penjagaVolume: PenjagaVolume
    private lateinit var pengeluarIrama: PengeluarIrama
    private var sesi: SesiDering? = null

    // Wake lock tanpa batas waktu karena masa hidupnya sama dengan layanan ini.
    @SuppressLint("WakelockTimeout")
    override fun onCreate() {
        super.onCreate()
        startForeground(NotifikasiDering.ID, NotifikasiDering(this).buat())
        kunciBangun =
            getSystemService(PowerManager::class.java)
                .newWakeLock(PowerManager.PARTIAL_WAKE_LOCK, "gugah:dering")
        kunciBangun.acquire()
        penyimpanan = PenyimpananGugah(this)
        penjadwal = PenjadwalAlarm(this)
        penjagaVolume = PenjagaVolume(this)
        val koleksiNada = KoleksiNada(this, penyimpanan)
        pengeluarIrama =
            PengeluarIrama(this, koleksiNada, AnalisisNada(this, koleksiNada, penyimpanan))
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        val idAlarm = intent?.data?.schemeSpecificPart
        when {
            intent?.action == AKSI_DARURAT -> akhiri(Pemicu.JALAN_DARURAT)
            sesi == null -> mulai(idAlarm)
            else -> {
                Log.w(LABEL_LOG, "Alarm $idAlarm dilewati karena sesi lain masih berjalan")
                penjadwal.jadwalkanUlang()
            }
        }
        return START_STICKY
    }

    override fun onDestroy() {
        penunda.removeCallbacksAndMessages(null)
        penjagaVolume.berhenti()
        pengeluarIrama.berhenti()
        siaran.value = null
        kunciBangun.release()
        super.onDestroy()
    }

    override fun onBind(intent: Intent?): IBinder? = null

    /** Melanjutkan sesi tersimpan bila ada, supaya HP yang dimatikan tidak membungkam alarm. */
    private fun mulai(idAlarm: String?) {
        val sesiBaru = penyimpanan.ambilSesi() ?: idAlarm?.let(::sesiAwal)
        if (sesiBaru == null) {
            stopSelf()
            return
        }
        penyimpanan.simpanSesi(sesiBaru)
        sesi = sesiBaru

        val sisaMs = sesiBaru.mulaiPutaran + BATAS_BUNYI_MS - System.currentTimeMillis()
        if (sisaMs <= 0) {
            akhiri(Pemicu.BATAS_BUNYI)
            return
        }
        penunda.postDelayed({ akhiri(Pemicu.BATAS_BUNYI) }, sisaMs)
        penjagaVolume.jaga()
        val alarm = penyimpanan.cariAlarm(sesiBaru.idAlarm)
        val pengaturan = alarm?.pengaturanGetar ?: PengaturanGetar.BAWAAN
        pengeluarIrama.mulai(alarm?.idNada, pengaturan, bertahap = true)
        siaran.value = sesiBaru.tahap
        Log.i(LABEL_LOG, "Alarm ${sesiBaru.idAlarm} berbunyi, sesi sejak ${sesiBaru.mulaiSesi}")
    }

    private fun sesiAwal(idAlarm: String): SesiDering? {
        val tahap = MesinTahap.pindah(Tahap.TERJADWAL, Pemicu.WAKTU_TIBA) ?: return null
        val sekarang = System.currentTimeMillis()
        return SesiDering(
            idAlarm = idAlarm,
            tahap = tahap,
            mulaiSesi = sekarang,
            mulaiPutaran = sekarang,
            putaran = 1,
            volumeSemula = penjagaVolume.volumeSekarang,
        )
    }

    private fun akhiri(pemicu: Pemicu) {
        val sesiAkhir = sesi
        if (sesiAkhir == null || MesinTahap.pindah(sesiAkhir.tahap, pemicu) != Tahap.SELESAI) {
            Log.w(LABEL_LOG, "Transisi $pemicu dari ${sesiAkhir?.tahap} ditolak")
            if (sesiAkhir == null) stopSelf()
            return
        }
        val hasil =
            if (pemicu == Pemicu.JALAN_DARURAT) HasilSesi.DARURAT else HasilSesi.TIDAK_TERBANGUN
        penyimpanan.tambahCatatan(
            CatatanBangun(
                idAlarm = sesiAkhir.idAlarm,
                mulaiSesi = sesiAkhir.mulaiSesi,
                selesaiSesi = System.currentTimeMillis(),
                putaran = sesiAkhir.putaran,
                hasil = hasil,
            ),
        )
        penyimpanan.cariAlarm(sesiAkhir.idAlarm)?.takeIf { it.sekaliPakai }?.let {
            penyimpanan.simpanAlarm(it.copy(aktif = false))
        }
        penyimpanan.hapusSesi()
        sesi = null

        penjagaVolume.kembalikan(sesiAkhir.volumeSemula)
        penjadwal.jadwalkanUlang()
        Log.i(LABEL_LOG, "Sesi ${sesiAkhir.idAlarm} selesai dengan hasil $hasil")
        stopSelf()
    }

    companion object {
        private const val LABEL_LOG = "Gugah.Dering"
        private const val AKSI_DARURAT = "id.gugah.DARURAT"
        private const val BATAS_BUNYI_MS = 60 * 60 * 1_000L
        private val siaran = MutableStateFlow<Tahap?>(null)

        /** Kosong berarti tidak ada sesi yang sedang berjalan. */
        val tahapBerjalan: StateFlow<Tahap?> = siaran.asStateFlow()

        fun bunyikan(konteks: Context, idAlarm: String): Intent =
            Intent(konteks, LayananDering::class.java)
                .setData(Uri.fromParts("gugah", idAlarm, null))

        fun jalanDarurat(konteks: Context): Intent =
            Intent(konteks, LayananDering::class.java).setAction(AKSI_DARURAT)
    }
}
