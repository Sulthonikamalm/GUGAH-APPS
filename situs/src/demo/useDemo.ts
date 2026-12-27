import { useEffect, useRef, useState } from 'react'
import { pemutar } from '../bunyi/pemutar'
import { ALARM_PERAGAAN, bunyiBerikutnya, type Alarm } from '../data/alarm'
import { putaranGiliran, susunPola } from '../data/nada'
import { dipilih, type Tantangan } from '../data/tantangan'
import type { KeadaanDering, Tahap } from '../komponen/LayarBerdering'
import { PenghitungLangkah } from './langkah'
import { mintaIzinGerak } from './useGoyangan'

const SISA_AWAL: Partial<Record<Tahap, number>> = { jeda: 300, cek: 60 }
/** Volume yang tersisa dan lama menunggu respons berikutnya, sama dengan `PeredamRespons`. */
const REDAMAN: Partial<Record<Tahap, [volume: number, lamaMs: number]>> = {
  hitung: [0, 20_000],
  bola: [0, 6_000],
  langkah: [0.5, 5_000],
}
const diLayar = (tahap?: Tahap) => tahap === 'hitung' || tahap === 'bola'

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
    pemutar.redam(1)
    if (baru === 'jeda') pemutar.berhenti()
    if (baru === 'langkah') {
      penghitung.current = new PenghitungLangkah()
      kaki.current = ''
      direspons(baru)
    }
    setKeadaan({
      tahap: baru,
      hitungan: 0,
      target: dari.tantangan[baru as Tantangan] ?? 0,
      sisaDetik: SISA_AWAL[baru] ?? 0,
    })
  }

  const mulaiPutaran = (dari: Alarm) => {
    const id = nadaAlarm(dari)
    void pemutar.putar('demo', id, susunPola(id, dari.kerapatan, dari.kekuatan), true)
    masuk(dipilih(dari.tantangan)[0]!, dari)
  }

  const direspons = (tahap: Tahap) => {
    const redam = REDAMAN[tahap]
    if (!redam) return
    clearTimeout(redaman.current)
    pemutar.redam(redam[0])
    redaman.current = window.setTimeout(berhentiMerespons, redam[1])
  }

  /** Suara kembali penuh. Tantangan di layar butuh fokus, jadi diulang dari nol. */
  const berhentiMerespons = () => {
    clearTimeout(redaman.current)
    pemutar.redam(1)
    setKeadaan((lama) => (lama && diLayar(lama.tahap) ? { ...lama, hitungan: 0 } : lama))
  }

  const tambah = (jumlah: number) => {
    if (!keadaan || !alarm) return
    const hitungan = keadaan.hitungan + jumlah
    if (hitungan < keadaan.target) {
      direspons(keadaan.tahap)
      return setKeadaan({ ...keadaan, hitungan })
    }
    const urutan = dipilih(alarm.tantangan)
    masuk(urutan[urutan.indexOf(keadaan.tahap as Tantangan) + 1] ?? 'jeda', alarm)
  }

  const akhiri = (baru: Hasil | null) => {
    clearTimeout(redaman.current)
    pemutar.berhenti()
    setKeadaan(null)
    setHasil(baru)
  }

  const sekarang = new Date()
  const waktuBunyi = (satu: Alarm) => bunyiBerikutnya(satu, sekarang)?.getTime() ?? Infinity
  const terdekat = daftar.toSorted((a, b) => waktuBunyi(a) - waktuBunyi(b))[0] ?? ALARM_PERAGAAN[0]!

  const bunyikan = () => {
    void mintaIzinGerak()
    const berbunyi = {
      ...terdekat,
      catatan: terdekat.id === ALARM_PERAGAAN[0]!.id ? catatan : terdekat.catatan,
    }
    setHasil(null)
    setAlarm(berbunyi)
    mulaiPutaran(berbunyi)
  }

  /** Kaki yang sama dua kali berturut-turut bukan berjalan. */
  const melangkah = (baru: 'kiri' | 'kanan') => {
    if (tahap !== 'langkah' || kaki.current === baru) return
    kaki.current = baru
    direspons(tahap)
    const sah = penghitung.current.langkah(performance.now())
    if (sah) tambah(sah)
  }

  // Hitungan mundur jeda dan cek ulang.
  const habis = useRef(() => {})
  habis.current = () => alarm && (tahap === 'jeda' ? masuk('cek', alarm) : mulaiPutaran(alarm))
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
    /** Alarm yang akan dibunyikan demo. */
    terdekat,
    alarm,
    keadaan,
    hasil,
    bunyikan,
    mengayun: () => tahap === 'goyang' && tambah(1),
    melangkah,
    /** Hasil satu soal atau satu bola. */
    jawab: (benar: boolean) => (benar ? tambah(1) : berhentiMerespons()),
    lewatiJeda: () => tahap === 'jeda' && habis.current(),
    akhiri,
  }
}
