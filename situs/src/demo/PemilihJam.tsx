import gsap from 'gsap'
import { useEffect, useRef, useState, type KeyboardEvent, type PointerEvent } from 'react'
import './pemilih-jam.css'
import { AngkaCair } from '../komponen/AngkaCair'
import { Kaca } from '../langit/Kaca'

const JARAK = 92
const SEKITAR = [-2, -1, 0, 1, 2]

interface PropsRoda {
  nama: string
  jumlah: number
  nilai: number
  saatBerubah: (nilai: number) => void
}

const putar = (angka: number, jumlah: number) => ((angka % jumlah) + jumlah) % jumlah

/** Satu roda angka. Bisa diseret, diketuk, atau diputar dengan tombol panah. */
function Roda({ nama, jumlah, nilai, saatBerubah }: PropsRoda) {
  const [letak, setLetak] = useState(nilai)
  const kini = useRef(nilai)
  const seret = useRef<{ y: number; letak: number; skala: number } | null>(null)
  const gerak = useRef<gsap.core.Tween>(null)

  const pindah = (baru: number) => {
    kini.current = baru
    setLetak(baru)
  }
  const menuju = (sasaran: number) => {
    gerak.current?.kill()
    const alir = { letak: kini.current }
    gerak.current = gsap.to(alir, {
      letak: Math.round(sasaran),
      duration: 0.45,
      onUpdate: () => pindah(alir.letak),
      onComplete: () => saatBerubah(putar(Math.round(sasaran), jumlah)),
    })
  }
  useEffect(() => () => void gerak.current?.kill(), [])

  const tekan = (kejadian: PointerEvent<HTMLDivElement>) => {
    const elemen = kejadian.currentTarget
    elemen.setPointerCapture(kejadian.pointerId)
    gerak.current?.kill()
    // HP di halaman ini diperkecil, jadi jarak seretnya ikut disesuaikan.
    const skala = elemen.getBoundingClientRect().height / elemen.offsetHeight
    seret.current = { y: kejadian.clientY, letak: kini.current, skala }
  }
  const geser = (kejadian: PointerEvent) => {
    const { current: awal } = seret
    if (awal) pindah(awal.letak - (kejadian.clientY - awal.y) / awal.skala / JARAK)
  }
  const lepas = (kejadian: PointerEvent<HTMLDivElement>) => {
    const { current: awal } = seret
    if (!awal) return
    seret.current = null
    const kotak = kejadian.currentTarget.getBoundingClientRect()
    const diam = Math.abs(kejadian.clientY - awal.y) < 5
    const dariTengah = (kejadian.clientY - kotak.top - kotak.height / 2) / awal.skala / JARAK
    menuju(kini.current + (diam ? Math.round(dariTengah) : 0))
  }
  const tombol = (kejadian: KeyboardEvent) => {
    const langkah = { ArrowUp: 1, ArrowDown: -1 }[kejadian.key]
    if (!langkah) return
    kejadian.preventDefault()
    menuju(Math.round(kini.current) + langkah)
  }

  const tengah = Math.round(letak)
  return (
    <div
      className="roda"
      role="spinbutton"
      tabIndex={0}
      aria-label={nama}
      aria-valuenow={putar(tengah, jumlah)}
      aria-valuemin={0}
      aria-valuemax={jumlah - 1}
      onPointerDown={tekan}
      onPointerMove={geser}
      onPointerUp={lepas}
      onPointerCancel={lepas}
      onKeyDown={tombol}
    >
      {SEKITAR.map((selisih) => {
        const jauh = tengah + selisih - letak
        return (
          <span
            key={tengah + selisih}
            style={{
              transform: `translateY(${jauh * JARAK}px) scale(${1 - Math.min(0.3, Math.abs(jauh) * 0.14)})`,
              opacity: Math.max(0, 1 - Math.abs(jauh) * 0.68),
            }}
          >
            <AngkaCair teks={String(putar(tengah + selisih, jumlah)).padStart(2, '0')} />
          </span>
        )
      })}
    </div>
  )
}

interface Props {
  jam: number
  menit: number
  saatBerubah: (jam: number, menit: number) => void
}

/** Dua roda jam dan menit yang berputar di balik satu lensa kaca. */
export const PemilihJam = ({ jam, menit, saatBerubah }: Props) => (
  <div className="pemilih-jam">
    <Kaca className="pemilih-jam__lensa" sudut={56} />
    <Roda nama="Jam" jumlah={24} nilai={jam} saatBerubah={(baru) => saatBerubah(baru, menit)} />
    <AngkaCair teks="." className="pemilih-jam__titik" />
    <Roda nama="Menit" jumlah={60} nilai={menit} saatBerubah={(baru) => saatBerubah(jam, baru)} />
  </div>
)
