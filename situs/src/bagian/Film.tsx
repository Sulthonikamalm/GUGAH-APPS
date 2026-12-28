import { useEffect, useRef, useState } from 'react'
import { preconnect } from 'react-dom'
import './film.css'
import { pemutar } from '../bunyi/pemutar'
import sampulBesar from '../gambar/film-1920.webp'
import sampulKecil from '../gambar/film-960.webp'
import { useMuncul } from '../gerak/gulir'
import { LapisKaca } from '../langit/Kaca'

const YOUTUBE = 'https://www.youtube-nocookie.com'
const ALAMAT = `${YOUTUBE}/embed/XzX6Yt7tZ8w?${new URLSearchParams({
  autoplay: '1',
  playsinline: '1',
  rel: '0',
  hl: 'id',
  enablejsapi: '1',
  origin: location.origin,
})}`

const perintah = (bingkai: HTMLIFrameElement, func: 'playVideo' | 'pauseVideo') =>
  bingkai.contentWindow?.postMessage(JSON.stringify({ event: 'command', func }), YOUTUBE)

/** Pemutar YouTube baru dimuat setelah diketuk, jadi pengunjung yang hanya lewat tidak menanggungnya. */
export function Film() {
  const bagian = useRef<HTMLElement>(null)
  const layar = useRef<HTMLDivElement>(null)
  const [diputar, setDiputar] = useState(false)
  useMuncul(bagian)

  const putar = () => {
    pemutar.berhenti()
    setDiputar(true)
    layar.current!.scrollIntoView({ behavior: 'smooth', block: 'nearest' })
  }

  return (
    <section ref={bagian} className="film wadah">
      <div className="pengantar">
        <h2 className="judul-besar muncul">Satu pagi, 82 detik.</h2>
        <p className="muncul" data-jeda="0.1">
          Dari alarm yang dimatikan dua kali sampai langkah ketiga puluh. Nyalakan suaranya.
        </p>
      </div>
      <div ref={layar} id="film" className="film__layar">
        <img
          src={sampulBesar}
          srcSet={`${sampulKecil} 960w, ${sampulBesar} 1920w`}
          sizes="(max-width: 1472px) 90vw, 1320px"
          width="1920"
          height="1080"
          loading="lazy"
          decoding="async"
          alt="Tulisan Gugah dari kaca di depan matahari terbit"
        />
        {diputar ? (
          <Pemutaran />
        ) : (
          <button
            type="button"
            className="film__putar"
            onPointerEnter={() => preconnect(YOUTUBE)}
            onClick={putar}
          >
            <span className="kaca tombol-utama film__tombol">
              <LapisKaca isi="aksen" sudut={32} />
              <svg viewBox="0 0 24 24" aria-hidden>
                <path d="M8 5.5v13l10.5-6.5z" />
              </svg>
              Putar filmnya
            </span>
          </button>
        )}
      </div>
    </section>
  )
}

/** Berhenti sendiri saat keluar dari layar atau saat nada di halaman ini dibunyikan. */
function Pemutaran() {
  const acuan = useRef<HTMLIFrameElement>(null)

  useEffect(() => {
    const bingkai = acuan.current!
    const jeda = () => perintah(bingkai, 'pauseVideo')
    const pengamat = new IntersectionObserver(([kejadian]) => {
      if (!kejadian?.isIntersecting && !document.fullscreenElement) jeda()
    })
    pengamat.observe(bingkai)
    const lepas = pemutar.langgan(() => {
      if (pemutar.cuplikan()) jeda()
    })
    return () => {
      pengamat.disconnect()
      lepas()
    }
  }, [])

  return (
    <iframe
      ref={acuan}
      src={ALAMAT}
      title="Film Gugah di YouTube"
      allow="autoplay; encrypted-media; fullscreen; picture-in-picture"
      referrerPolicy="strict-origin-when-cross-origin"
      onLoad={({ currentTarget }) => {
        // Peramban HP sering mengabaikan `autoplay`, jadi perintahnya diulang setelah siap.
        perintah(currentTarget, 'playVideo')
        currentTarget.focus()
      }}
    />
  )
}
