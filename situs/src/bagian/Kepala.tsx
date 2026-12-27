import logo from '../../../assets/logo/logo_gugah.svg'
import './kepala.css'
import { Kaca } from '../langit/Kaca'
import { useTema } from '../tema/tema'

export function Kepala() {
  const [tema, alihkan] = useTema()
  const siang = tema === 'siang'
  return (
    <header className="kepala">
      <a href="#mulai" className="kepala__merek">
        <img src={logo} alt="" width="44" height="44" />
        Gugah
      </a>
      <Kaca className="kepala__kanan" sudut={28}>
        <button
          type="button"
          className="ufuk"
          onClick={alihkan}
          aria-label={siang ? 'Pakai tema malam' : 'Pakai tema siang'}
        >
          <span className="ufuk__langit" aria-hidden>
            <span className="ufuk__matahari" />
          </span>
        </button>
        <a href="#unduh" className="kepala__unduh">
          Unduh
        </a>
      </Kaca>
    </header>
  )
}
