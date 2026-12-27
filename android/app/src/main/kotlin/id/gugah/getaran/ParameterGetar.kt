package id.gugah.getaran

/** Semua nilai yang disetel bersama pemilik, sesuai bagian 6 PRD dan perubahan yang disetujui. */
object ParameterGetar {
    const val BINGKAI_MS = 20L
    const val BATAS_ANALISIS_MS = 120_000L

    /** Lama pola yang dikirim sekali jalan. Pendek agar getaran cepat kembali saat layar mati. */
    const val JENDELA_MS = 500L
    const val JEDA_MINIMAL_MS = 20L
    const val KOSONG_TERLAMA_MS = 2_000L

    const val KEKUATAN_PENUH = 255

    class Kerapatan(val ambang: Float, val jarakMinimalMs: Long)

    /** Hentakan memanjang mengikuti dentuman lagu, dari [panjangMs] sampai [terpanjangMs]. */
    class Kekuatan(val panjangMs: Long, val terpanjangMs: Long, val batasBawah: Int)

    private val daftarKerapatan =
        listOf(
            Kerapatan(1.80f, 1_000),
            Kerapatan(1.60f, 700),
            Kerapatan(1.40f, 450),
            Kerapatan(1.25f, 300),
            Kerapatan(1.10f, 180),
        )
    private val daftarKekuatan =
        listOf(
            Kekuatan(80, 240, 120),
            Kekuatan(140, 900, 180),
            Kekuatan(220, 2_000, 255),
        )

    fun kerapatan(tingkat: Int) = daftarKerapatan[tingkat - 1]

    fun kekuatan(tingkat: Int) = daftarKekuatan[tingkat - 1]
}
