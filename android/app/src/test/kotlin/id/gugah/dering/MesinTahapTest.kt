package id.gugah.dering

import id.gugah.data.Alarm
import id.gugah.data.Tahap
import id.gugah.data.Tahap.BOLA
import id.gugah.data.Tahap.CEK_ULANG
import id.gugah.data.Tahap.GOYANG
import id.gugah.data.Tahap.HITUNG
import id.gugah.data.Tahap.JEDA_CEK
import id.gugah.data.Tahap.LANGKAH
import id.gugah.data.Tahap.SELESAI
import id.gugah.data.Tahap.TERJADWAL
import id.gugah.dering.Pemicu.TARGET_TERCAPAI
import org.junit.Assert.assertEquals
import org.junit.Test

class MesinTahapTest {
    /** Disalin dari tabel transisi resmi di PRD bagian 4. */
    private val resmi =
        """
        TERJADWAL WAKTU_TIBA GOYANG
        GOYANG TARGET_TERCAPAI LANGKAH
        LANGKAH TARGET_TERCAPAI JEDA_CEK
        JEDA_CEK JEDA_HABIS CEK_ULANG
        CEK_ULANG DIJAWAB SELESAI
        CEK_ULANG TIDAK_DIJAWAB GOYANG
        GOYANG BATAS_BUNYI SELESAI
        LANGKAH BATAS_BUNYI SELESAI
        GOYANG JALAN_DARURAT SELESAI
        LANGKAH JALAN_DARURAT SELESAI
        CEK_ULANG JALAN_DARURAT SELESAI
        """
            .trim().lines().map { it.trim().split(" ") }
            .associate { (dari, pemicu, ke) -> (dari to pemicu) to ke }

    @Test
    fun `tantangan bawaan mengikuti transisi resmi dan sisanya ditolak`() {
        val bawaan = Alarm.TANTANGAN_BAWAAN.keys.toList()
        for (tahap in Tahap.entries) {
            for (pemicu in Pemicu.entries) {
                val hasil = MesinTahap.pindah(tahap, pemicu, bawaan)?.name
                assertEquals("$tahap + $pemicu", resmi[tahap.name to pemicu.name], hasil)
            }
        }
    }

    @Test
    fun `semua tantangan dikerjakan berurutan sebelum jeda cek`() {
        val jalur = generateSequence(GOYANG) { MesinTahap.pindah(it, TARGET_TERCAPAI, Tahap.TANTANGAN) }
        assertEquals(listOf(GOYANG, HITUNG, BOLA, LANGKAH, JEDA_CEK), jalur.toList())
    }

    @Test
    fun `satu tantangan saja sudah membuat satu putaran penuh`() {
        val bola = listOf(BOLA)
        assertEquals(BOLA, MesinTahap.pindah(TERJADWAL, Pemicu.WAKTU_TIBA, bola))
        assertEquals(JEDA_CEK, MesinTahap.pindah(BOLA, TARGET_TERCAPAI, bola))
        assertEquals(BOLA, MesinTahap.pindah(CEK_ULANG, Pemicu.TIDAK_DIJAWAB, bola))
        assertEquals(SELESAI, MesinTahap.pindah(BOLA, Pemicu.JALAN_DARURAT, bola))
        assertEquals(null, MesinTahap.pindah(GOYANG, TARGET_TERCAPAI, bola))
    }
}
