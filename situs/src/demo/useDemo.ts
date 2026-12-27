import { useEffect, useRef, useState } from 'react'
import { pemutar } from '../bunyi/pemutar'
import { ALARM_PERAGAAN, bunyiBerikutnya, type Alarm } from '../data/alarm'
import { putaranGiliran, susunPola } from '../data/nada'
import type { KeadaanDering, Tahap } from '../komponen/LayarBerdering'
import { PenghitungLangkah } from './langkah'
import { mintaIzinGerak } from './useGoyangan'

const SISA_AWAL: Partial<Record<Tahap, number>> = { jeda: 300, cek: 60 }
const LAMA_REDAM_MS = 5_000

export type Hasil = 'bangun' | 'darurat'

const nadaAlarm = ({ idNada }: Alarm) =>
  idNada === 'bergilir'
    ? putaranGiliran(new Date()).find(({ hariIni }) => hariIni)!.nada.id
    : idNada

/** Alur satu sesi alarm, mengikuti tabel `MesinTahap` di aplikasi. */
export function useDemo(catatan: string) {
  const [daftar, setDaftar] = useState(ALARM_PERAGAAN)
  const [alarm, setAlarm] = useState<Alarm | null>(null)
  const [keadaan, setKeadaan] = useState<KeadaanDering | null>(null)
  const [hasil, setHasil] = useState<Hasil | null>(null)
  const penghitung = useRef(new PenghitungLangkah())
  const kaki = useRef('')
  const redaman = useRef(0)
  const tahap = keadaan?.tahap

  const masuk = (baru: Tahap, dari: Alarm) => {
    clearTimeout(redaman.current)
    if (baru === 'goyang') {
      const id = nadaAlarm(dari)
      void pemutar.putar('demo', id, susunPola(id, dari.kerapatan, dari.kekuatan), true)
    }
    if (baru === 'jeda') pemutar.berhenti()
    if (baru === 'langkah') {
      penghitung.current = new PenghitungLangkah()
      kaki.current = ''
      redamSebentar()
    }
    setKeadaan({
      tahap: baru,
      hitungan: 0,
      target: { goyang: dari.targetGoyangan, langkah: dari.targetLangkah, jeda: 0, cek: 0 }[baru],
      sisaDetik: SISA_AWAL[baru] ?? 0,
    })
  }

  const redamSebentar = () => {
    clearTimeout(redaman.current)
    pemutar.redam(true)
    redaman.current = window.setTimeout(() => pemutar.redam(false), LAMA_REDAM_MS)
  }

  const tambah = (jumlah: number) => {
    if (!keadaan || !alarm) return
    const hitungan = keadaan.hitungan + jumlah
    if (hitungan < keadaan.target) return setKeadaan({ ...keadaan, hitungan })
    masuk(keadaan.tahap === 'goyang' ? 'langkah' : 'jeda', alarm)
  }

  const akhiri = (baru: Hasil | null) => {
    clearTimeout(redaman.current)
    pemutar.berhenti()
    setKeadaan(null)
    setHasil(baru)
  }

  const bunyikan = () => {
    void mintaIzinGerak()
    const sekarang = new Date()
    const waktuBunyi = (satu: Alarm) => bunyiBerikutnya(satu, sekarang)?.getTime() ?? Infinity
    const terdekat =
      daftar.toSorted((a, b) => waktuBunyi(a) - waktuBunyi(b))[0] ?? ALARM_PERAGAAN[0]!
    const berbunyi = {
      ...terdekat,
      catatan: terdekat.id === ALARM_PERAGAAN[0]!.id ? catatan : terdekat.catatan,
    }
    setHasil(null)
    setAlarm(berbunyi)
    masuk('goyang', berbunyi)
  }

  /** Kaki yang sama dua kali berturut-turut bukan berjalan. */
  const melangkah = (baru: 'kiri' | 'kanan') => {
    if (tahap !== 'langkah' || kaki.current === baru) return
    kaki.current = baru
    redamSebentar()
    const sah = penghitung.current.langkah(performance.now())
    if (sah) tambah(sah)
  }

  // Hitungan mundur jeda dan cek ulang.
  const habis = useRef(() => {})
  habis.current = () => alarm && masuk(tahap === 'jeda' ? 'cek' : 'goyang', alarm)
  useEffect(() => {
    if (tahap !== 'jeda' && tahap !== 'cek') return
    const sampai = Date.now() + SISA_AWAL[tahap]! * 1000
    const detak = setInterval(() => {
      const sisaDetik = Math.ceil((sampai - Date.now()) / 1000)
      if (sisaDetik <= 0) habis.current()
      else setKeadaan((lama) => lama && { ...lama, sisaDetik })
    }, 250)
    return () => clearInterval(detak)
  }, [tahap])

  useEffect(() => () => clearTimeout(redaman.current), [])

  return {
    daftar,
    simpan: (baru: Alarm) =>
      setDaftar((lama) =>
        lama.some(({ id }) => id === baru.id)
          ? lama.map((satu) => (satu.id === baru.id ? baru : satu))
          : [...lama, baru],
      ),
    hapus: (id: string) => setDaftar((lama) => lama.filter((satu) => satu.id !== id)),
    alarm,
    keadaan,
    hasil,
    bunyikan,
    mengayun: () => tahap === 'goyang' && tambah(1),
    melangkah,
    lewatiJeda: () => tahap === 'jeda' && habis.current(),
    akhiri,
  }
}
