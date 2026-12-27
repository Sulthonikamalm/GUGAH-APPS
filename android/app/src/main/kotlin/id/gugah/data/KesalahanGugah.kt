package id.gugah.data

/** Kode yang dikenal Flutter, sesuai kontrak jembatan. */
enum class KodeKesalahan {
    DATA_RUSAK,
    SESI_AKTIF,
    SYARAT_BELUM_TERPENUHI,
    NADA_TIDAK_ADA,
    FORMAT_TIDAK_DIDUKUNG,
    RUANG_PENUH,
    TAHAP_TIDAK_SESUAI,
    TIDAK_DIKENAL,
}

class KesalahanGugah(val kode: KodeKesalahan, sebab: Exception? = null) :
    Exception(kode.name, sebab)
