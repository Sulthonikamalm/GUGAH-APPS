package id.gugah.jadwal

import id.gugah.data.Alarm
import java.time.Instant
import java.time.LocalTime
import java.time.ZoneId

/** Menghitung waktu bunyi dari jam setempat. Logika murni, waktu selalu diterima dari luar. */
object HitungJadwal {
    const val BATAS_TERLEWAT_MS = 60 * 60 * 1_000L
    private const val HARI_SEMINGGU = 7L

    /** Waktu bunyi pertama yang benar-benar sesudah [setelah]. */
    fun waktuBerikutnya(alarm: Alarm, setelah: Long, zona: ZoneId): Long {
        val hariAwal = Instant.ofEpochMilli(setelah).atZone(zona).toLocalDate()
        val jam = LocalTime.of(alarm.jam, alarm.menit)
        return (0L..HARI_SEMINGGU)
            .map(hariAwal::plusDays)
            .filter { alarm.sekaliPakai || it.dayOfWeek.value in alarm.hari }
            .map { it.atTime(jam).atZone(zona).toInstant().toEpochMilli() }
            .first { it > setelah }
    }

    /**
     * Waktu bunyi yang harus dipasang sekarang. Hasilnya bisa sudah lewat paling lama 60 menit,
     * artinya alarm terlewat karena HP mati dan harus segera dibunyikan. Hasil kosong berarti
     * alarm sekali pakai sudah lewat terlalu lama.
     *
     * [ditanganiSampai] adalah waktu terakhir ketika semua alarm sebelumnya sudah diurus.
     */
    fun jadwalAktif(alarm: Alarm, ditanganiSampai: Long, sekarang: Long, zona: ZoneId): Long? {
        // Dibatasi waktu sekarang agar jam HP yang dimundurkan tidak membuat alarm terlewat.
        val acuan = minOf(sekarang, maxOf(alarm.disimpanPada, ditanganiSampai))
        val pertama = waktuBerikutnya(alarm, acuan, zona)
        val palingLama = sekarang - BATAS_TERLEWAT_MS
        return when {
            pertama >= palingLama -> pertama
            alarm.sekaliPakai -> null
            else -> waktuBerikutnya(alarm, palingLama - 1, zona)
        }
    }
}
