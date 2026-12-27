import gsap from 'gsap'
import { createContext, useContext } from 'react'

/** Tempat langit dihitung: halaman ini, atau layar HP di dalamnya. */
export interface Medan {
  /** 0 malam pekat, 1 matahari terbit. */
  fajar: number
  /** 0 tema malam, 1 tema siang. */
  siang: number
  /** Kosong berarti seluruh jendela peramban. */
  akar?: HTMLElement
}

export const LAYAR_HP = { lebar: 393, tinggi: 873 } as const

/** Langit halaman. Nilainya digerakkan oleh gulir dan pengalih tema. */
export const halaman: Medan = {
  fajar: 0,
  siang: document.documentElement.dataset.tema === 'siang' ? 1 : 0,
}

/** Layar HP selalu malam, karena aplikasinya memang hanya punya tema gelap. */
export const buatMedanHp = (fajar: number): Medan => ({ fajar, siang: 0 })

/**
 * Shader aplikasi dibuat untuk layar tegak. Di jendela yang melebar ufuknya jauh lebih dekat, jadi
 * diturunkan supaya porsi cahayanya sama dengan di HP.
 */
export function ufukTampil(medan: Medan): number {
  if (medan.akar) return medan.fajar
  const lebih = Math.min(1, Math.max(0, window.innerWidth / window.innerHeight - 0.7))
  return medan.fajar - lebih * 0.42
}

export const KonteksMedan = createContext<Medan>(halaman)
export const useMedan = () => useContext(KonteksMedan)

type Pelukisan = () => void
const terlihat = new Set<Pelukisan>()

gsap.ticker.add(() => {
  for (const lukis of terlihat) lukis()
})

/** Memanggil [lukis] di setiap bingkai selama [kanvas] terlihat. */
export function selamaTerlihat(kanvas: HTMLCanvasElement, lukis: Pelukisan) {
  const pengamat = new IntersectionObserver(
    ([kejadian]) => {
      if (kejadian?.isIntersecting) terlihat.add(lukis)
      else terlihat.delete(lukis)
    },
    { rootMargin: '80px' },
  )
  pengamat.observe(kanvas)
  return () => {
    pengamat.disconnect()
    terlihat.delete(lukis)
  }
}
