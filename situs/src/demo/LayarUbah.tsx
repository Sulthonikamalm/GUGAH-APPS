import { useState } from 'react'
import './layar-ubah.css'
import { ringkasanHari, type Alarm } from '../data/alarm'
import { KERAPATAN } from '../data/nada'
import { ringkasanTantangan } from '../data/tantangan'
import { namaNada } from '../komponen/LayarAlarm'
import { PemilihHari } from '../komponen/PemilihHari'
import { TombolUtama } from '../komponen/TombolUtama'
import { Kaca, LapisKaca } from '../langit/Kaca'
import { PanelUbah, type NamaPanel } from './PanelUbah'
import { PemilihJam } from './PemilihJam'

interface Props {
  asal: Alarm
  baru: boolean
  saatJamBerubah: (jam: number, menit: number) => void
  saatSimpan: (alarm: Alarm) => void
  saatHapus: (id: string) => void
  saatKembali: () => void
}

export function LayarUbah({
  asal,
  baru,
  saatJamBerubah,
  saatSimpan,
  saatHapus,
  saatKembali,
}: Props) {
  const [alarm, setAlarm] = useState(asal)
  const [panel, setPanel] = useState<NamaPanel | null>(null)
  const ganti = (perubahan: Partial<Alarm>) => setAlarm((lama) => ({ ...lama, ...perubahan }))

  const baris: [NamaPanel, string, string][] = [
    ['nada', 'Nada', namaNada(alarm.idNada)],
    ['getaran', 'Getaran', KERAPATAN[alarm.kerapatan]!],
    ['tantangan', 'Tantangan', ringkasanTantangan(alarm.tantangan)],
  ]

  return (
    <div className="layar layar--ubah">
      <div className="layar__gulir">
        <div className="ubah__kepala">
          <button type="button" className="kaca bundar" aria-label="Kembali" onClick={saatKembali}>
            <LapisKaca isi="biasa" sudut={28} />
            <svg viewBox="0 0 24 24" aria-hidden>
              <path d="M20 12H5m7-7-7 7 7 7" />
            </svg>
          </button>
          <span>{baru ? 'Alarm baru' : 'Ubah alarm'}</span>
          {!baru && (
            <button
              type="button"
              className="kaca bundar"
              aria-label="Hapus alarm"
              onClick={() => saatHapus(alarm.id)}
            >
              <LapisKaca isi="biasa" sudut={28} />
              <svg viewBox="0 0 24 24" aria-hidden>
                <path d="M5 7h14M10 7V4.5h4V7m-7.5 0 .8 12.5h9.4L17.5 7" />
              </svg>
            </button>
          )}
        </div>
        <PemilihJam
          jam={alarm.jam}
          menit={alarm.menit}
          saatBerubah={(jam, menit) => {
            ganti({ jam, menit })
            saatJamBerubah(jam, menit)
          }}
        />
        <PemilihHari terpilih={alarm.hari} saatBerubah={(hari) => ganti({ hari })} />
        <p className="ubah__ringkasan redup">{ringkasanHari(alarm.hari)}</p>
        <Kaca className="ubah__baris">
          {baris.map(([nama, judul, nilai]) => (
            <button key={nama} type="button" onClick={() => setPanel(nama)}>
              {judul}
              <span>{nilai}</span>
            </button>
          ))}
        </Kaca>
        <Kaca className="ubah__baris">
          <input
            aria-label="Nama alarm"
            placeholder="Beri nama, misalnya kuliah pagi"
            value={alarm.label}
            maxLength={40}
            onChange={(kejadian) => ganti({ label: kejadian.target.value })}
          />
        </Kaca>
      </div>
      <TombolUtama
        className="layar__tombol"
        onClick={() => saatSimpan({ ...alarm, label: alarm.label.trim(), aktif: true })}
      >
        Simpan
      </TombolUtama>
      {panel && (
        <PanelUbah
          nama={panel}
          alarm={alarm}
          saatBerubah={ganti}
          saatSelesai={() => setPanel(null)}
        />
      )}
    </div>
  )
}
