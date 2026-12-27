package id.gugah.jembatan

import android.content.Intent
import android.net.Uri
import android.util.Log
import id.gugah.AktivitasUtama
import id.gugah.data.Alarm
import id.gugah.data.DataRusak
import id.gugah.data.JenisSyarat
import id.gugah.data.KesalahanGugah
import id.gugah.data.KodeKesalahan
import id.gugah.data.KoleksiNada
import id.gugah.data.NadaBergilir
import id.gugah.data.PemetaJson
import id.gugah.data.PengaturanGetar
import id.gugah.data.PenyimpananGugah
import id.gugah.data.Tahap
import id.gugah.dering.LayananDering
import id.gugah.dering.PengeluarIrama
import id.gugah.getaran.AnalisisNada
import id.gugah.jadwal.PenjadwalAlarm
import id.gugah.kesiapan.PemeriksaKesiapan
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.IOException
import java.util.UUID
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.CompletableDeferred
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Job
import kotlinx.coroutines.MainScope
import kotlinx.coroutines.cancel
import kotlinx.coroutines.launch
import org.json.JSONObject

/** Menerima perintah Flutter dan menyiarkan keadaan dering. Semua data dikirim sebagai JSON. */
class LayananJembatan(private val aktivitas: AktivitasUtama, pengirim: BinaryMessenger) {
    private val lingkup: CoroutineScope = MainScope()
    private val penyimpanan = PenyimpananGugah(aktivitas)
    private val koleksiNada = KoleksiNada(aktivitas, penyimpanan)
    private val penjadwal = PenjadwalAlarm(aktivitas)
    private val pemeriksa = PemeriksaKesiapan(aktivitas)
    private val analisisNada = AnalisisNada(koleksiNada, penyimpanan)
    private val pratinjau = PengeluarIrama(aktivitas, koleksiNada, analisisNada)
    private var berkasDipilih: CompletableDeferred<Uri?>? = null

    init {
        MethodChannel(pengirim, "gugah/perintah").setMethodCallHandler { panggilan, hasil ->
            lingkup.launch { jawab(panggilan, hasil) }
        }
        EventChannel(pengirim, "gugah/dering").setStreamHandler(PenyiarDering())
        lingkup.launch { LayananDering.keadaan.collect { if (it != null) hentikanPratinjau() } }
    }

    fun terimaBerkas(berkas: Uri?) {
        berkasDipilih?.complete(berkas)
    }

    fun hentikanPratinjau() = pratinjau.berhenti()

    fun tutup() {
        hentikanPratinjau()
        lingkup.cancel()
    }

    private suspend fun jawab(panggilan: MethodCall, hasil: MethodChannel.Result) {
        try {
            hasil.success(jalankan(panggilan))
        } catch (salah: KesalahanGugah) {
            Log.w(LABEL_LOG, "${panggilan.method} ditolak", salah)
            hasil.error(salah.kode.name, null, null)
        } catch (rusak: DataRusak) {
            Log.e(LABEL_LOG, "${panggilan.method} menemukan data rusak", rusak)
            // Disingkirkan setelah pasti dilaporkan, supaya kehilangan data tidak tertutupi.
            rusak.berkas.singkirkan()
            hasil.error(KodeKesalahan.DATA_RUSAK.name, null, null)
        } catch (sebab: IOException) {
            Log.e(LABEL_LOG, "${panggilan.method} gagal menulis berkas", sebab)
            hasil.error(KodeKesalahan.RUANG_PENUH.name, null, null)
        } catch (batal: CancellationException) {
            throw batal
        } catch (sebab: RuntimeException) {
            // Kesalahan di layar pengaturan tidak boleh mematikan proses yang sama dengan dering.
            Log.e(LABEL_LOG, "${panggilan.method} gagal", sebab)
            hasil.error(KodeKesalahan.TIDAK_DIKENAL.name, null, null)
        }
    }

