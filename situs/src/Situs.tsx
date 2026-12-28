import { useState } from 'react'
import { Bento } from './bagian/Bento'
import { Film } from './bagian/Film'
import { Getaran } from './bagian/Getaran'
import { Kepala } from './bagian/Kepala'
import { Penutup } from './bagian/Penutup'
import { Perjalanan } from './bagian/Perjalanan'
import { ALARM_PERAGAAN } from './data/alarm'
import { useGulirHalus } from './gerak/gulir'
import { Demo } from './demo/Demo'
import { Corak } from './komponen/Corak'
import { KanvasLangit } from './langit/KanvasLangit'

export function Situs() {
  useGulirHalus()
  const [catatan, setCatatan] = useState(ALARM_PERAGAAN[0]!.catatan)
  return (
    <>
      <Corak />
      <KanvasLangit className="langit-halaman" />
      <KanvasLangit className="langit-halaman langit-halaman--depan" />
      <Kepala />
      <main>
        <Perjalanan />
        <Film />
        <Getaran />
        <Bento catatan={catatan} saatCatatanBerubah={setCatatan} />
        <Demo catatan={catatan} />
        <Penutup />
      </main>
    </>
  )
}
