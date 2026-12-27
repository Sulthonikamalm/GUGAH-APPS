import gsap from 'gsap'
import { useEffect, useRef, useState, type KeyboardEvent, type PointerEvent } from 'react'

/** Tombol yang baru bekerja setelah ditahan penuh. Dilepas berarti mulai dari nol. */
export function useTahan(lamaDetik: number, saatPenuh: () => void) {
  /** Kosong berarti sedang tidak ditahan. */
  const [sisaDetik, setSisaDetik] = useState<number | null>(null)
  const pewaktu = useRef<gsap.core.Tween>(null)
  const penuh = useRef(saatPenuh)
  penuh.current = saatPenuh

  const lepas = () => {
    pewaktu.current?.kill()
    pewaktu.current = null
    setSisaDetik(null)
  }

  const tekan = () => {
    if (pewaktu.current) return
    const hitung = { sisa: lamaDetik }
    pewaktu.current = gsap.to(hitung, {
      sisa: 0,
      duration: lamaDetik,
      ease: 'none',
      onStart: () => setSisaDetik(lamaDetik),
      onUpdate: () => setSisaDetik(Math.ceil(hitung.sisa)),
      onComplete: () => {
        lepas()
        penuh.current()
      },
    })
  }

  useEffect(() => () => void pewaktu.current?.kill(), [])

  const tombolTahan = (kejadian: KeyboardEvent) => kejadian.key === ' ' || kejadian.key === 'Enter'
  const kendali = {
    onPointerDown: (kejadian: PointerEvent<HTMLElement>) => {
      kejadian.currentTarget.setPointerCapture(kejadian.pointerId)
      tekan()
    },
    onPointerUp: lepas,
    onPointerCancel: lepas,
    onBlur: lepas,
    onKeyDown: (kejadian: KeyboardEvent) => {
      if (!tombolTahan(kejadian)) return
      kejadian.preventDefault()
      tekan()
    },
    onKeyUp: (kejadian: KeyboardEvent) => tombolTahan(kejadian) && lepas(),
    onContextMenu: (kejadian: { preventDefault: () => void }) => kejadian.preventDefault(),
  }
  return { sisaDetik, kendali }
}
