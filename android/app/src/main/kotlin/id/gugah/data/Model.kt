package id.gugah.data

/** Hari memakai angka 1 (Senin) sampai 7 (Minggu). Daftar kosong berarti sekali pakai. */
data class Alarm(
    val id: String,
    val jam: Int,
    val menit: Int,
    val hari: List<Int>,
    val label: String,
    val catatan: String,
    val aktif: Boolean,
    val idNada: String,
    val pengaturanGetar: PengaturanGetar,
    val targetGoyangan: Int,
    val targetLangkah: Int,
    val disimpanPada: Long,
) {
    init {
        require(jam in 0..23 && menit in 0..59) { "Jam alarm tidak sah: $jam.$menit" }
        require(hari.all { it in 1..7 }) { "Hari alarm tidak sah: $hari" }
    }

    val sekaliPakai get() = hari.isEmpty()

    companion object {
        const val TARGET_GOYANGAN = 20
        const val TARGET_LANGKAH = 30
    }
}

data class JadwalBerikutnya(val idAlarm: String, val waktuBunyi: Long)

data class PengaturanGetar(
    val kerapatan: Int,
    val kekuatan: Int,
    val tambahan: List<TambahanGetar>,
) {
    companion object {
        val BAWAAN = PengaturanGetar(kerapatan = 4, kekuatan = 3, tambahan = emptyList())
    }
}

data class TambahanGetar(
    val mulaiMs: Long,
    val durasiMs: Long,
    val kekuatan: Int,
    val ulangTiapMs: Long?,
)

data class Hentakan(val mulaiMs: Long, val durasiMs: Long, val kekuatan: Int)

data class Nada(val id: String, val nama: String, val durasiMs: Long, val bawaan: Boolean)

enum class Tahap { TERJADWAL, GOYANG, LANGKAH, JEDA_CEK, CEK_ULANG, SELESAI }

/**
 * `tenggat` adalah akhir jeda atau batas menjawab cek ulang.
 * `volumeSemula` disimpan agar volume HP tetap bisa dikembalikan setelah HP menyala ulang.
 */
data class SesiDering(
    val idAlarm: String,
    val tahap: Tahap,
    val hitungan: Int,
    val mulaiSesi: Long,
    val mulaiPutaran: Long,
    val putaran: Int,
    val tenggat: Long?,
    val volumeSemula: Int,
)

data class KeadaanDering(
    val tahap: Tahap,
    val hitungan: Int,
    val target: Int,
    val sisaDetik: Int?,
    val catatan: String,
)

enum class HasilSesi { BANGUN, TIDAK_TERBANGUN, DARURAT }

data class CatatanBangun(
    val idAlarm: String,
    val mulaiSesi: Long,
    val selesaiSesi: Long,
    val putaran: Int,
    val hasil: HasilSesi,
)

enum class JenisSyarat { ALARM_TEPAT, NOTIFIKASI, LAYAR_PENUH, SENSOR_LANGKAH, BATERAI, JANGAN_GANGGU }

enum class StatusSyarat { TERPENUHI, BELUM }

data class HasilPeriksa(val jenis: JenisSyarat, val status: StatusSyarat)
