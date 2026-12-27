import { useEffect, useRef } from 'react'
import { LAYAR_HP, selamaTerlihat, ufukTampil, useMedan } from './medan'
import { pelukis } from './pelukis'

/** Langitnya mulus tanpa garis tajam, jadi cukup dilukis pada separuh ketajaman. */
const KETAJAMAN = 0.5

/** Latar langit milik medan terdekat. */
export function KanvasLangit({ className }: { className: string }) {
  const acuan = useRef<HTMLCanvasElement>(null)
  const medan = useMedan()

  useEffect(() => {
    const kanvas = acuan.current!
    let terakhir = ''
    return selamaTerlihat(kanvas, () => {
      const layar: [number, number] = medan.akar
        ? [LAYAR_HP.lebar, LAYAR_HP.tinggi]
        : [window.innerWidth, window.innerHeight]
      const fajar = ufukTampil(medan)
      const kunci = `${layar} ${fajar.toFixed(4)} ${medan.siang.toFixed(3)}`
      if (kunci === terakhir) return
      terakhir = kunci
      pelukis.lukis(kanvas, { layar, fajar, siang: medan.siang }, KETAJAMAN)
    })
  }, [medan])

  return <canvas ref={acuan} className={className} aria-hidden />
}
