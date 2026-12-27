import data from './pola.json'

export interface Hentakan {
  mulai: number
  durasi: number
  kekuatan: number
}

/** Delapan nada bawaan, semuanya buatan sendiri. Sifatnya sama dengan yang tertulis di aplikasi. */
export const NADA = [
  { id: 'gugah', nama: 'Gugah', sifat: 'Tajam dan mendesak' },
  { id: 'sirene', nama: 'Sirene', sifat: 'Naik turun, sulit diabaikan' },
  { id: 'genderang', nama: 'Genderang', sifat: 'Tabuhan yang makin keras' },
  { id: 'klakson', nama: 'Klakson', sifat: 'Kasar dan mengagetkan' },
  { id: 'arkade', nama: 'Arkade', sifat: 'Cepat, seperti gim lama' },
  { id: 'lonceng', nama: 'Lonceng', sifat: 'Jernih dan berdenting' },
  { id: 'gamelan', nama: 'Gamelan', sifat: 'Logam Jawa dengan gong' },
  { id: 'fajar', nama: 'Fajar', sifat: 'Lembut, lalu makin ramai' },
] as const

export type IdNada = (typeof NADA)[number]['id']

/** Semua nada bawaan panjangnya delapan detik. */
export const PUTARAN_MS = 8_000

export const KERAPATAN = ['Jarang', 'Santai', 'Sedang', 'Rapat', 'Tanpa ampun']
export const KEKUATAN = ['Ringan', 'Kuat', 'Hebat']

/** Pola yang dihitung mesin getar aplikasi dari berkas nadanya. Tingkat dimulai dari 0. */
export function susunPola(id: IdNada, kerapatan: number, kekuatan: number): Hentakan[] {
  const angka = data.pola[id][kerapatan]![kekuatan]!
  return Array.from({ length: angka.length / 3 }, (_, i) => ({
    mulai: angka[i * 3]!,
    durasi: angka[i * 3 + 1]!,
    kekuatan: angka[i * 3 + 2]!,
  }))
}

const MS_PER_HARI = 86_400_000
/** Fajar terlalu lembut, jadi tidak ikut giliran membangunkan. */
const HARI_SEPUTARAN = NADA.length - 1

/**
 * Satu putaran nada bergilir yang memuat [hariIni], dihitung oleh pengocok milik aplikasi.
 * Setiap nada muncul tepat sekali di dalamnya.
 */
export function putaranGiliran(hariIni: Date) {
  const siangHari = new Date(hariIni).setHours(12, 0, 0, 0)
  const hari = Math.floor((siangHari - hariIni.getTimezoneOffset() * 60_000) / MS_PER_HARI)
  const awal = Math.floor(hari / HARI_SEPUTARAN) * HARI_SEPUTARAN
  return Array.from({ length: HARI_SEPUTARAN }, (_, urutan) => {
    const letak = (awal + urutan - data.hariAwal + data.giliran.length) % data.giliran.length
    return {
      tanggal: new Date(siangHari + (awal + urutan - hari) * MS_PER_HARI),
      hariIni: awal + urutan === hari,
      nada: NADA[Number(data.giliran[letak])]!,
    }
  })
}
