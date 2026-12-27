import { useState } from 'react'
import { ringkasanHari } from '../../data/alarm'
import { PemilihHari } from '../../komponen/PemilihHari'
import { Kaca } from '../../langit/Kaca'

export function UbinHari() {
  const [hari, setHari] = useState([1, 2, 3, 4, 5])
  return (
    <Kaca isi="tahan" className="ubin ubin--hari muncul">
      <div className="ubin__kata">
        <h3 className="judul-sedang">Hari yang berurutan menyatu.</h3>
        <p className="redup">Alarmnya berulang: {ringkasanHari(hari)}</p>
      </div>
      <PemilihHari terpilih={hari} saatBerubah={setHari} />
    </Kaca>
  )
}
