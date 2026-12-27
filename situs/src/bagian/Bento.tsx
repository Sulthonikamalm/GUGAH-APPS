import { useRef } from 'react'
import './bento.css'
import { useFajar, useMuncul } from '../gerak/gulir'
import { UbinCatatan } from './ubin/UbinCatatan'
import { UbinDarurat } from './ubin/UbinDarurat'
import { UbinDaya } from './ubin/UbinDaya'
import { UbinGiliran } from './ubin/UbinGiliran'
import { UbinHari } from './ubin/UbinHari'
import { UbinIzin } from './ubin/UbinIzin'
import { UbinTantangan } from './ubin/UbinTantangan'
import { UbinVolume } from './ubin/UbinVolume'

interface Props {
  catatan: string
  saatCatatanBerubah: (catatan: string) => void
}

export function Bento({ catatan, saatCatatanBerubah }: Props) {
  const bagian = useRef<HTMLElement>(null)
  useFajar(bagian, 0.2, 0.3)
  useMuncul(bagian)
  return (
    <section ref={bagian} id="penjagaan" className="bento wadah">
      <h2 className="judul-besar muncul">Semua jalan kabur sudah ditutup.</h2>
      <div className="bento__petak">
        <UbinVolume />
        <UbinDaya />
        <UbinHari />
        <UbinIzin />
        <UbinCatatan catatan={catatan} saatBerubah={saatCatatanBerubah} />
        <UbinDarurat />
        <UbinTantangan />
        <UbinGiliran />
      </div>
    </section>
  )
}
