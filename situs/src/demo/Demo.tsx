import gsap from 'gsap'
import { useEffect, useRef, useState } from 'react'
import './demo.css'
import { useGerakBunyi } from '../bunyi/gerakBunyi'
import { HitungCepat } from '../fokus/HitungCepat'
import { KejarBola } from '../fokus/KejarBola'
import { KemajuanFokus } from '../fokus/KemajuanFokus'
import { gulirKe, useFajar, useMuncul } from '../gerak/gulir'
import { useTahan } from '../gerak/useTahan'
import { ALARM_PERAGAAN, waktu, type Alarm } from '../data/alarm'
import { LayarAlarm } from '../komponen/LayarAlarm'
import { LayarBerdering, fajarDering } from '../komponen/LayarBerdering'
import { Ponsel } from '../komponen/Ponsel'
import { TombolUtama } from '../komponen/TombolUtama'
import { buatMedanHp, halaman } from '../langit/medan'
import { LayarUbah } from './LayarUbah'
import { PanduanDemo } from './PanduanDemo'
import { useDemo } from './useDemo'
import { useGoyangan } from './useGoyangan'

const FAJAR_TENANG = 0.24

/** Langit layar ubah mengikuti jam yang dipilih, rumus yang sama dengan `fajarPadaJam`. */
function fajarPadaJam(jam: number, menit: number) {
  const pukul = jam + menit / 60
  const pagi = gsap.utils.clamp(0, 1, (pukul - 5.5) / 2 + 0.7)
  const petang = gsap.utils.clamp(0, 1, (18 - pukul) / 2 + 0.7)
  return 0.1 + 0.36 * gsap.parseEase('sine.inOut')(pagi * petang)
}

export function Demo({ catatan }: { catatan: string }) {
  const bagian = useRef<HTMLElement>(null)
  const hp = useRef<HTMLDivElement>(null)
  const [medan] = useState(() => buatMedanHp(FAJAR_TENANG))
  const [diubah, setDiubah] = useState<{ alarm: Alarm; baru: boolean } | null>(null)
  const demo = useDemo(catatan)
  const { keadaan, alarm } = demo
  const tahap = keadaan?.tahap

  useFajar(bagian, 0.3, FAJAR_TENANG)
  useMuncul(bagian)
  useGerakBunyi(bagian, 'demo')
  useGoyangan(hp, tahap === 'goyang', demo.mengayun)

  const cek = tahap === 'cek'
  const { sisaDetik, kendali } = useTahan(cek ? 3 : 60, () =>
    demo.akhiri(cek ? 'bangun' : 'darurat'),
  )

  // Matahari di HP dan di halaman naik bersama setiap goyangan dan langkah.
  const fajar = keadaan ? fajarDering(keadaan) : null
  useEffect(() => {
    if (fajar === null) return
    gsap.to([medan, halaman], { fajar, duration: 1.1, overwrite: 'auto' })
    return () =>
      void gsap.to([medan, halaman], { fajar: FAJAR_TENANG, duration: 1.8, overwrite: 'auto' })
  }, [fajar, medan])

  // Alarm demo tidak boleh terus berjalan setelah ditinggal menggulir.
  const akhiri = useRef(demo.akhiri)
  akhiri.current = demo.akhiri
  useEffect(() => {
    if (!tahap) return
    const pengamat = new IntersectionObserver(([kejadian]) => {
      if (!kejadian?.isIntersecting) akhiri.current(null)
    })
    pengamat.observe(bagian.current!)
    return () => pengamat.disconnect()
  }, [tahap])

  const menujuJam = (jam: number, menit: number) =>
    gsap.to(medan, { fajar: fajarPadaJam(jam, menit), duration: 1.1, overwrite: 'auto' })

  const buka = (id: string | null) => {
    const lama = demo.daftar.find((satu) => satu.id === id)
    const asal = lama ?? {
      ...ALARM_PERAGAAN[0]!,
      id: crypto.randomUUID(),
      hari: [],
      label: '',
      catatan: '',
    }
    setDiubah({ alarm: asal, baru: !lama })
    menujuJam(asal.jam, asal.menit)
  }
  const tutup = () => {
    setDiubah(null)
    gsap.to(medan, { fajar: FAJAR_TENANG, duration: 1.1, overwrite: 'auto' })
  }

  const bunyikan = () => {
    setDiubah(null)
    gulirKe(bagian.current!)
    demo.bunyikan()
  }

  return (
    <section ref={bagian} id="coba" className="demo wadah" data-tahap={tahap}>
      <PanduanDemo demo={demo} saatBunyikan={bunyikan} />

      <div className="demo__hp muncul">
        <Ponsel medan={medan} acuan={hp}>
          {keadaan && alarm ? (
            <LayarBerdering
              keadaan={keadaan}
              jam={waktu(
                alarm.jam,
                alarm.menit + { goyang: 0, hitung: 0, bola: 1, langkah: 1, jeda: 2, cek: 7 }[keadaan.tahap],
              )}
              catatan={alarm.catatan}
              fokus={
                (keadaan.tahap === 'bola' || keadaan.tahap === 'hitung') && (
                  <>
                    <KemajuanFokus key={keadaan.tahap} tantangan={keadaan.tahap} {...keadaan} />
                    {keadaan.tahap === 'bola' ? (
                      <KejarBola hitungan={keadaan.hitungan} saatSelesai={demo.jawab} />
                    ) : (
                      <HitungCepat saatSelesai={demo.jawab} />
                    )}
                  </>
                )
              }
              sisaTahan={!cek && sisaDetik !== null ? sisaDetik : undefined}
              tombol={
                keadaan.tahap !== 'jeda' && (
                  <TombolUtama
                    redup
                    className="tahan"
                    {...kendali}
                    onPointerDown={(kejadian) => {
                      // Tanpa ini, menahan tombol ikut dihitung sebagai menyeret HP.
                      kejadian.stopPropagation()
                      kejadian.nativeEvent.stopImmediatePropagation()
                      kendali.onPointerDown(kejadian)
                    }}
                  >
                    {sisaDetik !== null
                      ? 'Jangan dilepas'
                      : cek
                        ? 'Tahan 3 detik, saya bangun'
                        : 'Darurat: tahan 60 detik'}
                  </TombolUtama>
                )
              }
            />
          ) : diubah ? (
            <LayarUbah
              key={diubah.alarm.id}
              asal={diubah.alarm}
              baru={diubah.baru}
              saatJamBerubah={menujuJam}
              saatSimpan={(baru) => {
                demo.simpan(baru)
                tutup()
              }}
              saatHapus={(id) => {
                demo.hapus(id)
                tutup()
              }}
              saatKembali={tutup}
            />
          ) : (
            <LayarAlarm
              daftar={demo.daftar}
              saatDiaktifkan={(id, aktif) =>
                demo.simpan({ ...demo.daftar.find((satu) => satu.id === id)!, aktif })
              }
              saatDibuka={buka}
            />
          )}
        </Ponsel>
      </div>
    </section>
  )
}
