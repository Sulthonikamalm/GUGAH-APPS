import { useState } from 'react'
import { LayarBerdering, type KeadaanDering } from '../../komponen/LayarBerdering'
import { Ponsel } from '../../komponen/Ponsel'
import { TombolUtama } from '../../komponen/TombolUtama'
import { Kaca } from '../../langit/Kaca'
import { buatMedanHp } from '../../langit/medan'

const KEADAAN: KeadaanDering = { tahap: 'goyang', hitungan: 0, target: 20, sisaDetik: 0 }

/** Layar boleh mati, tetapi HP-nya tetap bergetar. */
export function UbinDaya() {
  const [medan] = useState(() => buatMedanHp(0.28))
  const [padam, setPadam] = useState(false)
  return (
    <Kaca isi="tahan" className="ubin ubin--daya muncul">
      <div className="ubin__kata">
        <h3 className="judul-sedang">Layarnya mati, getarannya tidak.</h3>
        <p className="redup">
          HP dimatikan lalu dinyalakan lagi pun alarmnya lanjut, bahkan sebelum kunci layar dibuka.
        </p>
        <TombolUtama redup className="ubin__tombol" onClick={() => setPadam(!padam)}>
          {padam ? 'Nyalakan layar' : 'Tekan tombol daya'}
        </TombolUtama>
      </div>
      <div className="ubin__hp" inert>
        <Ponsel medan={medan} padam={padam} className="bergetar">
          <LayarBerdering keadaan={KEADAAN} jam="05.00" catatan="" />
        </Ponsel>
      </div>
    </Kaca>
  )
}
