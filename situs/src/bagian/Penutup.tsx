import { useRef } from 'react'
import './penutup.css'
import { useFajar, useMuncul } from '../gerak/gulir'
import { Kaca, LapisKaca } from '../langit/Kaca'

const { versi, berkas, bita } = __UNDUHAN__
const UKURAN = (bita / 1_000_000).toFixed(1).replace('.', ',')

const CARA = [
  ['Buka berkasnya di HP.', 'Izinkan pemasangan dari peramban saat Android bertanya.'],
  [
    'Penuhi syarat di layar utama.',
    'Gugah menunjukkan izin apa saja yang masih kurang, dan membukakan halamannya.',
  ],
  ['Setel alarm dua menit lagi.', 'Kunci layarnya, lalu pastikan Anda benar-benar dibuat berdiri.'],
] as const

/** Matahari terbit penuh, lalu tombol unduhnya. */
export function Penutup() {
  const bagian = useRef<HTMLElement>(null)
  // Baru terbit setelah judulnya sampai di bagian langit yang teduh.
  useFajar(bagian, 0.24, 0.9, ['top 35%', 'top -5%'])
  useMuncul(bagian)
  return (
    <section ref={bagian} id="unduh" className="penutup wadah">
      <h2 className="judul-besar muncul">Besok, matahari naik karena langkah Anda.</h2>
      <div className="penutup__unduh muncul" data-jeda="0.1">
        <a href={berkas} download className="kaca tombol-utama tombol-unduh">
          <LapisKaca isi="aksen" sudut={48} />
          <svg viewBox="0 0 24 24" aria-hidden>
            <path className="tombol-unduh__panah" d="M12 3v12m-5-5 5 5 5-5" />
            <path d="M4 20h16" />
          </svg>
          <span>
            Unduh Gugah
            <small>Android 8 ke atas, {UKURAN} MB</small>
          </span>
        </a>
      </div>
      <Kaca isi="tahan" className="penutup__cara muncul">
        <ol className="cara">
          {CARA.map(([judul, isi]) => (
            <li key={judul}>
              <h3>{judul}</h3>
              <p>{isi}</p>
            </li>
          ))}
        </ol>
        <footer className="kaki redup">
          <p>Gugah berarti membangunkan, dalam bahasa Jawa.</p>
          <p>Versi {versi}. Kedelapan nada bawaannya dibuat sendiri.</p>
        </footer>
      </Kaca>
    </section>
  )
}
