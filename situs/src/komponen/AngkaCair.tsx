import './angka-cair.css'
import { BENTUK, JARAK_ANTAR } from './angka'

interface Props {
  /** Hanya angka dan titik. */
  teks: string
  /** Tebal goresan terhadap tinggi angka. */
  tebal?: number
  className?: string
}

/** Angka khas Gugah, digambar sebagai pipa kaca. Tingginya diatur lewat CSS. */
export function AngkaCair({ teks, tebal = 0.085, className = '' }: Props) {
  const goresan = tebal * 100
  let letak = 0
  const angka = [...teks].map((satu, urutan) => {
    const { lebar, jalur } = BENTUK[satu]!
    const geser = `translate(${letak} 0)`
    letak += lebar + JARAK_ANTAR
    return (
      <g key={urutan} transform={geser}>
        <path className="angka__badan" d={jalur} strokeWidth={goresan} pathLength={1} />
        <path
          className="angka__kilap"
          d={jalur}
          strokeWidth={goresan * 0.16}
          pathLength={1}
          transform={`translate(${-goresan * 0.2} ${-goresan * 0.2})`}
        />
      </g>
    )
  })
  const lebar = letak - JARAK_ANTAR + goresan
  return (
    <svg
      className={`angka ${className}`}
      viewBox={`${-goresan / 2} ${-goresan / 2} ${lebar} ${100 + goresan}`}
      role="img"
      aria-label={teks}
    >
      {angka}
    </svg>
  )
}
