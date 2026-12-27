import type { ReactNode } from 'react'
import { useBerbunyi, pemutar } from '../bunyi/pemutar'
import type { Alarm } from '../data/alarm'
import { KEKUATAN, KERAPATAN, NADA, putaranGiliran, susunPola, type IdNada } from '../data/nada'
import { alihkan, jumlah, TANTANGAN, URUTAN } from '../data/tantangan'
import { GarisWaktu } from '../komponen/GarisWaktu'
import { PengaturTingkat } from '../komponen/PengaturTingkat'
import { SakelarCair } from '../komponen/SakelarCair'
import { TombolUtama } from '../komponen/TombolUtama'
import { Kaca } from '../langit/Kaca'

export type NamaPanel = 'nada' | 'getaran' | 'tantangan'

interface Props {
  nama: NamaPanel
  alarm: Alarm
  saatBerubah: (perubahan: Partial<Alarm>) => void
  saatSelesai: () => void
}

/** Nada yang benar-benar terdengar. Yang bergilir diwakili nada hari ini. */
const nadaTerdengar = (id: Alarm['idNada']): IdNada =>
  id === 'bergilir' ? putaranGiliran(new Date()).find(({ hariIni }) => hariIni)!.nada.id : id

export function PanelUbah({ nama, alarm, saatBerubah, saatSelesai }: Props) {
  const isi: Record<NamaPanel, () => ReactNode> = {
    nada: () => <PilihNada alarm={alarm} saatBerubah={saatBerubah} />,
    getaran: () => <AturGetaran alarm={alarm} saatBerubah={saatBerubah} />,
    tantangan: () => <AturTantangan alarm={alarm} saatBerubah={saatBerubah} />,
  }
  const selesai = () => {
    pemutar.berhenti()
    saatSelesai()
  }
  return (
    <div
      className="panel"
      onClick={(kejadian) => kejadian.target === kejadian.currentTarget && selesai()}
    >
      <Kaca isi="pekat" className="panel__isi">
        {isi[nama]()}
        <TombolUtama onClick={selesai}>Selesai</TombolUtama>
      </Kaca>
    </div>
  )
}

type PropsIsi = Pick<Props, 'alarm' | 'saatBerubah'>

const PILIHAN = [
  { id: 'bergilir', nama: 'Berganti tiap hari', sifat: 'Setiap nada mendapat gilirannya' },
  ...NADA,
] as const

function PilihNada({ alarm, saatBerubah }: PropsIsi) {
  const berbunyi = useBerbunyi('demo')
  const ketuk = (id: Alarm['idNada']) => {
    if (berbunyi && alarm.idNada === id) return pemutar.berhenti()
    saatBerubah({ idNada: id })
    const nada = nadaTerdengar(id)
    void pemutar.putar('demo', nada, susunPola(nada, alarm.kerapatan, alarm.kekuatan))
  }
  return (
    <ul className="pilihan">
      {PILIHAN.map(({ id, nama, sifat }) => (
        <li key={id}>
          <button type="button" aria-pressed={alarm.idNada === id} onClick={() => ketuk(id)}>
            {nama}
            <span>{berbunyi && alarm.idNada === id ? 'Sedang berbunyi' : sifat}</span>
          </button>
        </li>
      ))}
    </ul>
  )
}

function AturGetaran({ alarm, saatBerubah }: PropsIsi) {
  const berbunyi = useBerbunyi('demo')
  const nada = nadaTerdengar(alarm.idNada)
  const pola = susunPola(nada, alarm.kerapatan, alarm.kekuatan)
  const ubah = (perubahan: Partial<Alarm>) => {
    saatBerubah(perubahan)
    const { kerapatan, kekuatan } = { ...alarm, ...perubahan }
    if (berbunyi) pemutar.gantiPola(susunPola(nada, kerapatan, kekuatan))
  }
  return (
    <>
      <GarisWaktu hentakan={pola} berbunyi={berbunyi !== null} />
      <PengaturTingkat
        judul="Kerapatan"
        teks={(nilai) => KERAPATAN[nilai]!}
        nilai={alarm.kerapatan}
        paling={KERAPATAN.length - 1}
        saatBerubah={(kerapatan) => ubah({ kerapatan })}
      />
      <PengaturTingkat
        judul="Kekuatan"
        teks={(nilai) => KEKUATAN[nilai]!}
        nilai={alarm.kekuatan}
        paling={KEKUATAN.length - 1}
        saatBerubah={(kekuatan) => ubah({ kekuatan })}
      />
      <TombolUtama
        redup
        onClick={() => (berbunyi ? pemutar.berhenti() : void pemutar.putar('demo', nada, pola))}
      >
        {berbunyi ? 'Berhenti' : 'Coba'}
      </TombolUtama>
    </>
  )
}

const AturTantangan = ({ alarm: { tantangan }, saatBerubah }: PropsIsi) => (
  <>
    <p className="redup">
      Pilih yang harus selesai sebelum alarm berhenti. Lima menit kemudian Anda ditanya lagi.
    </p>
    {URUTAN.map((satu) => {
      const { nama, bawaan, paling, selang } = TANTANGAN[satu]
      const target = tantangan[satu]
      const dari = (tingkat: number) => bawaan + tingkat * selang
      return (
        <div key={satu} className="panel__tantangan">
          {target ? (
            <PengaturTingkat
              judul={nama}
              teks={(tingkat) => jumlah(satu, dari(tingkat))}
              nilai={(target - bawaan) / selang}
              paling={(paling - bawaan) / selang}
              saatBerubah={(tingkat) =>
                saatBerubah({ tantangan: { ...tantangan, [satu]: dari(tingkat) } })
              }
            />
          ) : (
            <span>{nama}</span>
          )}
          <SakelarCair
            nyala={!!target}
            nama={nama}
            saatBerubah={() => saatBerubah({ tantangan: alihkan(tantangan, satu) })}
          />
        </div>
      )
    })}
  </>
)
