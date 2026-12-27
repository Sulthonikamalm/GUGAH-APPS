package id.gugah.getaran

import id.gugah.data.Hentakan
import id.gugah.data.PengaturanGetar
import id.gugah.data.TambahanGetar
import id.gugah.getaran.ParameterGetar.JEDA_MINIMAL_MS

/** Bagian getaran dengan kekuatan tetap. Kekuatan nol berarti diam. */
data class Ruas(val lamaMs: Long, val kekuatan: Int)

/** Hentakan sepanjang satu putaran nada. */
class PolaGetar(val hentakan: List<Hentakan>, private val panjangMs: Long) {
    /** Untuk motor yang hanya bisa nyala atau mati: kekuatan diganti lama getar. */
    fun tanpaKekuatan(): PolaGetar =
        PolaGetar(
            hentakan.map {
                val lama = it.durasiMs * it.kekuatan / ParameterGetar.KEKUATAN_PENUH
                it.copy(
                    durasiMs = maxOf(lama, minOf(it.durasiMs, PALING_PENDEK_MS)),
                    kekuatan = ParameterGetar.KEKUATAN_PENUH,
                )
            },
            panjangMs,
        )

    /** Potongan pola mulai dari posisi suara, tersambung ke awal saat nada berputar. */
    fun jendela(posisiMs: Long, lamaMs: Long): List<Ruas> {
        val hasil = mutableListOf<Ruas>()
        var sisa = lamaMs
        var posisi = posisiMs % panjangMs
        while (sisa > 0) {
            val lama = minOf(sisa, panjangMs - posisi)
            potong(posisi, posisi + lama, hasil)
            sisa -= lama
            posisi = 0
        }
        return hasil
    }

    private fun potong(dari: Long, sampai: Long, hasil: MutableList<Ruas>) {
        var letak = dari
        for (satu in hentakan) {
            val mulai = maxOf(satu.mulaiMs, dari)
            val akhir = minOf(satu.mulaiMs + satu.durasiMs, sampai)
            if (mulai >= akhir) continue
            if (mulai > letak) hasil += Ruas(mulai - letak, 0)
            hasil += Ruas(akhir - mulai, satu.kekuatan)
            letak = akhir
        }
        if (letak < sampai) hasil += Ruas(sampai - letak, 0)
    }

    private companion object {
        const val PALING_PENDEK_MS = 40L
    }
}

/** Menggabungkan hentakan lagu dengan getaran tambahan pemilik. */
object PenyusunPola {
    /** Dipakai saat nada belum selesai dianalisis atau tidak bisa dibaca. */
    private val ENERGI_SENYAP = FloatArray(400)

    fun susun(energi: FloatArray, pengaturan: PengaturanGetar): PolaGetar {
        val deret = if (energi.isEmpty()) ENERGI_SENYAP else energi
        val panjangMs = deret.size * ParameterGetar.BINGKAI_MS
        val otomatis =
            PencariHentakan(
                deret,
                ParameterGetar.kerapatan(pengaturan.kerapatan),
                ParameterGetar.kekuatan(pengaturan.kekuatan),
            ).cari()
        val tambahan = pengaturan.tambahan.flatMap { ulangi(it, panjangMs) }
        return PolaGetar(gabungkan(otomatis + tambahan, panjangMs), panjangMs)
    }

    private fun ulangi(tambahan: TambahanGetar, panjangMs: Long): List<Hentakan> {
        val waktu =
            tambahan.ulangTiapMs?.let { tambahan.mulaiMs until panjangMs step it }
                ?: listOf(tambahan.mulaiMs)
        return waktu.map { Hentakan(it, tambahan.durasiMs, tambahan.kekuatan) }
    }

    /**
     * Pada tumpang tindih, kekuatan terbesar yang dipakai. Ekor hentakan dipotong supaya selalu
     * ada jeda sebelum hentakan berikutnya, sehingga tetap terasa terpisah.
     */
    private fun gabungkan(semua: List<Hentakan>, panjangMs: Long): List<Hentakan> {
        val hasil = mutableListOf<Hentakan>()
        for (baru in semua.sortedBy { it.mulaiMs }) {
            if (baru.mulaiMs >= panjangMs) continue
            val lama = hasil.lastOrNull()
            val akhirBaru = minOf(panjangMs, baru.mulaiMs + baru.durasiMs)
            val akhirLama = if (lama == null) 0L else lama.mulaiMs + lama.durasiMs
            if (lama == null || akhirLama + JEDA_MINIMAL_MS <= baru.mulaiMs) {
                hasil += baru.copy(durasiMs = akhirBaru - baru.mulaiMs)
                continue
            }
            val bertumpuk = akhirLama > baru.mulaiMs
            val akhir = if (bertumpuk) maxOf(akhirLama, akhirBaru) else akhirBaru
            val kekuatan = if (bertumpuk) maxOf(lama.kekuatan, baru.kekuatan) else baru.kekuatan
            val sisaLama = baru.mulaiMs - JEDA_MINIMAL_MS - lama.mulaiMs
            hasil.removeAt(hasil.lastIndex)
            if (sisaLama >= JEDA_MINIMAL_MS) {
                hasil += lama.copy(durasiMs = sisaLama)
                hasil += Hentakan(baru.mulaiMs, akhir - baru.mulaiMs, kekuatan)
            } else {
                // Mulainya nyaris bersamaan, jadi dijadikan satu hentakan.
                hasil += Hentakan(lama.mulaiMs, akhir - lama.mulaiMs, kekuatan)
            }
        }
        return hasil
    }
}
