package id.gugah.data

/** Hari memakai angka 1 (Senin) sampai 7 (Minggu). Daftar kosong berarti sekali pakai. */
data class Alarm(
    val id: String,
    val jam: Int,
    val menit: Int,
    val hari: List<Int>,
    val label: String,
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
}

data class JadwalBerikutnya(val idAlarm: String, val waktuBunyi: Long)

data class PengaturanGetar(
    val kerapatan: Int,
    val kekuatan: Int,
    val tambahan: List<TambahanGetar>,
)

data class TambahanGetar(
    val mulaiMs: Long,
    val durasiMs: Long,
    val kekuatan: Int,
    val ulangTiapMs: Long?,
)

data class Nada(val id: String, val nama: String, val durasiMs: Long, val bawaan: Boolean)

enum class Tahap { TERJADWAL, GOYANG, LANGKAH, JEDA_CEK, CEK_ULANG, SELESAI }

/** `volumeSemula` disimpan agar volume HP tetap bisa dikembalikan setelah HP menyala ulang. */
data class SesiDering(
    val idAlarm: String,
    val tahap: Tahap,
    val hitungan: Int,
    val mulaiSesi: Long,
    val mulaiPutaran: Long,
    val putaran: Int,
    val cekUlangPada: Long?,
    val volumeSemula: Int,
)

enum class SumberKeadaan { DERING, BUKA_KUNCI }

data class KeadaanDering(
    val sumber: SumberKeadaan,
    val tahap: Tahap,
    val hitungan: Int,
    val target: Int,
    val sisaDetik: Int?,
)

enum class HasilSesi { BANGUN, TIDAK_TERBANGUN, DARURAT }

data class CatatanBangun(
    val idAlarm: String,
    val mulaiSesi: Long,
    val selesaiSesi: Long,
    val putaran: Int,
    val hasil: HasilSesi,
)

enum class JenisSyarat { ALARM_TEPAT, NOTIFIKASI, LAYAR_PENUH, BATERAI, JANGAN_GANGGU }

enum class StatusSyarat { TERPENUHI, BELUM, PERLU_KONFIRMASI }

data class HasilPeriksa(val jenis: JenisSyarat, val status: StatusSyarat, val wajib: Boolean)
