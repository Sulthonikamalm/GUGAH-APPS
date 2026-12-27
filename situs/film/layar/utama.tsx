import gsap from 'gsap'
import { useState } from 'react'
import { flushSync } from 'react-dom'
import { createRoot } from 'react-dom/client'
import '../../src/gaya/token.css'
import '../../src/gaya/dasar.css'
import './layar.css'
import { pemutar } from '../../src/bunyi/pemutar'
import { ALARM_PERAGAAN, type Alarm } from '../../src/data/alarm'
import { LayarUbah } from '../../src/demo/LayarUbah'
import { Corak } from '../../src/komponen/Corak'
import { LayarAlarm } from '../../src/komponen/LayarAlarm'
import { fajarDering, LayarBerdering, type KeadaanDering } from '../../src/komponen/LayarBerdering'
import { LayarBiasa, LayarSiang } from '../../src/komponen/LayarBiasa'
import { Ponsel } from '../../src/komponen/Ponsel'
import { TombolUtama } from '../../src/komponen/TombolUtama'
import { buatMedanHp } from '../../src/langit/medan'
import { susunUbah } from './ubah'

gsap.ticker.lagSmoothing(0)
pemutar.putar = async () => {}
Element.prototype.setPointerCapture = () => {}

/** Satu keadaan layar yang akan dipotret. */
type Tampilan =
  | { layar: 'biasa'; jam: string; ditekan?: boolean }
  | { layar: 'siang' | 'alarm' | 'ubah' }
  | { layar: 'dering'; keadaan: KeadaanDering; jam: string; tombol?: string }

const [utama, ...lainnya] = ALARM_PERAGAAN
/** Alarm yang akan diatur dimulai dari keadaan yang belum pas. */
const ALARM_AWAL: Alarm = { ...utama!, jam: 6, menit: 10, hari: [], idNada: 'bergilir' }
const medan = buatMedanHp(0.24)
let tampilkan: (tampilan: Tampilan) => void

function Layar() {
  const [tampilan, setTampilan] = useState<Tampilan>({ layar: 'alarm' })
  tampilkan = setTampilan
  return (
    <Ponsel medan={medan}>
      <Corak />
      {tampilan.layar === 'biasa' && <LayarBiasa />}
      {tampilan.layar === 'siang' && <LayarSiang />}
      {tampilan.layar === 'alarm' && (
        <LayarAlarm daftar={[utama!, ...lainnya]} saatDiaktifkan={() => {}} saatDibuka={() => {}} />
      )}
      {tampilan.layar === 'ubah' && (
        <LayarUbah
          asal={ALARM_AWAL}
          baru={false}
          saatJamBerubah={() => {}}
          saatSimpan={() => {}}
          saatHapus={() => {}}
          saatKembali={() => {}}
        />
      )}
      {tampilan.layar === 'dering' && (
        <LayarBerdering
          keadaan={tampilan.keadaan}
          jam={tampilan.jam}
          catatan="Presentasi jam 7. Baju sudah disetrika, tinggal mandi."
          tombol={tampilan.tombol && <TombolUtama redup>{tampilan.tombol}</TombolUtama>}
        />
      )}
    </Ponsel>
  )
}

createRoot(document.getElementById('akar')!).render(<Layar />)

/** Dipanggil pemotret layar. */
Object.assign(window, {
  layar: {
    tampil(tampilan: Tampilan) {
      medan.fajar = tampilan.layar === 'dering' ? fajarDering(tampilan.keadaan) : 0.24
      flushSync(() => tampilkan(tampilan))
      if (tampilan.layar !== 'biasa') return
      document.querySelector('.biasa__jam')!.textContent = tampilan.jam
      document.querySelector<HTMLElement>('.biasa')!.dataset.ditekan = String(!!tampilan.ditekan)
    },
    ubah: susunUbah,
  },
})
