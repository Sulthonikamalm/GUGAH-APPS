import { useState } from 'react'
import { Kaca } from '../../langit/Kaca'

/** Izin yang benar-benar ada di `AndroidManifest.xml`, ditambah satu yang sengaja tidak diminta. */
const IZIN = [
  ['Alarm tepat waktu', 'Supaya berbunyi tepat di menitnya.'],
  ['Notifikasi', 'Supaya alarm bisa tampil saat HP dikunci.'],
  ['Layar penuh', 'Supaya langsung terbuka di atas layar kunci.'],
  ['Hitung langkah', 'Supaya tahu Anda benar-benar berjalan.'],
  ['Getar', 'Untuk motor getar.'],
  ['Tetap terjaga', 'Supaya HP tidak tertidur saat alarm berbunyi.'],
  ['Menyala ulang', 'Supaya alarm lanjut setelah HP dinyalakan.'],
  ['Internet', 'Tidak diminta. Alarm, catatan, dan lagu Anda tidak bisa keluar dari HP.'],
] as const

export function UbinIzin() {
  const [terbuka, setTerbuka] = useState('Internet')
  return (
    <Kaca isi="tahan" className="ubin ubin--izin muncul">
      <h3 className="judul-sedang">Tidak pernah tersambung ke internet.</h3>
      <ul className="izin">
        {IZIN.map(([nama, alasan]) => (
          <li key={nama} data-terbuka={terbuka === nama}>
            <button
              type="button"
              aria-expanded={terbuka === nama}
              onClick={() => setTerbuka(nama)}
              onPointerEnter={() => setTerbuka(nama)}
            >
              {nama === 'Internet' ? <s>{nama}</s> : nama}
            </button>
            <p className="redup">{alasan}</p>
          </li>
        ))}
      </ul>
    </Kaca>
  )
}
