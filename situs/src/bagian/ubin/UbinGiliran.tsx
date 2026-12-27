import { useRef, useState } from 'react'
import { useGerakBunyi } from '../../bunyi/gerakBunyi'
import { pemutar } from '../../bunyi/pemutar'
import { namaHari } from '../../data/alarm'
import { putaranGiliran, susunPola } from '../../data/nada'
import { Kaca } from '../../langit/Kaca'

const PUTARAN = putaranGiliran(new Date())

/** Jadwal nada bergilir untuk putaran yang sedang berjalan, dihitung dari tanggal pengunjung. */
export function UbinGiliran() {
  const akar = useRef<HTMLUListElement>(null)
  const berbunyi = useGerakBunyi(akar, 'giliran')
  const [terpilih, setTerpilih] = useState(0)

  const ketuk = (urutan: number) => {
    const { id } = PUTARAN[urutan]!.nada
    if (berbunyi && urutan === terpilih) return pemutar.berhenti()
    setTerpilih(urutan)
    void pemutar.putar('giliran', id, susunPola(id, 3, 2))
  }

  return (
    <Kaca isi="tahan" className="ubin ubin--giliran muncul">
      <div className="ubin__kata">
        <h3 className="judul-sedang">Nadanya berganti tiap hari.</h3>
        <p className="redup">
          Supaya otak tidak terbiasa. Dalam satu putaran, setiap nada mendapat tepat satu hari.
        </p>
      </div>
      <ul ref={akar} className="giliran">
        {PUTARAN.map(({ tanggal, hariIni, nada }, urutan) => (
          <li key={nada.id} data-hari-ini={hariIni}>
            <button
              type="button"
              aria-pressed={berbunyi !== null && urutan === terpilih}
              onClick={() => ketuk(urutan)}
            >
              <span>
                {hariIni ? 'Hari ini' : `${namaHari(tanggal.getDay() || 7)} ${tanggal.getDate()}`}
              </span>
              {nada.nama}
            </button>
          </li>
        ))}
      </ul>
    </Kaca>
  )
}
