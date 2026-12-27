package id.gugah.getaran

import android.content.res.AssetFileDescriptor
import android.media.AudioFormat
import android.media.MediaCodec
import android.media.MediaExtractor
import android.media.MediaFormat
import java.io.IOException
import java.nio.ByteBuffer
import java.nio.ByteOrder

/** Mendekode nada menjadi deret energi. Berat, jadi harus dipanggil di luar thread utama. */
object PembacaAudio {
    /** @throws IOException saat berkas tidak bisa dibaca atau didekode. */
    fun bacaEnergi(sumber: AssetFileDescriptor): FloatArray {
        val pengurai = MediaExtractor()
        try {
            sumber.use(pengurai::setDataSource)
            val format = pilihJalurAudio(pengurai)
            val dekoder = MediaCodec.createDecoderByType(format.getString(MediaFormat.KEY_MIME)!!)
            try {
                dekoder.configure(format, null, null, 0)
                dekoder.start()
                return dekode(pengurai, dekoder)
            } finally {
                dekoder.release()
            }
        } catch (sebab: RuntimeException) {
            // Dekoder tiap merek HP melempar jenis yang berbeda, dan alarm tidak boleh ikut mati.
            throw IOException("Nada tidak bisa didekode", sebab)
        } finally {
            pengurai.release()
        }
    }

    private fun pilihJalurAudio(pengurai: MediaExtractor): MediaFormat {
        for (jalur in 0 until pengurai.trackCount) {
            val format = pengurai.getTrackFormat(jalur)
            if (format.getString(MediaFormat.KEY_MIME)?.startsWith("audio/") == true) {
                pengurai.selectTrack(jalur)
                return format
            }
        }
        throw IOException("Berkas tidak memiliki jalur audio")
    }

    private fun dekode(pengurai: MediaExtractor, dekoder: MediaCodec): FloatArray {
        val info = MediaCodec.BufferInfo()
        var hitung: HitungEnergi? = null
        var masukanHabis = false
        var tanpaHasil = 0
        while (tanpaHasil < BATAS_TANPA_HASIL) {
            if (!masukanHabis) masukanHabis = isiMasukan(pengurai, dekoder)
            val urutan = dekoder.dequeueOutputBuffer(info, TUNGGU_US)
            if (urutan < 0) {
                tanpaHasil++
                continue
            }
            tanpaHasil = 0
            val format = dekoder.outputFormat
            val penghitung =
                hitung ?: HitungEnergi(format.getInteger(MediaFormat.KEY_SAMPLE_RATE)).also { hitung = it }
            dekoder.getOutputBuffer(urutan)?.let { tambahkan(it, format, penghitung) }
            dekoder.releaseOutputBuffer(urutan, false)
            val selesai = info.flags and MediaCodec.BUFFER_FLAG_END_OF_STREAM != 0
            if (selesai || penghitung.penuh) return penghitung.hasil()
        }
        throw IOException("Dekoder berhenti memberi hasil")
    }

    /** @return benar setelah seluruh isi berkas dikirim ke dekoder. */
    private fun isiMasukan(pengurai: MediaExtractor, dekoder: MediaCodec): Boolean {
        val urutan = dekoder.dequeueInputBuffer(TUNGGU_US)
        if (urutan < 0) return false
        val penyangga = dekoder.getInputBuffer(urutan) ?: return false
        val ukuran = pengurai.readSampleData(penyangga, 0)
        if (ukuran < 0) {
            dekoder.queueInputBuffer(urutan, 0, 0, 0, MediaCodec.BUFFER_FLAG_END_OF_STREAM)
            return true
        }
        dekoder.queueInputBuffer(urutan, 0, ukuran, pengurai.sampleTime, 0)
        pengurai.advance()
        return false
    }

    private fun tambahkan(penyangga: ByteBuffer, format: MediaFormat, hitung: HitungEnergi) {
        val saluran = format.getInteger(MediaFormat.KEY_CHANNEL_COUNT)
        val pecahan =
            format.containsKey(MediaFormat.KEY_PCM_ENCODING) &&
                format.getInteger(MediaFormat.KEY_PCM_ENCODING) == AudioFormat.ENCODING_PCM_FLOAT
        penyangga.order(ByteOrder.nativeOrder())
        if (pecahan) {
            val isi = penyangga.asFloatBuffer()
            campurMono(isi.remaining(), saluran, hitung) { isi.get(it) }
        } else {
            val isi = penyangga.asShortBuffer()
            campurMono(isi.remaining(), saluran, hitung) { isi.get(it) / PCM_PENUH }
        }
    }

    private inline fun campurMono(
        jumlah: Int,
        saluran: Int,
        hitung: HitungEnergi,
        ambil: (Int) -> Float,
    ) {
        for (awal in 0..jumlah - saluran step saluran) {
            var total = 0f
            for (i in awal until awal + saluran) total += ambil(i)
            hitung.tambah(total / saluran)
        }
    }

    private const val TUNGGU_US = 10_000L
    private const val BATAS_TANPA_HASIL = 500
    private const val PCM_PENUH = 32_768f
}
