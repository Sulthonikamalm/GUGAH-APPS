import { TANTANGAN } from '../data/tantangan'
import { fajarDering, type KeadaanDering, type Tahap } from '../komponen/LayarBerdering'

/** Awal setiap babak, dalam satuan tinggi layar yang digulir. */
export const BABAK = {
  pembuka: 0,
  biasa: 1,
  tekan: 2.2,
  gugah: 3.4,
  tengah: 4.4,
  goyang: 5,
  langkah: 6.8,
  jeda: 8.7,
  cek: 9.9,
  usai: 11.4,
  akhir: 12.1,
} as const

export interface Adegan {
  layar: 'alarm' | 'biasa' | 'siang' | 'dering'
  padam: boolean
  keadaan: KeadaanDering
  /** Tombol jawab sedang ditahan. */
  ditahan: boolean
}

const LAMA_JEDA = 300
const LAMA_JAWAB = 60
const SELESAI_TEKAN = BABAK.tekan + 0.55

const bagian = (t: number, dari: number, sampai: number) =>
  Math.min(1, Math.max(0, (t - dari) / (sampai - dari)))
const antara = (a: number, b: number, maju: number) => a + (b - a) * maju

function tahapPada(t: number): Tahap {
  if (t < BABAK.langkah) return 'goyang'
  if (t < BABAK.jeda) return 'langkah'
  return t < BABAK.cek ? 'jeda' : 'cek'
}

/** Hitungan goyangan dan langkah dalam pecahan, supaya geraknya mengalir mengikuti gulir. */
export const hitunganPada = (t: number) =>
  t < BABAK.langkah
    ? bagian(t, BABAK.goyang + 0.15, BABAK.langkah - 0.15) * TANTANGAN.goyang.bawaan
    : bagian(t, BABAK.langkah + 0.15, BABAK.jeda - 0.15) * TANTANGAN.langkah.bawaan

/** Seluruh isi layar HP hanya bergantung pada [t], jadi bisa digulir maju dan mundur. */
export function adeganPada(t: number): Adegan {
  const tahap = tahapPada(t)
  const sisaJeda = LAMA_JEDA * (1 - bagian(t, BABAK.jeda + 0.1, BABAK.cek - 0.05))
  const sisaJawab = LAMA_JAWAB - 14 * bagian(t, BABAK.cek, BABAK.usai)
  return {
    layar:
      t < BABAK.biasa - 0.2
        ? 'alarm'
        : t < SELESAI_TEKAN
          ? 'biasa'
          : t < BABAK.gugah
            ? 'siang'
            : 'dering',
    padam: t > SELESAI_TEKAN && t < SELESAI_TEKAN + 0.35,
    keadaan: {
      tahap,
      hitungan: Math.floor(hitunganPada(t)),
      target: tahap === 'goyang' ? TANTANGAN.goyang.bawaan : TANTANGAN.langkah.bawaan,
      sisaDetik: Math.ceil(tahap === 'jeda' ? sisaJeda : sisaJawab),
    },
    ditahan: t > BABAK.cek + 0.55 && t < BABAK.usai - 0.2,
  }
}

export const FAJAR_AWAL = 0.16
export const FAJAR_AKHIR = 0.24

/** Ufuk turun jauh ke bawah layar, sehingga cahayanya hilang sama sekali. */
const GELAP = -0.55

/** Ufuk halaman ikut meredup saat alarm biasa dimatikan, lalu naik bersama goyangan dan langkah. */
export function fajarPada(t: number): number {
  if (t < BABAK.tekan) return FAJAR_AWAL
  if (t < BABAK.gugah)
    return antara(FAJAR_AWAL, GELAP, bagian(t, SELESAI_TEKAN, SELESAI_TEKAN + 0.3))
  if (t < BABAK.tengah) return antara(GELAP, 0.28, bagian(t, BABAK.gugah, BABAK.gugah + 0.5))
  if (t < BABAK.jeda) {
    const tahap = tahapPada(t)
    const target = tahap === 'goyang' ? TANTANGAN.goyang.bawaan : TANTANGAN.langkah.bawaan
    return fajarDering({ tahap, hitungan: hitunganPada(t), target, sisaDetik: 0 })
  }
  if (t < BABAK.cek) return antara(0.72, 0.76, bagian(t, BABAK.jeda, BABAK.jeda + 0.3))
  if (t < BABAK.usai) return antara(0.76, 0.5, bagian(t, BABAK.cek - 0.1, BABAK.cek + 0.3))
  return antara(0.5, FAJAR_AKHIR, bagian(t, BABAK.usai, BABAK.akhir))
}
