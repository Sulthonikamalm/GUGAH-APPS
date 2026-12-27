import { useEffect, useState } from 'react'
import './layar.css'
import { bunyiBerikutnya, ringkasanHari, sisaMenuju, waktu, type Alarm } from '../data/alarm'
import { NADA } from '../data/nada'
import { Kaca } from '../langit/Kaca'
import { AngkaCair } from './AngkaCair'
import { SakelarCair } from './SakelarCair'
import { TombolUtama } from './TombolUtama'

interface Props {
  daftar: Alarm[]
  saatDiaktifkan: (id: string, aktif: boolean) => void
  saatDibuka: (id: string | null) => void
}

export const namaNada = (id: Alarm['idNada']) =>
  NADA.find((nada) => nada.id === id)?.nama ?? 'Berganti tiap hari'

function useSekarang() {
  const [sekarang, setSekarang] = useState(() => new Date())
  useEffect(() => {
    const detak = setInterval(() => setSekarang(new Date()), 10_000)
    return () => clearInterval(detak)
  }, [])
  return sekarang
}

/** Layar utama aplikasi: alarm terdekat menjadi pusat, sisanya di bawah. */
export function LayarAlarm({ daftar, saatDiaktifkan, saatDibuka }: Props) {
  const sekarang = useSekarang()
  const [terdekat] = daftar
    .flatMap((alarm) => {
      const bunyi = bunyiBerikutnya(alarm, sekarang)
      return bunyi ? [{ alarm, bunyi }] : []
    })
    .sort((a, b) => a.bunyi.getTime() - b.bunyi.getTime())
  const lainnya = daftar.filter((alarm) => alarm !== terdekat?.alarm)

  return (
    <div className="layar layar--alarm">
      <div className="layar__gulir">
        {terdekat ? (
          <div className="pusat">
            <button
              type="button"
              className="pusat__buka"
              onClick={() => saatDibuka(terdekat.alarm.id)}
            >
              <span className="pusat__kapan">{sisaMenuju(terdekat.bunyi, sekarang)}</span>
              <AngkaCair teks={waktu(terdekat.alarm.jam, terdekat.alarm.menit)} tebal={0.075} />
            </button>
            <div className="pusat__rincian">
              <span>
                {[
                  terdekat.alarm.label,
                  ringkasanHari(terdekat.alarm.hari),
                  namaNada(terdekat.alarm.idNada),
                ]
                  .filter(Boolean)
                  .join('  ·  ')}
              </span>
              <SakelarCair
                nyala
                nama={`Nyalakan alarm ${terdekat.alarm.label}`}
                saatBerubah={() => saatDiaktifkan(terdekat.alarm.id, false)}
              />
            </div>
          </div>
        ) : (
          <p className="layar__perintah pusat">Malam ini belum ada yang membangunkan Anda.</p>
        )}
        {lainnya.length > 0 && <p className="layar__bagian">Alarm lain</p>}
        {lainnya.map((alarm) => (
          <Kaca key={alarm.id} className="kartu-alarm">
            <button
              type="button"
              className="kartu-alarm__buka"
              onClick={() => saatDibuka(alarm.id)}
            >
              <span style={{ opacity: alarm.aktif ? 1 : 0.5 }}>
                <AngkaCair teks={waktu(alarm.jam, alarm.menit)} tebal={0.11} />
              </span>
              <span className="kartu-alarm__rincian">
                {alarm.label}
                <br />
                {ringkasanHari(alarm.hari)}
              </span>
            </button>
            <SakelarCair
              nyala={alarm.aktif}
              nama={`Nyalakan alarm ${alarm.label}`}
              saatBerubah={(aktif) => saatDiaktifkan(alarm.id, aktif)}
            />
          </Kaca>
        ))}
      </div>
      <TombolUtama className="layar__tombol" onClick={() => saatDibuka(null)}>
        Alarm baru
      </TombolUtama>
    </div>
  )
}
