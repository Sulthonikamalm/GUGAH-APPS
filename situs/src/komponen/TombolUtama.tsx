import type { ButtonHTMLAttributes } from 'react'
import './kendali.css'
import { LapisKaca } from '../langit/Kaca'

interface Props extends ButtonHTMLAttributes<HTMLButtonElement> {
  /** Untuk pilihan kedua, supaya tidak bersaing dengan tindakan utama. */
  redup?: boolean
}

/** Tombol selebar tempatnya, sama dengan `TombolUtama` di aplikasi. */
export const TombolUtama = ({ redup = false, className = '', children, ...sisa }: Props) => (
  <button
    type="button"
    className={`kaca tombol-utama ${redup ? 'tombol-utama--redup' : ''} ${className}`}
    {...sisa}
  >
    <LapisKaca isi={redup ? 'tahan' : 'aksen'} sudut={32} />
    {children}
  </button>
)