    private suspend fun jalankan(panggilan: MethodCall): String? {
        when (panggilan.method) {
            "ambilSemuaAlarm" ->
                return PemetaJson.keLarik(penyimpanan.ambilSemuaAlarm(), PemetaJson::keJson).toString()
            "ambilJadwalBerikutnya" ->
                return penjadwal.jadwalBerikutnya()?.let { PemetaJson.keJson(it).toString() }
            "simpanAlarm" ->
                return PemetaJson.keJson(simpanAlarm(PemetaJson.alarm(JSONObject(teks(panggilan)))))
                    .toString()
            "hapusAlarm" -> hapusAlarm(teks(panggilan))
            "ambilSemuaNada" ->
                return PemetaJson.keLarik(koleksiNada.semua(), PemetaJson::keJson).toString()
            "pilihNada" -> return pilihNada()
            "susunPola" -> {
                val (idNada, pengaturan) = nadaDanGetar(panggilan)
                val pola = analisisNada.pola(idNada, pengaturan)
                return PemetaJson.keLarik(pola.hentakan, PemetaJson::keJson).toString()
            }
            "mulaiPratinjau" -> {
                if (LayananDering.keadaan.value != null) throw KesalahanGugah(KodeKesalahan.SESI_AKTIF)
                val (idNada, pengaturan) = nadaDanGetar(panggilan)
                pratinjau.mulai(idNada, System.currentTimeMillis(), pengaturan, bertahap = false)
            }
            "hentikanPratinjau" -> hentikanPratinjau()
            "pakaiJalanDarurat" ->
                perintahkan(LayananDering.jalanDarurat(aktivitas)) { it != Tahap.JEDA_CEK }
            "jawabCekUlang" ->
                perintahkan(LayananDering.jawabCekUlang(aktivitas)) { it == Tahap.CEK_ULANG }
            "laporkanTantangan" ->
                perintahkan(LayananDering.laporkan(aktivitas, teks(panggilan) == JAWABAN_BENAR)) {
                    it.diLayar
                }
            "periksaKesiapan" ->
                return PemetaJson.keLarik(pemeriksa.periksa(), PemetaJson::keJson).toString()
            "bukaPengaturan" -> {
                val jenis = JenisSyarat.valueOf(teks(panggilan))
                if (jenis == JenisSyarat.SENSOR_LANGKAH) aktivitas.mintaIzinLangkah()
                else pemeriksa.bukaPengaturan(jenis)
            }
            else -> error("Perintah tidak dikenal: ${panggilan.method}")
        }
        return null
    }

    private fun teks(panggilan: MethodCall): String = panggilan.arguments<String>().orEmpty()

    private fun perintahkan(perintah: Intent, sesuai: (Tahap) -> Boolean) {
        val tahap = LayananDering.keadaan.value?.tahap
        if (tahap == null || !sesuai(tahap)) throw KesalahanGugah(KodeKesalahan.TAHAP_TIDAK_SESUAI)
        aktivitas.startService(perintah)
    }

    private fun nadaDanGetar(panggilan: MethodCall): Pair<String, PengaturanGetar> {
        val json = JSONObject(teks(panggilan))
        val idNada = json.getString("idNada")
        if (!koleksiNada.ada(idNada)) throw KesalahanGugah(KodeKesalahan.NADA_TIDAK_ADA)
        return koleksiNada.tentukan(idNada, System.currentTimeMillis()) to
            PemetaJson.pengaturanGetar(json.getJSONObject("pengaturan"))
    }

    private fun simpanAlarm(masukan: Alarm): Alarm {
        tolakBilaSesiAktif(masukan.id)
        if (masukan.aktif && !pemeriksa.syaratWajibLengkap()) {
            throw KesalahanGugah(KodeKesalahan.SYARAT_BELUM_TERPENUHI)
        }
        val alarm =
            masukan.copy(
                id = masukan.id.ifEmpty { UUID.randomUUID().toString() },
                disimpanPada = System.currentTimeMillis(),
            )
        penyimpanan.simpanAlarm(alarm)
        penjadwal.jadwalkanUlang()
        // Dianalisis sekarang supaya getarannya langsung cocok saat alarm berbunyi.
        lingkup.launch {
            val perluDisiapkan =
                if (alarm.idNada == NadaBergilir.ID) koleksiNada.yangBergilir() else listOf(alarm.idNada)
            perluDisiapkan.forEach { analisisNada.energi(it) }
        }
        koleksiNada.hapusYangTidakDipakai(penyimpanan.ambilSemuaAlarm().map { it.idNada }.toSet())
        return alarm
    }

    private fun hapusAlarm(id: String) {
        tolakBilaSesiAktif(id)
        penyimpanan.hapusAlarm(id)
        penjadwal.batalkan(id)
    }

    private fun tolakBilaSesiAktif(idAlarm: String) {
        if (penyimpanan.ambilSesi()?.idAlarm == idAlarm) throw KesalahanGugah(KodeKesalahan.SESI_AKTIF)
    }

    private suspend fun pilihNada(): String? {
        berkasDipilih?.complete(null)
        val menunggu = CompletableDeferred<Uri?>().also { berkasDipilih = it }
        aktivitas.bukaPemilihNada()
        return menunggu.await()?.let { PemetaJson.keJson(koleksiNada.salin(it)).toString() }
    }

    private inner class PenyiarDering : EventChannel.StreamHandler {
        private var langganan: Job? = null

        override fun onListen(argumen: Any?, saluran: EventChannel.EventSink) {
            langganan =
                lingkup.launch {
                    LayananDering.keadaan.collect { keadaan ->
                        saluran.success(keadaan?.let { PemetaJson.keJson(it).toString() })
                    }
                }
        }

        override fun onCancel(argumen: Any?) {
            langganan?.cancel()
        }
    }

    private companion object {
        const val LABEL_LOG = "Gugah.Jembatan"
        const val JAWABAN_BENAR = "BENAR"
    }
}
