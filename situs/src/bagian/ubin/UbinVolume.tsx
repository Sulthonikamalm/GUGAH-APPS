import { useEffect, useRef, useState, type CSSProperties } from 'react'
import { Kaca } from '../../langit/Kaca'

/** Selang yang sama dengan pemeriksaan volume di aplikasi. */
const SELANG_PERIKSA_MS = 500

/** Volume yang diturunkan pengunjung selalu dikembalikan ke penuh. */
export function UbinVolume() {
  const [volume, setVolume] = useState(100)
  const [ditarik, setDitarik] = useState(false)
  const pewaktu = useRef(0)
  useEffect(() => () => clearTimeout(pewaktu.current), [])

  const ubah = (baru: number) => {
    setVolume(baru)
    clearTimeout(pewaktu.current)
    pewaktu.current = window.setTimeout(() => setVolume(100), SELANG_PERIKSA_MS)
  }

  return (
    <Kaca isi="tahan" className="ubin ubin--volume muncul">
      <div
        className="tabung"
        data-ditarik={ditarik}
        style={{ '--isi': volume / 100 } as CSSProperties}
      >
        <span className="tabung__cairan" />
        <span className="tabung__angka">{volume}%</span>
        <input
          type="range"
          aria-label="Kecilkan volume alarm"
          value={volume}
          onChange={(kejadian) => ubah(Number(kejadian.target.value))}
          onPointerDown={() => setDitarik(true)}
          onPointerUp={() => setDitarik(false)}
          onPointerCancel={() => setDitarik(false)}
        />
      </div>
      <div className="ubin__kata">
        <h3 className="judul-sedang">Volumenya tidak bisa dikecilkan.</h3>
        <p className="redup">Coba turunkan. Setengah detik kemudian sudah penuh lagi.</p>
      </div>
    </Kaca>
  )
}
