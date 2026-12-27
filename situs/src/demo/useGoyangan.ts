import gsap from 'gsap'
import { useEffect, useRef, type RefObject } from 'react'

const JARAK_MINIMAL_MS = 280
/** Batas akselerometer yang sama dengan `PenghitungGoyangan`, dalam m/s². */
const BATAS_KERAS = 11
const BATAS_REDA = 7
const AYUNAN_TERPENDEK_PX = 44

type MintaIzin = { requestPermission?: () => Promise<string> }

/** iPhone baru memberi data gerak setelah diizinkan, dan izinnya harus diminta dari ketukan. */
export const mintaIzinGerak = () =>
  (window.DeviceMotionEvent as unknown as MintaIzin | undefined)
    ?.requestPermission?.()
    .catch(() => {})

/** Menghitung ayunan dari HP yang diseret di layar, atau dari HP pengunjung yang digoyangkan. */
export function useGoyangan(
  hp: RefObject<HTMLElement | null>,
  aktif: boolean,
  saatAyun: () => void,
) {
  const kabarkan = useRef(saatAyun)
  kabarkan.current = saatAyun

  useEffect(() => {
    const elemen = hp.current
    if (!aktif || !elemen) return
    const ikuti = gsap.quickTo(elemen, 'x', { duration: 0.18, ease: 'power2.out' })
    const miring = gsap.quickTo(elemen, 'rotation', { duration: 0.22, ease: 'power2.out' })
    let awal: number | null = null
    let ujung = 0
    let arah = 0
    let terakhir = -Infinity
    let sudahReda = true

    const ayun = (waktu: number) => {
      if (waktu - terakhir < JARAK_MINIMAL_MS) return
      terakhir = waktu
      kabarkan.current()
    }
    const tekan = (kejadian: PointerEvent) => {
      elemen.setPointerCapture(kejadian.pointerId)
      awal = ujung = kejadian.clientX
      arah = 0
    }
    const geser = (kejadian: PointerEvent) => {
      if (awal === null) return
      const jarak = gsap.utils.clamp(-130, 130, kejadian.clientX - awal)
      ikuti(jarak)
      miring(jarak / 9)
      const beda = kejadian.clientX - ujung
      if (Math.sign(beda) === arah || !arah) {
        // Masih searah, jadi ujung ayunannya ikut bergeser.
        if (Math.abs(beda) > 2 || !arah) ujung = kejadian.clientX
        if (beda) arah = Math.sign(beda)
      } else if (Math.abs(beda) > AYUNAN_TERPENDEK_PX) {
        arah = Math.sign(beda)
        ujung = kejadian.clientX
        ayun(kejadian.timeStamp)
      }
    }
    const lepas = () => {
      awal = null
      ikuti(0)
      miring(0)
    }
    const gerakan = ({ acceleration: laju, timeStamp }: DeviceMotionEvent) => {
      const besar = Math.hypot(laju?.x ?? 0, laju?.y ?? 0, laju?.z ?? 0)
      if (besar < BATAS_REDA) sudahReda = true
      if (!sudahReda || besar < BATAS_KERAS) return
      sudahReda = false
      ayun(timeStamp)
    }

    const pasang = [
      ['pointerdown', tekan],
      ['pointermove', geser],
      ['pointerup', lepas],
      ['pointercancel', lepas],
    ] as const
    for (const [nama, tugas] of pasang) elemen.addEventListener(nama, tugas)
    window.addEventListener('devicemotion', gerakan)
    return () => {
      for (const [nama, tugas] of pasang) elemen.removeEventListener(nama, tugas)
      window.removeEventListener('devicemotion', gerakan)
      lepas()
    }
  }, [hp, aktif])
}
