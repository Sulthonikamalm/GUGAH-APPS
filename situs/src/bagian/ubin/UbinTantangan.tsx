import { useState } from 'react'
import { TANTANGAN } from '../../data/tantangan'
import { KejarBola } from '../../fokus/KejarBola'
import { KemajuanFokus } from '../../fokus/KemajuanFokus'
import { Kaca } from '../../langit/Kaca'

const TARGET = TANTANGAN.bola.bawaan

/** Kejar bola yang sama dengan di aplikasi, langsung bisa dimainkan. */
export function UbinTantangan() {
  const [hitungan, setHitungan] = useState(0)
  const selesai = (benar: boolean) =>
    setHitungan((lama) => (benar ? (lama % TARGET) + 1 : 0))
  return (
    <Kaca isi="tahan" className="ubin ubin--tantangan muncul">
      <div className="ubin__kata">
        <h3 className="judul-sedang">Pilih sendiri ujiannya.</h3>
        <p className="redup">
          Goyang HP, hitungan, kejar bola, atau berjalan. Boleh satu, boleh semuanya. Bola ini bisa
          Anda coba sekarang: sepuluh kali tanpa lolos.
        </p>
        {hitungan === TARGET ? (
          <p className="kemajuan-fokus" data-diulang>
            Sepuluh bola. Anda pasti sudah bangun.
          </p>
        ) : (
          <KemajuanFokus tantangan="bola" hitungan={hitungan} target={TARGET} />
        )}
      </div>
      <KejarBola hitungan={hitungan} saatSelesai={selesai} />
    </Kaca>
  )
}
