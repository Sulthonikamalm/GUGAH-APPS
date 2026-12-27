import { useRef } from 'react'
import { jumlah, type Tantangan } from '../data/tantangan'

interface Props {
  tantangan: Tantangan
  hitungan: number
  target: number
}

/** Hitungan yang mundur berarti pengunjung salah atau berhenti merespons. */
export function KemajuanFokus({ tantangan, hitungan, target }: Props) {
  const lalu = useRef({ hitungan, diulang: false })
  if (hitungan !== lalu.current.hitungan)
    lalu.current = { hitungan, diulang: hitungan < lalu.current.hitungan }
  return (
    <p className="kemajuan-fokus" data-diulang={lalu.current.diulang} aria-live="polite">
      {lalu.current.diulang ? 'Mulai lagi dari nol' : `${hitungan} dari ${jumlah(tantangan, target)}`}
    </p>
  )
}
