import type { ReactNode } from 'react'
import './layar.css'
import { waktu } from '../data/alarm'
import { jumlah, type Tantangan } from '../data/tantangan'
import { Kaca } from '../langit/Kaca'
import { AngkaCair } from './AngkaCair'

export type Tahap = Tantangan | 'jeda' | 'cek'

export interface KeadaanDering {
  tahap: Tahap
  hitungan: number
  target: number
  /** Hanya dipakai tahap yang punya hitungan mundur. */
  sisaDetik: number
}

/** Tinggi matahari untuk setiap kemajuan, rumus yang sama dengan `layar_berdering.dart`. */
export function fajarDering({ tahap, hitungan, target }: KeadaanDering) {
  const bagian = target ? hitungan / target : 0
  if (tahap === 'goyang') return 0.28 + 0.2 * bagian
  if (tahap === 'langkah') return 0.48 + 0.24 * bagian
  if (tahap === 'hitung' || tahap === 'bola') return 0.34 + 0.3 * bagian
  return tahap === 'jeda' ? 0.76 : 0.5
}

const TULISAN = {
  goyang: ['Goyangkan HP', (target: number) => `dari ${jumlah('goyang', target)}`],
  hitung: ['Jawab soalnya', (target: number) => `dari ${jumlah('hitung', target)}`],
  bola: ['Kejar bolanya', (target: number) => `dari ${jumlah('bola', target)}`],
  langkah: ['Jalan sekarang', (target: number) => `dari ${jumlah('langkah', target)}`],
  jeda: ['Bagus, tetap bangun', () => 'menuju cek ulang'],
  cek: ['Masih bangun?', () => 'detik sebelum alarm berbunyi lagi'],
} satisfies Record<Tahap, [string, (target: number) => string]>

/** Angka besar di tengah layar. Jeda memakai menit dan detik, sisanya satu bilangan. */
export function angkaDering({ tahap, hitungan, sisaDetik }: KeadaanDering) {
  if (tahap === 'jeda') return waktu(Math.floor(sisaDetik / 60), sisaDetik % 60)
  return String(tahap === 'cek' ? sisaDetik : hitungan)
}

interface Props {
  keadaan: KeadaanDering
  jam: string
  catatan: string
  /** Menggantikan angka dan perintah selama tombol darurat ditahan. */
  sisaTahan?: number
  tombol?: ReactNode
  /** Tantangan yang dikerjakan di layar. Menggantikan angka besar dan catatannya. */
  fokus?: ReactNode
}

export function LayarBerdering({ keadaan, jam, catatan, sisaTahan, tombol, fokus }: Props) {
  const [perintah, keterangan] = TULISAN[keadaan.tahap]
  const ditahan = sisaTahan !== undefined
  return (
    <div className="layar layar--dering">
      <AngkaCair teks={jam} tebal={0.1} className="layar__jam" />
      {fokus && !ditahan ? (
        <div className="layar__fokus">
          <p className="layar__perintah">{perintah}</p>
          {fokus}
        </div>
      ) : (
        <>
          <AngkaCair
            teks={ditahan ? String(sisaTahan) : angkaDering(keadaan)}
            tebal={0.07}
            className="layar__angka"
          />
          <p className="layar__satuan">{ditahan ? 'detik lagi' : keterangan(keadaan.target)}</p>
          <p className="layar__perintah">{ditahan ? 'Jangan dilepas' : perintah}</p>
          <div className="layar__catatan">
            {catatan && (
              <Kaca isi="tahan">
                <p>{catatan}</p>
              </Kaca>
            )}
          </div>
        </>
      )}
      {tombol}
    </div>
  )
}
