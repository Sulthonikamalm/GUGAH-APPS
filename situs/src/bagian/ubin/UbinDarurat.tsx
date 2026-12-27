import { useState } from 'react'
import { useTahan } from '../../gerak/useTahan'
import { AngkaCair } from '../../komponen/AngkaCair'
import { TombolUtama } from '../../komponen/TombolUtama'
import { Kaca } from '../../langit/Kaca'

const LAMA_DETIK = 60

export function UbinDarurat() {
  const [tuntas, setTuntas] = useState(false)
  const { sisaDetik, kendali } = useTahan(LAMA_DETIK, () => setTuntas(true))
  return (
    <Kaca isi="tahan" className="ubin ubin--darurat muncul">
      <AngkaCair teks={String(tuntas ? 0 : (sisaDetik ?? LAMA_DETIK))} tebal={0.075} />
      <div className="ubin__kata">
        <h3 className="judul-sedang">Ada jalan darurat.</h3>
        <p className="redup">
          {tuntas
            ? 'Anda sabar sekali. Alarmnya berhenti.'
            : 'Untuk kaki cedera atau tempat umum. Sekali lepas, hitungannya mulai lagi.'}
        </p>
      </div>
      <TombolUtama redup {...kendali}>
        {sisaDetik === null ? 'Tahan 60 detik' : 'Jangan dilepas'}
      </TombolUtama>
    </Kaca>
  )
}
