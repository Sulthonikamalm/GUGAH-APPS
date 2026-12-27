import gsap from 'gsap'
import { useSyncExternalStore } from 'react'
import { gerakDikurangi } from '../gerak/gulir'
import { halaman } from '../langit/medan'

type Tema = 'malam' | 'siang'

const KUNCI = 'gugah-tema'
const WARNA_BILAH: Record<Tema, string> = { malam: '#060f14', siang: '#d5e4e3' }
const sistem = window.matchMedia('(prefers-color-scheme: light)')
const pendengar = new Set<() => void>()

const temaKini = () => document.documentElement.dataset.tema as Tema

/** Matahari di langit halaman ikut terbit atau terbenam bersama warna CSS-nya. */
function pasang(tema: Tema) {
  document.documentElement.dataset.tema = tema
  document.querySelector('meta[name=theme-color]')?.setAttribute('content', WARNA_BILAH[tema])
  gsap.to(halaman, {
    siang: tema === 'siang' ? 1 : 0,
    duration: gerakDikurangi() ? 0 : 1.1,
    ease: 'power1.inOut',
    overwrite: 'auto',
  })
  for (const kabarkan of pendengar) kabarkan()
}

function tersimpan() {
  try {
    return localStorage.getItem(KUNCI)
  } catch {
    return null // Penyimpanan bisa diblokir peramban. Tema tetap berfungsi untuk kunjungan ini.
  }
}

sistem.addEventListener('change', () => {
  if (!tersimpan()) pasang(sistem.matches ? 'siang' : 'malam')
})

function alihkan() {
  const baru = temaKini() === 'malam' ? 'siang' : 'malam'
  try {
    localStorage.setItem(KUNCI, baru)
  } catch {
    // Pilihannya hanya tidak diingat pada kunjungan berikutnya.
  }
  pasang(baru)
}

function langgan(kabarkan: () => void) {
  pendengar.add(kabarkan)
  return () => void pendengar.delete(kabarkan)
}

export const useTema = () => [useSyncExternalStore(langgan, temaKini), alihkan] as const
