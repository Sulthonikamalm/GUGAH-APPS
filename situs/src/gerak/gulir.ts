import { useGSAP } from '@gsap/react'
import gsap from 'gsap'
import { ScrollTrigger } from 'gsap/ScrollTrigger'
import Lenis from 'lenis'
import 'lenis/dist/lenis.css'
import { useEffect, type RefObject } from 'react'
import { halaman } from '../langit/medan'

gsap.registerPlugin(ScrollTrigger, useGSAP)
gsap.defaults({ ease: 'power3.out', duration: 0.9 })

export const GERAK_BIASA = '(prefers-reduced-motion: no-preference)'
export const gerakDikurangi = () => !window.matchMedia(GERAK_BIASA).matches

let lenisAktif: Lenis | null = null

/** Menempatkan [elemen] tepat di puncak layar. */
export const gulirKe = (elemen: HTMLElement) =>
  lenisAktif ? lenisAktif.scrollTo(elemen, { duration: 0.9 }) : elemen.scrollIntoView()

/** Gulir halus dan ScrollTrigger digerakkan oleh satu detak yang sama. */
export function useGulirHalus() {
  useEffect(() => {
    if (gerakDikurangi()) return
    const lenis = new Lenis({ autoRaf: false, anchors: true, allowNestedScroll: true })
    lenisAktif = lenis
    const detak = (detik: number) => lenis.raf(detik * 1000)
    lenis.on('scroll', ScrollTrigger.update)
    gsap.ticker.add(detak, false, true)
    gsap.ticker.lagSmoothing(0)
    return () => {
      gsap.ticker.remove(detak)
      lenis.destroy()
      lenisAktif = null
    }
  }, [])
}

/** Memindahkan ufuk dari [dari] ke [ke] selagi [bagian] masuk ke layar. */
export function useFajar(
  bagian: RefObject<HTMLElement | null>,
  dari: number,
  ke: number,
  [mulai, selesai] = ['top 90%', 'top 15%'],
) {
  useGSAP(
    () => {
      gsap.fromTo(
        halaman,
        { fajar: dari },
        {
          fajar: ke,
          ease: 'none',
          immediateRender: false,
          scrollTrigger: { trigger: bagian.current, start: mulai, end: selesai, scrub: true },
        },
      )
    },
    { scope: bagian },
  )
}

/** Isi berkelas `muncul` naik ke tempatnya saat pertama kali terlihat. */
export function useMuncul(bagian: RefObject<HTMLElement | null>) {
  useGSAP(
    () => {
      gsap.matchMedia(bagian).add(GERAK_BIASA, () => {
        for (const elemen of gsap.utils.toArray<HTMLElement>('.muncul')) {
          gsap.fromTo(
            elemen,
            { y: 56, autoAlpha: 0 },
            {
              y: 0,
              autoAlpha: 1,
              delay: Number(elemen.dataset.jeda ?? 0),
              scrollTrigger: { trigger: elemen, start: 'top 88%', once: true },
            },
          )
        }
      })
    },
    { scope: bagian },
  )
}
