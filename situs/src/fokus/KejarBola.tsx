import gsap from 'gsap'
import { useEffect, useRef, type PointerEvent } from 'react'
import './fokus.css'
import { gerakDikurangi } from '../gerak/gulir'
import { AngkaCair } from '../komponen/AngkaCair'
import { PermainanBola, type Titik } from './permainanBola'

/** Sentuhan yang lebih lama dari ini berarti menggosok layar, bukan menebas. */
const TEBASAN_TERLAMA_MS = 350
const MELESET_PALING = 3
/** Jari bola di `fokus.css` sebelum dikecilkan. */
const JARI_GAMBAR = 46
/** Halaman yang sempat tidak tampil tidak boleh membuat bolanya melompat. */
const BINGKAI_TERLAMA_MS = 100

interface Props {
  hitungan: number
  /** Benar bila kena, salah bila lolos atau terlalu sering meleset. */
  saatSelesai: (benar: boolean) => void
}

/** Bola yang harus diketuk atau ditebas sebelum cincinnya habis. */
export function KejarBola({ hitungan, saatSelesai }: Props) {
  const arena = useRef<HTMLDivElement>(null)
  const bola = useRef<HTMLSpanElement>(null)
  const letusan = useRef<HTMLSpanElement>(null)
  const permainan = useRef(new PermainanBola())
  const sentuhan = useRef<{ id: number; mulai: number; lalu: Titik; kena: boolean } | null>(null)
  const meleset = useRef(0)
  const terkini = useRef({ hitungan, saatSelesai })
  terkini.current = { hitungan, saatSelesai }

  const lempar = () => {
    const { clientWidth, clientHeight } = arena.current!
    meleset.current = 0
    permainan.current.lempar(clientWidth, clientHeight, terkini.current.hitungan)
  }
  const gagal = () => {
    // Belum ada yang kena berarti alarmnya memang masih berbunyi penuh.
    if (terkini.current.hitungan > 0) terkini.current.saatSelesai(false)
    lempar()
  }
  const lolos = useRef(gagal)
  lolos.current = gagal

  useEffect(() => {
    lempar()
    const diam = gerakDikurangi()
    const lukis = (_: number, selisihMs: number) => {
      const main = permainan.current
      if (!diam && main.maju(Math.min(selisihMs, BINGKAI_TERLAMA_MS) / 1000)) lolos.current()
      gsap.set(bola.current, { x: main.letak.x, y: main.letak.y, scale: main.jari / JARI_GAMBAR, '--sisa': main.sisa })
    }
    const pengamat = new IntersectionObserver(([kejadian]) => {
      if (kejadian?.isIntersecting) gsap.ticker.add(lukis)
      else gsap.ticker.remove(lukis)
    })
    pengamat.observe(arena.current!)
    return () => {
      pengamat.disconnect()
      gsap.ticker.remove(lukis)
    }
  }, [])

  /** HP di halaman ini diperkecil, jadi letak jarinya dikembalikan ke satuan arena. */
  const letakJari = ({ clientX, clientY }: PointerEvent): Titik => {
    const kotak = arena.current!.getBoundingClientRect()
    const skala = kotak.width / arena.current!.offsetWidth
    return { x: (clientX - kotak.left) / skala, y: (clientY - kotak.top) / skala }
  }
  const coba = (ini: NonNullable<typeof sentuhan.current>, letak: Titik) => {
    const kena = !ini.kena && permainan.current.kena(ini.lalu, letak)
    ini.lalu = letak
    if (!kena) return
    ini.kena = true
    const { x, y } = permainan.current.letak
    const skala = permainan.current.jari / JARI_GAMBAR
    gsap.fromTo(
      letusan.current,
      { x, y, scale: skala, opacity: 1 },
      { scale: skala * 2.4, opacity: 0, duration: 0.45, ease: 'power2.out' },
    )
    navigator.vibrate?.(18)
    saatSelesai(true)
    lempar()
  }
  const sentuh = (kejadian: PointerEvent) => {
    if (sentuhan.current) return
    const lalu = letakJari(kejadian)
    sentuhan.current = { id: kejadian.pointerId, mulai: kejadian.timeStamp, lalu, kena: false }
    coba(sentuhan.current, lalu)
  }
  const geser = (kejadian: PointerEvent) => {
    const ini = sentuhan.current
    if (ini?.id !== kejadian.pointerId) return
    if (kejadian.timeStamp - ini.mulai <= TEBASAN_TERLAMA_MS) coba(ini, letakJari(kejadian))
  }
  const lepas = (kejadian: PointerEvent, dihitung: boolean) => {
    const ini = sentuhan.current
    if (ini?.id !== kejadian.pointerId) return
    sentuhan.current = null
    if (dihitung && !ini.kena && ++meleset.current >= MELESET_PALING) gagal()
  }

  return (
    <div
      ref={arena}
      className="arena"
      role="application"
      aria-label="Kejar bola"
      onPointerDown={sentuh}
      onPointerMove={geser}
      onPointerUp={(kejadian) => lepas(kejadian, true)}
      // Dibatalkan peramban berarti pengunjung sebenarnya sedang menggulir.
      onPointerCancel={(kejadian) => lepas(kejadian, false)}
      onPointerLeave={(kejadian) => lepas(kejadian, false)}
    >
      <AngkaCair teks={String(hitungan)} tebal={0.085} className="arena__angka" />
      <span ref={letusan} className="arena__letusan" />
      <span ref={bola} className="arena__bola">
        <svg viewBox="-1.4 -1.4 2.8 2.8" aria-hidden>
          <circle r="1.22" pathLength={1} />
        </svg>
      </span>
    </div>
  )
}
