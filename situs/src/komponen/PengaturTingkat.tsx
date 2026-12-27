import { useId, type CSSProperties } from 'react'
import './kendali.css'

interface Props {
  judul: string
  /** Tulisan untuk tingkat tertentu, juga dibacakan oleh pembaca layar. */
  teks: (tingkat: number) => string
  nilai: number
  /** Tingkat terbesar. Yang terkecil selalu 0. */
  paling: number
  saatBerubah: (nilai: number) => void
}

/** Penggeser bertahap berisi cairan. */
export function PengaturTingkat({ judul, teks, nilai, paling, saatBerubah }: Props) {
  const id = useId()
  return (
    <div className="pengatur">
      <label htmlFor={id}>{judul}</label>
      <output htmlFor={id}>{teks(nilai)}</output>
      <input
        id={id}
        type="range"
        min={0}
        max={paling}
        value={nilai}
        aria-valuetext={teks(nilai)}
        style={{ '--isi': nilai / paling } as CSSProperties}
        onChange={(kejadian) => saatBerubah(Number(kejadian.target.value))}
      />
    </div>
  )
}
