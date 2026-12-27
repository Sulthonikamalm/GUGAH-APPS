import { useMemo, useRef, useState } from 'react'
import './getaran.css'
import { useGerakBunyi } from '../bunyi/gerakBunyi'
import { pemutar } from '../bunyi/pemutar'
import {
  KEKUATAN,
  KERAPATAN,
  NADA,
  PUTARAN_MS,
  susunPola,
  type Hentakan,
  type IdNada,
} from '../data/nada'
import { useFajar, useMuncul } from '../gerak/gulir'
import { GarisWaktu } from '../komponen/GarisWaktu'
import { PengaturTingkat } from '../komponen/PengaturTingkat'
import { Kaca } from '../langit/Kaca'
import { FAJAR_AKHIR } from './adegan'

/** Ringkasan yang sama dengan yang ditulis aplikasi di bawah garis waktunya. */
function rasa(pola: Hentakan[]) {
  const jumlah = pola.reduce((total, { durasi }) => total + durasi, 0)
  const terpanjang = Math.max(...pola.map(({ durasi }) => durasi))
  const detik = (terpanjang / 1000).toFixed(terpanjang % 100 ? 2 : 1).replace('.', ',')
  return `Bergetar ${Math.round((jumlah / PUTARAN_MS) * 100)}% dari waktu, paling lama ${detik} detik.`
}

const BISA_BERGETAR = 'vibrate' in navigator && window.matchMedia('(pointer: coarse)').matches

export function Getaran() {
  const bagian = useRef<HTMLElement>(null)
  useFajar(bagian, FAJAR_AKHIR, 0.2)
  useMuncul(bagian)
  const berbunyi = useGerakBunyi(bagian, 'getaran')
  const [terpilih, setTerpilih] = useState<IdNada>('genderang')
  const [tingkat, setTingkat] = useState({ kerapatan: 3, kekuatan: 2 })
  const pola = useMemo(
    () => susunPola(terpilih, tingkat.kerapatan, tingkat.kekuatan),
    [terpilih, tingkat],
  )

  const ketuk = (id: IdNada) => {
    if (berbunyi === id) return pemutar.berhenti()
    setTerpilih(id)
    void pemutar.putar('getaran', id, susunPola(id, tingkat.kerapatan, tingkat.kekuatan))
  }

  const ubah = (baru: Partial<typeof tingkat>) => {
    const jadi = { ...tingkat, ...baru }
    setTingkat(jadi)
    if (berbunyi) pemutar.gantiPola(susunPola(terpilih, jadi.kerapatan, jadi.kekuatan))
  }

  return (
    <section ref={bagian} id="getaran" className="getaran wadah">
      <div className="getaran__pengantar">
        <h2 className="judul-besar muncul">Getarannya ikut lagu.</h2>
        <p className="muncul" data-jeda="0.1">
          Gugah mencari dentuman di setiap nada, lalu menghentak di detik yang sama. Lagu dari HP
          Anda pun bisa, sampai 20 MB.{' '}
          {BISA_BERGETAR && 'Ketuk satu nada, dan HP Anda ikut bergetar.'}
        </p>
      </div>

      <div className="getaran__susunan">
        <ul className="daftar-nada">
          {NADA.map(({ id, nama, sifat }) => (
            <li key={id} className="muncul">
              <button
                type="button"
                aria-pressed={berbunyi === id}
                data-terpilih={terpilih === id}
                onClick={() => ketuk(id)}
              >
                <span className="daftar-nada__nama">{nama}</span>
                <span className="daftar-nada__sifat">
                  {berbunyi === id ? 'Ketuk untuk berhenti' : sifat}
                </span>
              </button>
            </li>
          ))}
        </ul>

        <Kaca isi="tahan" className="getaran__panel muncul">
          <GarisWaktu hentakan={pola} berbunyi={berbunyi !== null} />
          <p className="redup">{rasa(pola)}</p>
          <div className="getaran__pengatur">
            <PengaturTingkat
              judul="Kerapatan"
              teks={(nilai) => KERAPATAN[nilai]!}
              nilai={tingkat.kerapatan}
              paling={KERAPATAN.length - 1}
              saatBerubah={(kerapatan) => ubah({ kerapatan })}
            />
            <PengaturTingkat
              judul="Kekuatan"
              teks={(nilai) => KEKUATAN[nilai]!}
              nilai={tingkat.kekuatan}
              paling={KEKUATAN.length - 1}
              saatBerubah={(kekuatan) => ubah({ kekuatan })}
            />
          </div>
        </Kaca>
      </div>
    </section>
  )
}
