import { useEffect, useRef, type ReactNode } from 'react'
import { alihkan, TANTANGAN, URUTAN } from '../data/tantangan'
import { TombolUtama } from '../komponen/TombolUtama'
import type { Tahap } from '../komponen/LayarBerdering'
import type { Hasil, useDemo } from './useDemo'

const LAYAR_SENTUH = window.matchMedia('(pointer: coarse)').matches

interface Panduan {
  judul: string
  isi: string
}

const PANDUAN: Record<Tahap, Panduan> = {
  goyang: {
    judul: 'Goyangkan HP-nya.',
    isi: LAYAR_SENTUH
      ? 'Goyangkan HP Anda sungguhan, atau geser HP di layar ke kiri dan kanan.'
      : 'Tarik HP itu dan ayunkan ke kiri dan kanan, atau tekan tombol panah bergantian.',
  },
  hitung: {
    judul: 'Sekarang berhitung.',
    isi: 'Ketik jawabannya di layar HP. Selama Anda menjawab, alarmnya hening. Salah sekali, mulai lagi dari nol.',
  },
  bola: {
    judul: 'Kejar bolanya.',
    isi: 'Ketuk atau tebas bolanya sebelum cincinnya habis. Kalau lolos, alarm berbunyi lagi dan hitungannya mulai dari nol.',
  },
  langkah: {
    judul: 'Sekarang berjalan.',
    isi: 'Injak kiri dan kanan bergantian dengan irama jalan kaki. Yang terlalu cepat tidak dihitung.',
  },
  jeda: {
    judul: 'Sudah hening.',
    isi: 'Di HP, jeda ini benar-benar lima menit. Di sini boleh dilewati.',
  },
  cek: {
    judul: 'Masih bangun?',
    isi: 'Tahan tombol di layar HP selama tiga detik. Kalau didiamkan semenit, alarmnya mulai lagi.',
  },
}

const AWAL: Panduan = {
  judul: 'Bangunkan diri Anda sekarang.',
  isi: 'Pilih ujiannya, lalu bunyikan. Jam, hari, dan nadanya bisa diganti dengan mengetuk alarm di HP. Suaranya keras, jadi kecilkan dulu bila perlu.',
}

const AKHIR: Record<Hasil, Panduan> = {
  bangun: {
    judul: 'Begitu rasanya bangun.',
    isi: 'Alarmnya baru benar-benar selesai sekarang, bukan saat tombol pertama kali ditekan.',
  },
  darurat: {
    judul: 'Enam puluh detik penuh.',
    isi: 'Cukup lama untuk membuat Anda sadar. Di aplikasi, ini dicatat sebagai keluar darurat.',
  },
}

interface Props {
  demo: ReturnType<typeof useDemo>
  saatBunyikan: () => void
}

/** Penuntun di samping HP. Isinya berganti mengikuti tahap alarm. */
export function PanduanDemo({ demo, saatBunyikan }: Props) {
  const tahap = demo.keadaan?.tahap
  const { judul, isi } = tahap ? PANDUAN[tahap] : demo.hasil ? AKHIR[demo.hasil] : AWAL
  const { mengayun, melangkah } = demo

  const sisiLalu = useRef('')

  // Tombol panah mewakili ayunan dan langkah, untuk pengunjung tanpa layar sentuh atau tetikus.
  useEffect(() => {
    if (tahap !== 'goyang' && tahap !== 'langkah') return
    const tekan = ({ key, repeat }: KeyboardEvent) => {
      const sisi = { ArrowLeft: 'kiri', ArrowRight: 'kanan' }[key] as 'kiri' | 'kanan' | undefined
      if (!sisi || repeat) return
      if (tahap === 'langkah') melangkah(sisi)
      else if (sisi !== sisiLalu.current) mengayun()
      sisiLalu.current = sisi
    }
    window.addEventListener('keydown', tekan)
    return () => window.removeEventListener('keydown', tekan)
  })

  let tindakan: ReactNode = null
  if (!tahap) {
    tindakan = (
      <TombolUtama redup={demo.hasil !== null} onClick={saatBunyikan}>
        {demo.hasil ? 'Ulangi' : 'Bunyikan sekarang'}
      </TombolUtama>
    )
  } else if (tahap === 'langkah') {
    tindakan = (
      <div className="injakan">
        {(['kiri', 'kanan'] as const).map((sisi) => (
          <TombolUtama key={sisi} redup onPointerDown={() => melangkah(sisi)}>
            {sisi === 'kiri' ? 'Kiri' : 'Kanan'}
          </TombolUtama>
        ))}
      </div>
    )
  } else if (tahap === 'jeda') {
    tindakan = <TombolUtama onClick={demo.lewatiJeda}>Lewati lima menit</TombolUtama>
  }

  return (
    <div className="panduan">
      <div key={judul} className="panduan__isi" aria-live="polite">
        <h2 className="judul-besar">{judul}</h2>
        <p>{isi}</p>
      </div>
      {!tahap && !demo.hasil && (
        <div className="pilih-ujian" role="group" aria-label="Ujian yang harus diselesaikan">
          {URUTAN.map((satu) => (
            <button
              key={satu}
              type="button"
              aria-pressed={!!demo.terdekat.tantangan[satu]}
              onClick={() =>
                demo.simpan({
                  ...demo.terdekat,
                  tantangan: alihkan(demo.terdekat.tantangan, satu),
                })
              }
            >
              {TANTANGAN[satu].nama}
            </button>
          ))}
        </div>
      )}
      <div className="panduan__tindakan">
        {tindakan}
        {tahap && (
          <button type="button" className="panduan__henti" onClick={() => demo.akhiri(null)}>
            Hentikan demo
          </button>
        )}
      </div>
    </div>
  )
}
