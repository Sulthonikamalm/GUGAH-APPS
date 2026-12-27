import { useCallback, type ReactNode, type Ref } from 'react'
import './ponsel.css'
import { KanvasLangit } from '../langit/KanvasLangit'
import { KonteksMedan, type Medan } from '../langit/medan'

interface Props {
  medan: Medan
  children: ReactNode
  /** Layar mati saat tombol daya ditekan atau alarm biasa dimatikan. */
  padam?: boolean
  className?: string
  acuan?: Ref<HTMLDivElement>
}

/** Rangka HP. Layarnya memakai ukuran asli aplikasi, 393 × 873, lalu dikecilkan oleh `--skala`. */
export function Ponsel({ medan, children, padam = false, className = '', acuan }: Props) {
  const pasangAkar = useCallback(
    (elemen: HTMLDivElement | null) => {
      medan.akar = elemen ?? undefined
    },
    [medan],
  )
  return (
    <div className={`ponsel ${className}`} ref={acuan}>
      <span className="ponsel__tombol ponsel__tombol--volume" />
      <span className="ponsel__tombol ponsel__tombol--daya" />
      <div className="ponsel__layar">
        <div className="ponsel__isi malam" ref={pasangAkar}>
          <KonteksMedan value={medan}>
            <KanvasLangit className="ponsel__langit" />
            {children}
          </KonteksMedan>
        </div>
        <span className="ponsel__padam" data-padam={padam} />
        <span className="ponsel__kamera" />
      </div>
    </div>
  )
}
