import gsap from 'gsap'
import { useEffect, useRef, type CSSProperties } from 'react'
import './garis-waktu.css'
import { pemutar } from '../bunyi/pemutar'
import { PUTARAN_MS, type Hentakan } from '../data/nada'

interface Props {
  hentakan: Hentakan[]
  berbunyi: boolean
}

const porsi = (ms: number) => `${(ms / PUTARAN_MS) * 100}%`
const DETIK = Array.from({ length: PUTARAN_MS / 2_000 }, (_, i) => i * 2)

/** Hentakan sepanjang satu putaran nada. Selama berbunyi, penandanya bergerak bersama suara. */
export function GarisWaktu({ hentakan, berbunyi }: Props) {
  const akar = useRef<HTMLDivElement>(null)

  useEffect(() => {
    if (!berbunyi) return
    const elemen = akar.current!
    const batang = elemen.querySelectorAll<HTMLElement>('.garis__hentakan')
    const detak = () => {
      const posisi = pemutar.posisiMs() ?? 0
      elemen.style.setProperty('--posisi', porsi(posisi))
      hentakan.forEach(({ mulai, durasi }, i) => {
        batang[i]!.dataset.menyala = String(posisi >= mulai && posisi < mulai + durasi)
      })
    }
    gsap.ticker.add(detak)
    return () => {
      gsap.ticker.remove(detak)
      for (const satu of batang) delete satu.dataset.menyala
    }
  }, [berbunyi, hentakan])

  return (
    <div ref={akar} className="garis" data-berbunyi={berbunyi} aria-hidden>
      <div className="garis__bidang">
        {hentakan.map(({ mulai, durasi, kekuatan }, urutan) => (
          <span
            key={urutan}
            className="garis__hentakan"
            style={
              {
                left: porsi(mulai),
                width: `calc(${porsi(durasi)} - 2px)`,
                '--tinggi': kekuatan / 255,
              } as CSSProperties
            }
          />
        ))}
        <span className="garis__penanda" />
      </div>
      <div className="garis__detik">
        {DETIK.map((detik) => (
          <span key={detik} style={{ left: porsi(detik * 1_000) }}>
            {detik}
          </span>
        ))}
      </div>
    </div>
  )
}
