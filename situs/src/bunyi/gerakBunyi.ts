import gsap from 'gsap'
import { useEffect, type RefObject } from 'react'
import { gerakDikurangi } from '../gerak/gulir'
import { pemutar, useBerbunyi, type Pemilik } from './pemutar'

/** Sisa hentakan di setiap bingkai, supaya redanya terasa seperti motor yang berhenti. */
const SISA = 0.8

/**
 * Selama [pemilik] berbunyi, kekuatan hentakan ditulis ke `--hentak` dan getarannya ke
 * `--getar-x` milik [akar]. Bunyinya berhenti saat [akar] keluar dari layar.
 */
export function useGerakBunyi(akar: RefObject<HTMLElement | null>, pemilik: Pemilik) {
  const berbunyi = useBerbunyi(pemilik)

  useEffect(() => {
    const elemen = akar.current
    if (!berbunyi || !elemen) return
    let kuat = 0
    const detak = (detik: number) => {
      kuat = Math.max(pemutar.hentakanKini(), kuat * SISA)
      elemen.style.setProperty('--hentak', kuat.toFixed(3))
      elemen.style.setProperty('--getar-x', `${(Math.sin(detik * 190) * kuat * 2.6).toFixed(2)}px`)
    }
    if (!gerakDikurangi()) gsap.ticker.add(detak)
    const pengamat = new IntersectionObserver(([kejadian]) => {
      if (!kejadian?.isIntersecting) pemutar.berhenti()
    })
    pengamat.observe(elemen)
    return () => {
      gsap.ticker.remove(detak)
      pengamat.disconnect()
      elemen.style.removeProperty('--hentak')
      elemen.style.removeProperty('--getar-x')
    }
  }, [akar, berbunyi])

  return berbunyi
}
