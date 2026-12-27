import gsap from 'gsap'
import { useEffect, useRef, useState } from 'react'
import './pemilih-hari.css'
import { namaHari } from '../data/alarm'
import { gerakDikurangi } from '../gerak/gulir'

const HARI = [1, 2, 3, 4, 5, 6, 7]
const LEBAR = 56
const TENGAH = 36
const JARI = 24

interface Props {
  /** Selalu urut dari Senin. */
  terpilih: number[]
  saatBerubah: (hari: number[]) => void
}

/** Hari terpilih yang bersebelahan menyatu seperti tetesan air. */
export function PemilihHari({ terpilih, saatBerubah }: Props) {
  const tujuan = HARI.map((hari) => Number(terpilih.includes(hari)))
  const [isi, setIsi] = useState(tujuan)
  const kini = useRef(tujuan)
  const kunci = tujuan.join()

  useEffect(() => {
    const [dari, ke] = [kini.current, kunci.split(',').map(Number)]
    const alir = { maju: 0 }
    const gerak = gsap.to(alir, {
      maju: 1,
      duration: gerakDikurangi() ? 0 : 0.42,
      ease: 'back.out(1.7)',
      onUpdate: () => {
        kini.current = dari.map((awal, i) => awal + (ke[i]! - awal) * alir.maju)
        setIsi(kini.current)
      },
    })
    return () => void gerak.kill()
  }, [kunci])

  const balik = (hari: number) =>
    saatBerubah(
      terpilih.includes(hari)
        ? terpilih.filter((satu) => satu !== hari)
        : [...terpilih, hari].sort((a, b) => a - b),
    )

  return (
    <div className="hari">
      <svg viewBox={`0 0 ${LEBAR * HARI.length} ${TENGAH * 2}`} aria-hidden>
        <path d={bentukTetesan(isi)} />
      </svg>
      {HARI.map((hari) => (
        <button
          key={hari}
          type="button"
          aria-pressed={terpilih.includes(hari)}
          onClick={() => balik(hari)}
        >
          {namaHari(hari)}
        </button>
      ))}
    </div>
  )
}

/** Lingkaran setiap hari dan leher di antaranya, rumus yang sama dengan `pemilih_hari.dart`. */
function bentukTetesan(isi: number[]) {
  return isi
    .map((penuh, urutan) => {
      if (penuh <= 0) return ''
      const x = LEBAR * (urutan + 0.5)
      const jari = JARI * penuh
      const lingkaran = `M${x - jari} ${TENGAH}a${jari} ${jari} 0 1 1 ${jari * 2} 0a${jari} ${jari} 0 1 1 ${-jari * 2} 0Z`
      const sambung = Math.min(1, Math.max(0, Math.min(penuh, isi[urutan + 1] ?? 0)))
      const leher = (sambung - 0.55) / 0.45
      if (leher <= 0) return lingkaran
      const tinggi = JARI * sambung
      const cekung = tinggi * (2 * leher - 1)
      const [kanan, antara] = [x + LEBAR, x + LEBAR / 2]
      return `${lingkaran}M${x} ${TENGAH - tinggi}Q${antara} ${TENGAH - cekung} ${kanan} ${TENGAH - tinggi}V${TENGAH + tinggi}Q${antara} ${TENGAH + cekung} ${x} ${TENGAH + tinggi}Z`
    })
    .join('')
}
