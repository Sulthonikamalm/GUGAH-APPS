import { useEffect, useRef, type HTMLAttributes, type ReactNode } from 'react'
import './kaca.css'
import { LAYAR_HP, selamaTerlihat, ufukTampil, useMedan, type Medan } from './medan'
import { pelukis, rasioLayar, type Warna } from './pelukis'

/** Warna isi kaca saat malam, sama dengan `tema.dart`, lalu pasangannya saat siang. */
const ISI = {
  biasa: [
    [0.031, 0.102, 0.122, 0.32],
    [1, 1, 1, 0.34],
  ],
  tahan: [
    [0.031, 0.102, 0.122, 0.65],
    [1, 1, 1, 0.62],
  ],
  pekat: [
    [0.039, 0.102, 0.122, 0.91],
    [0.95, 0.975, 0.97, 0.94],
  ],
  aksen: [
    [1, 0.886, 0.796, 0.96],
    [0.051, 0.176, 0.208, 0.95],
  ],
} satisfies Record<string, [Warna, Warna]>

export type IsiKaca = keyof typeof ISI

interface Props extends HTMLAttributes<HTMLDivElement> {
  isi?: IsiKaca
  sudut?: number
  children?: ReactNode
}

/** Panel kaca cair yang membiaskan langit di belakangnya, sama seperti `Kaca` di aplikasi. */
export function Kaca({ isi = 'biasa', sudut = 28, className = '', children, ...sisa }: Props) {
  return (
    <div className={`kaca ${className}`} style={{ borderRadius: sudut }} {...sisa}>
      <LapisKaca isi={isi} sudut={sudut} />
      {children}
    </div>
  )
}

/** Lukisan kacanya saja, untuk elemen lain yang berkelas `kaca` seperti tombol dan tautan. */
export function LapisKaca({ isi, sudut }: { isi: IsiKaca; sudut: number }) {
  const acuan = useRef<HTMLCanvasElement>(null)
  const medan = useMedan()

  useEffect(() => {
    const kanvas = acuan.current!
    const [malam, siang] = ISI[isi]
    let terakhir = ''
    return selamaTerlihat(kanvas, () => {
      const { asal, panel, layar } = medan.akar
        ? letakDiHp(kanvas, medan.akar)
        : letakDiHalaman(kanvas)
      const fajar = ufukTampil(medan)
      const kunci = `${asal} ${panel} ${layar} ${fajar.toFixed(4)} ${medan.siang.toFixed(3)}`
      if (kunci === terakhir || !panel[0]) return
      terakhir = kunci
      const warna = malam.map((nilai, i) => nilai + (siang[i]! - nilai) * medan.siang) as Warna
      const lengkung = Math.min(sudut, panel[0] / 2, panel[1] / 2)
      pelukis.lukis(
        kanvas,
        { layar, asal, panel, sudut: lengkung, isi: warna, fajar, siang: medan.siang },
        rasioLayar(),
      )
    })
  }, [medan, isi, sudut])

  return <canvas ref={acuan} className={`kaca__lapis kaca__lapis--${isi}`} aria-hidden />
}

interface Letak {
  asal: [number, number]
  panel: [number, number]
  layar: [number, number]
}

function letakDiHalaman(kanvas: HTMLElement): Letak {
  const kotak = kanvas.getBoundingClientRect()
  return {
    asal: [Math.round(kotak.left), Math.round(kotak.top)],
    panel: [kanvas.offsetWidth, kanvas.offsetHeight],
    layar: [window.innerWidth, window.innerHeight],
  }
}

/** HP bisa miring dan mengecil, jadi letaknya dihitung dari susunan, bukan dari layar. */
function letakDiHp(kanvas: HTMLElement, akar: NonNullable<Medan['akar']>): Letak {
  let x = 0
  let y = 0
  let elemen: HTMLElement | null = kanvas
  while (elemen && elemen !== akar) {
    x += elemen.offsetLeft
    y += elemen.offsetTop - (elemen.parentElement?.scrollTop ?? 0)
    elemen = elemen.offsetParent as HTMLElement | null
  }
  return {
    asal: [x, y],
    panel: [kanvas.offsetWidth, kanvas.offsetHeight],
    layar: [LAYAR_HP.lebar, LAYAR_HP.tinggi],
  }
}
