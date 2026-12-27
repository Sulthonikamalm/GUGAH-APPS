package id.gugah.jadwal

import id.gugah.data.Alarm
import id.gugah.data.PengaturanGetar
import java.time.LocalDateTime
import java.time.ZoneId
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Test

class HitungJadwalTest {
    private val jakarta = ZoneId.of("Asia/Jakarta")
    private val senin = 1
    private val rabu = 3

    // 28 Desember 2026 adalah hari Senin.
    private fun waktu(teks: String, zona: ZoneId = jakarta): Long =
        LocalDateTime.parse(teks).atZone(zona).toInstant().toEpochMilli()

    private fun alarm(jam: Int, menit: Int, hari: List<Int> = emptyList(), disimpan: String) =
        Alarm(
            id = "a1",
            jam = jam,
            menit = menit,
            hari = hari,
            label = "",
            catatan = "",
            aktif = true,
            idNada = "gugah",
            pengaturanGetar = PengaturanGetar(4, 3, emptyList()),
            targetGoyangan = 20,
            targetLangkah = 30,
            disimpanPada = waktu(disimpan),
        )

    private fun jadwal(alarm: Alarm, sekarang: String, ditangani: Long = 0L, zona: ZoneId = jakarta) =
        HitungJadwal.jadwalAktif(alarm, ditangani, waktu(sekarang), zona)

    @Test
    fun `sekali pakai berbunyi hari ini bila jamnya belum lewat`() {
        val alarm = alarm(5, 0, disimpan = "2026-12-28T04:00")
        assertEquals(waktu("2026-12-28T05:00"), jadwal(alarm, "2026-12-28T04:00"))
    }

    @Test
    fun `sekali pakai lewat tengah malam berbunyi besok`() {
        val alarm = alarm(5, 0, disimpan = "2026-12-28T23:30")
        assertEquals(waktu("2026-12-29T05:00"), jadwal(alarm, "2026-12-28T23:30"))
    }

    @Test
    fun `alarm yang disimpan tepat pada jamnya berbunyi besok`() {
        val alarm = alarm(5, 0, disimpan = "2026-12-28T05:00")
        assertEquals(waktu("2026-12-29T05:00"), jadwal(alarm, "2026-12-28T05:00"))
    }

    @Test
    fun `hari berulang melompat ke hari terpilih berikutnya`() {
        val alarm = alarm(5, 0, listOf(senin, rabu), "2026-12-28T06:00")
        assertEquals(waktu("2026-12-30T05:00"), jadwal(alarm, "2026-12-28T06:00"))
    }

    @Test
    fun `satu hari yang jamnya sudah lewat berbunyi minggu depan`() {
        val alarm = alarm(5, 0, listOf(senin), "2026-12-28T06:00")
        assertEquals(waktu("2027-01-04T05:00"), jadwal(alarm, "2026-12-28T06:00"))
    }

    @Test
    fun `pergantian zona waktu tetap memakai jam setempat`() {
        val jayapura = ZoneId.of("Asia/Jayapura")
        val alarm = alarm(5, 0, disimpan = "2026-12-28T20:00")
        val sekarang = waktu("2026-12-28T20:00")
        assertEquals(
            waktu("2026-12-29T05:00", jayapura),
            HitungJadwal.jadwalAktif(alarm, 0L, sekarang, jayapura),
        )
    }

    @Test
    fun `terlewat 59 menit karena HP mati tetap dibunyikan`() {
        val sekali = alarm(5, 0, disimpan = "2026-12-28T00:00")
        val berulang = sekali.copy(hari = listOf(senin))
        assertEquals(waktu("2026-12-28T05:00"), jadwal(sekali, "2026-12-28T05:59"))
        assertEquals(waktu("2026-12-28T05:00"), jadwal(berulang, "2026-12-28T05:59"))
    }

    @Test
    fun `terlewat 61 menit tidak dibunyikan lagi`() {
        val sekali = alarm(5, 0, disimpan = "2026-12-28T00:00")
        val berulang = sekali.copy(hari = listOf(senin))
        assertNull(jadwal(sekali, "2026-12-28T06:01"))
        assertEquals(waktu("2027-01-04T05:00"), jadwal(berulang, "2026-12-28T06:01"))
    }

    @Test
    fun `alarm lama yang terlewat hari ini tetap dibunyikan`() {
        val alarm = alarm(5, 0, listOf(senin), "2026-11-02T00:00")
        assertEquals(waktu("2026-12-28T05:00"), jadwal(alarm, "2026-12-28T05:30"))
    }

    @Test
    fun `alarm yang sudah ditangani tidak berbunyi dua kali`() {
        val alarm = alarm(5, 0, listOf(senin, rabu), "2026-12-01T00:00")
        val selesai = waktu("2026-12-28T05:02")
        assertEquals(waktu("2026-12-30T05:00"), jadwal(alarm, "2026-12-28T05:10", selesai))
    }

    @Test
    fun `jam HP yang dimundurkan tidak membuat alarm terlewat`() {
        val alarm = alarm(5, 0, disimpan = "2026-12-30T08:00")
        assertEquals(waktu("2026-12-28T05:00"), jadwal(alarm, "2026-12-28T04:00"))
    }
}
