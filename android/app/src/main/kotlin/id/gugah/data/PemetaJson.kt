package id.gugah.data

import org.json.JSONArray
import org.json.JSONObject

/** Satu-satunya pemetaan JSON di Kotlin, dipakai penyimpanan dan jembatan. */
object PemetaJson {
    fun keJson(alarm: Alarm): JSONObject =
        JSONObject()
            .put("id", alarm.id)
            .put("jam", alarm.jam)
            .put("menit", alarm.menit)
            .put("hari", JSONArray(alarm.hari))
            .put("label", alarm.label)
            .put("catatan", alarm.catatan)
            .put("aktif", alarm.aktif)
            .put("idNada", alarm.idNada)
            .put("pengaturanGetar", keJson(alarm.pengaturanGetar))
            .put("tantangan", JSONObject(alarm.tantangan.mapKeys { (tahap, _) -> tahap.name }))
            .put("disimpanPada", alarm.disimpanPada)

    fun alarm(json: JSONObject) =
        Alarm(
            id = json.getString("id"),
            jam = json.getInt("jam"),
            menit = json.getInt("menit"),
            hari = json.getJSONArray("hari").let { hari -> List(hari.length(), hari::getInt) },
            label = json.getString("label"),
            catatan = json.optString("catatan"), // Belum ada di alarm versi lama.
            aktif = json.getBoolean("aktif"),
            idNada = json.getString("idNada"),
            pengaturanGetar = pengaturanGetar(json.getJSONObject("pengaturanGetar")),
            tantangan = tantangan(json),
            disimpanPada = json.getLong("disimpanPada"),
        )

    private fun tantangan(json: JSONObject): Map<Tahap, Int> {
        val isi = json.optJSONObject("tantangan")
        // Alarm versi lama selalu memakai goyangan lalu langkah.
            ?: return mapOf(
                Tahap.GOYANG to json.getInt("targetGoyangan"),
                Tahap.LANGKAH to json.getInt("targetLangkah"),
            )
        return isi.keys().asSequence().associate { Tahap.valueOf(it) to isi.getInt(it) }
    }

    private fun keJson(pengaturan: PengaturanGetar): JSONObject =
        JSONObject()
            .put("kerapatan", pengaturan.kerapatan)
            .put("kekuatan", pengaturan.kekuatan)
            .put("tambahan", keLarik(pengaturan.tambahan, ::keJson))

    fun pengaturanGetar(json: JSONObject) =
        PengaturanGetar(
            kerapatan = json.getInt("kerapatan"),
            kekuatan = json.getInt("kekuatan"),
            tambahan = dariLarik(json.getJSONArray("tambahan"), ::tambahanGetar),
        )

    private fun keJson(tambahan: TambahanGetar): JSONObject =
        JSONObject()
            .put("mulaiMs", tambahan.mulaiMs)
            .put("durasiMs", tambahan.durasiMs)
            .put("kekuatan", tambahan.kekuatan)
            .put("ulangTiapMs", tambahan.ulangTiapMs ?: JSONObject.NULL)

    private fun tambahanGetar(json: JSONObject) =
        TambahanGetar(
            mulaiMs = json.getLong("mulaiMs"),
            durasiMs = json.getLong("durasiMs"),
            kekuatan = json.getInt("kekuatan"),
            ulangTiapMs = angkaAtauKosong(json, "ulangTiapMs"),
        )

    fun keJson(hentakan: Hentakan): JSONObject =
        JSONObject()
            .put("mulaiMs", hentakan.mulaiMs)
            .put("durasiMs", hentakan.durasiMs)
            .put("kekuatan", hentakan.kekuatan)

    fun keJson(nada: Nada): JSONObject =
        JSONObject()
            .put("id", nada.id)
            .put("nama", nada.nama)
            .put("durasiMs", nada.durasiMs)
            .put("bawaan", nada.bawaan)

    fun nada(json: JSONObject) =
        Nada(
            id = json.getString("id"),
            nama = json.getString("nama"),
            durasiMs = json.getLong("durasiMs"),
            bawaan = json.getBoolean("bawaan"),
        )

    fun keJson(sesi: SesiDering): JSONObject =
        JSONObject()
            .put("idAlarm", sesi.idAlarm)
            .put("tahap", sesi.tahap.name)
            .put("hitungan", sesi.hitungan)
            .put("mulaiSesi", sesi.mulaiSesi)
            .put("mulaiPutaran", sesi.mulaiPutaran)
            .put("putaran", sesi.putaran)
            .put("tenggat", sesi.tenggat ?: JSONObject.NULL)
            .put("volumeSemula", sesi.volumeSemula)

    fun sesi(json: JSONObject) =
        SesiDering(
            idAlarm = json.getString("idAlarm"),
            tahap = Tahap.valueOf(json.getString("tahap")),
            hitungan = json.getInt("hitungan"),
            mulaiSesi = json.getLong("mulaiSesi"),
            mulaiPutaran = json.getLong("mulaiPutaran"),
            putaran = json.getInt("putaran"),
            tenggat = angkaAtauKosong(json, "tenggat"),
            volumeSemula = json.getInt("volumeSemula"),
        )

    fun keJson(jadwal: JadwalBerikutnya): JSONObject =
        JSONObject().put("idAlarm", jadwal.idAlarm).put("waktuBunyi", jadwal.waktuBunyi)

    fun keJson(keadaan: KeadaanDering): JSONObject =
        JSONObject()
            .put("tahap", keadaan.tahap.name)
            .put("hitungan", keadaan.hitungan)
            .put("target", keadaan.target)
            .put("sisaDetik", keadaan.sisaDetik ?: JSONObject.NULL)
            .put("catatan", keadaan.catatan)

    fun keJson(catatan: CatatanBangun): JSONObject =
        JSONObject()
            .put("idAlarm", catatan.idAlarm)
            .put("mulaiSesi", catatan.mulaiSesi)
            .put("selesaiSesi", catatan.selesaiSesi)
            .put("putaran", catatan.putaran)
            .put("hasil", catatan.hasil.name)

    fun catatan(json: JSONObject) =
        CatatanBangun(
            idAlarm = json.getString("idAlarm"),
            mulaiSesi = json.getLong("mulaiSesi"),
            selesaiSesi = json.getLong("selesaiSesi"),
            putaran = json.getInt("putaran"),
            hasil = HasilSesi.valueOf(json.getString("hasil")),
        )

    fun keJson(hasil: HasilPeriksa): JSONObject =
        JSONObject().put("jenis", hasil.jenis.name).put("status", hasil.status.name)

    fun <T> keLarik(daftar: List<T>, keJson: (T) -> JSONObject) = JSONArray(daftar.map(keJson))

    fun <T> dariLarik(larik: JSONArray, dariJson: (JSONObject) -> T): List<T> =
        List(larik.length()) { dariJson(larik.getJSONObject(it)) }

    private fun angkaAtauKosong(json: JSONObject, kunci: String): Long? =
        if (json.isNull(kunci)) null else json.getLong(kunci)
}
