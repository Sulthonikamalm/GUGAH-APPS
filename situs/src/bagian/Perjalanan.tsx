import { useRef, useState } from 'react'
import './perjalanan.css'
import { ALARM_PERAGAAN } from '../data/alarm'
import { TANTANGAN } from '../data/tantangan'
import { AngkaCair } from '../komponen/AngkaCair'
import { LayarAlarm } from '../komponen/LayarAlarm'
import { LayarBerdering, angkaDering } from '../komponen/LayarBerdering'
import { LayarBiasa, LayarSiang } from '../komponen/LayarBiasa'
import { Ponsel } from '../komponen/Ponsel'
import { TombolUtama } from '../komponen/TombolUtama'
import { buatMedanHp } from '../langit/medan'
import { LapisKaca } from '../langit/Kaca'
import { TeksMenyala } from './TeksMenyala'
import { BABAK } from './adegan'
import { useGerakPerjalanan } from './useGerakPerjalanan'

const NAMA = [...'Gugah']

const TAHAP = [
  [
    'goyang',
    'Goyangkan.',
    'Dua puluh ayunan keras. HP yang bergetar sendiri di atas meja tidak dihitung.',
  ],
  [
    'langkah',
    'Lalu berjalan.',
    'Tiga puluh langkah. Selama Anda melangkah, getarannya berhenti dan suaranya mengecil.',
  ],
  [
    'jeda',
    'Hening lima menit.',
    'Cukup untuk ke kamar mandi. Cukup juga untuk tergoda tidur lagi.',
  ],
  [
    'cek',
    'Masih bangun?',
    'Tahan tiga detik untuk menjawab. Kalau semenit tidak dijawab, alarm berbunyi lagi dari awal.',
  ],
] as const

/** Pembuka, masalah, dan urutan bangun dalam satu panggung yang menempel di layar. */
export function Perjalanan() {
  const akar = useRef<HTMLElement>(null)
  const [medan] = useState(() => buatMedanHp(0.24))
  const { layar, padam, keadaan, ditahan } = useGerakPerjalanan(akar, medan)
  const [kiri, kanan] =
    keadaan.tahap === 'jeda'
      ? angkaDering(keadaan).split('.')
      : [...angkaDering(keadaan).padStart(2, '0')]

  return (
    <section
      ref={akar}
      id="mulai"
      className="perjalanan"
      style={{ height: `calc(${BABAK.akhir} * 62svh + 100svh)` }}
    >
      <div className="panggung">
        <div className="apit apit--kiri" data-dua={keadaan.tahap === 'jeda'} aria-hidden>
          <AngkaCair teks={kiri!} tebal={0.075} />
        </div>
        <div className="apit apit--kanan" data-dua={keadaan.tahap === 'jeda'} aria-hidden>
          <AngkaCair teks={kanan!} tebal={0.075} />
        </div>

        <div className="panggung__hp" inert>
          <div className="panggung__masuk">
            <div className="panggung__ayun">
              <Ponsel medan={medan} padam={padam}>
                {layar === 'alarm' && (
                  <LayarAlarm
                    daftar={ALARM_PERAGAAN}
                    saatDiaktifkan={() => {}}
                    saatDibuka={() => {}}
                  />
                )}
                {layar === 'biasa' && <LayarBiasa />}
                {layar === 'siang' && <LayarSiang />}
                {layar === 'dering' && (
                  <LayarBerdering
                    keadaan={keadaan}
                    jam={
                      keadaan.tahap === 'cek'
                        ? '05.07'
                        : keadaan.tahap === 'jeda'
                          ? '05.02'
                          : '05.00'
                    }
                    catatan={ALARM_PERAGAAN[0]!.catatan}
                    tombol={
                      keadaan.tahap !== 'jeda' && (
                        <TombolUtama redup>
                          {keadaan.tahap === 'cek'
                            ? 'Tahan 3 detik, saya bangun'
                            : 'Darurat: tahan 60 detik'}
                        </TombolUtama>
                      )
                    }
                  />
                )}
                <span className="telunjuk" />
              </Ponsel>
            </div>
          </div>
        </div>

        <div className="pembuka wadah">
          <h1>
            <span className="pembuka__nama" aria-label="Gugah">
              {NAMA.map((huruf, urutan) => (
                <span key={urutan} className="pembuka__huruf" aria-hidden>
                  {huruf}
                </span>
              ))}
            </span>
            <span className="pembuka__susul judul-sedang">
              Alarm yang baru diam setelah Anda berjalan.
            </span>
          </h1>
          <div className="pembuka__susul pembuka__tindakan">
            <a href="#unduh" className="kaca tombol-utama">
              <LapisKaca isi="aksen" sudut={32} />
              Unduh untuk Android
            </a>
            <a href="#coba" className="pembuka__coba">
              Coba dulu di sini
            </a>
            <a href="#film" className="pembuka__coba">
              Tonton filmnya
            </a>
          </div>
        </div>

        <div className="wadah panggung__kata">
          <TeksMenyala
            className="masalah masalah--1"
            teks="Alarm biasa bisa dimatikan sambil tidur."
          />
          <TeksMenyala
            className="masalah masalah--2"
            teks="Jari Anda hafal letak tombolnya. Sadar-sadar sudah siang."
          />
          <TeksMenyala className="masalah masalah--3" teks="Gugah tidak punya tombol itu." />
          {TAHAP.map(([nama, judul, isi]) => (
            <div key={nama} className={`tahap tahap--${nama}`}>
              <h2 className="judul-besar">{judul}</h2>
              <p>{isi}</p>
            </div>
          ))}
        </div>

        <div className="jejak" aria-hidden>
          {Array.from({ length: TANTANGAN.langkah.bawaan }, (_, urutan) => (
            <span
              key={urutan}
              data-terisi={
                keadaan.tahap !== 'goyang' &&
                (keadaan.tahap !== 'langkah' || urutan < keadaan.hitungan)
              }
            />
          ))}
        </div>

        <div className="kaca jawab" aria-hidden>
          <LapisKaca isi="tahan" sudut={40} />
          <span className="jawab__isi" />
          <span className="jawab__teks">
            {ditahan ? 'Jangan dilepas' : 'Tahan 3 detik, saya bangun'}
          </span>
        </div>
      </div>
    </section>
  )
}
