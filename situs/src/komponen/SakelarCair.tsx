import './kendali.css'

interface Props {
  nyala: boolean
  nama: string
  saatBerubah: (nyala: boolean) => void
}

/** Sakelar dengan tetesan yang memanjang saat mengalir ke sisi lain. */
export const SakelarCair = ({ nyala, nama, saatBerubah }: Props) => (
  <button
    type="button"
    role="switch"
    aria-checked={nyala}
    aria-label={nama}
    className="sakelar"
    onClick={(kejadian) => {
      kejadian.stopPropagation()
      saatBerubah(!nyala)
    }}
  >
    <span className="sakelar__tetes" key={String(nyala)} />
  </button>
)
