/** Batas setiap tantangan, sama dengan `pengubah_tantangan.dart`. Urutannya urutan pengerjaannya. */
export const TANTANGAN = {
  goyang: { nama: 'Goyang HP', satuan: 'goyangan', bawaan: 20, paling: 60, selang: 5 },
  hitung: { nama: 'Hitungan', satuan: 'soal', bawaan: 5, paling: 15, selang: 1 },
  bola: { nama: 'Kejar bola', satuan: 'bola', bawaan: 10, paling: 30, selang: 5 },
  langkah: { nama: 'Berjalan', satuan: 'langkah', bawaan: 30, paling: 100, selang: 10 },
} as const

export type Tantangan = keyof typeof TANTANGAN

/** Target setiap tantangan yang dipilih, selalu paling sedikit satu. */
export type Terpilih = Partial<Record<Tantangan, number>>

export const URUTAN = Object.keys(TANTANGAN) as Tantangan[]

export const dipilih = (terpilih: Terpilih) => URUTAN.filter((satu) => terpilih[satu])

export const jumlah = (satu: Tantangan, target: number) => `${target} ${TANTANGAN[satu].satuan}`

export const ringkasanTantangan = (terpilih: Terpilih) =>
  dipilih(terpilih)
    .map((satu) => jumlah(satu, terpilih[satu]!))
    .join(', ')

/** Menyalakan atau mematikan satu tantangan. Yang terakhir tidak bisa dimatikan. */
export function alihkan(terpilih: Terpilih, satu: Tantangan): Terpilih {
  if (!terpilih[satu]) return { ...terpilih, [satu]: TANTANGAN[satu].bawaan }
  const { [satu]: _, ...sisanya } = terpilih
  return dipilih(sisanya).length ? sisanya : terpilih
}
