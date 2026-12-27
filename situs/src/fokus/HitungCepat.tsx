import { useEffect, useRef, useState } from 'react'
import './fokus.css'
import { AngkaCair } from '../komponen/AngkaCair'
import { LapisKaca } from '../langit/Kaca'

const ANGKA_PALING = 3
const TOMBOL = ['1', '2', '3', '4', '5', '6', '7', '8', '9', 'hapus', '0', 'kirim'] as const

const acak = (bawah: number, atas: number) =>
  bawah + Math.floor(Math.random() * (atas - bawah + 1))

/** Rentang angkanya sama dengan `soal.dart` di aplikasi. */
const PEMBUAT = [
  () => {
    const [kiri, kanan] = [acak(13, 79), acak(14, 68)]
    return { kiri, operasi: '+', kanan, jawaban: kiri + kanan }
  },
  () => {
    const [kanan, jawaban] = [acak(13, 48), acak(12, 49)]
    return { kiri: kanan + jawaban, operasi: '−', kanan, jawaban }
  },
  () => {
    const [kiri, kanan] = [acak(6, 14), acak(3, 9)]
    return { kiri, operasi: '×', kanan, jawaban: kiri * kanan }
  },
]
const soalBaru = () => PEMBUAT[acak(0, PEMBUAT.length - 1)]!()

/** Satu soal hitungan dengan papan angka besar. Papan ketik komputer juga bisa dipakai. */
export function HitungCepat({ saatSelesai }: { saatSelesai: (benar: boolean) => void }) {
  const [soal, setSoal] = useState(soalBaru)
  const [jawaban, setJawaban] = useState('')
  const [salah, setSalah] = useState(false)

  const tekan = (tombol: string) => {
    if (tombol === 'hapus') return setJawaban(jawaban.slice(0, -1))
    if (tombol !== 'kirim') return setJawaban((jawaban + tombol).slice(0, ANGKA_PALING))
    if (!jawaban) return
    const benar = Number(jawaban) === soal.jawaban
    setSalah(!benar)
    setSoal(soalBaru())
    setJawaban('')
    saatSelesai(benar)
  }
  const terkini = useRef(tekan)
  terkini.current = tekan

  useEffect(() => {
    const ketik = (kejadian: KeyboardEvent) => {
      const { key } = kejadian
      const tombol = { Backspace: 'hapus', Enter: 'kirim' }[key] ?? (/^\d$/.test(key) ? key : null)
      if (!tombol) return
      kejadian.preventDefault()
      terkini.current(tombol)
    }
    window.addEventListener('keydown', ketik)
    return () => window.removeEventListener('keydown', ketik)
  }, [])

  return (
    <div className="hitung">
      <p className="hitung__soal">
        <AngkaCair teks={String(soal.kiri)} />
        <span>{soal.operasi}</span>
        <AngkaCair teks={String(soal.kanan)} />
      </p>
      <p className="hitung__jawaban" aria-live="polite">
        {jawaban ? <AngkaCair teks={jawaban} tebal={0.11} /> : salah ? 'Salah' : '?'}
      </p>
      <div className="hitung__papan">
        {TOMBOL.map((tombol) => (
          <button
            key={tombol}
            type="button"
            className="kaca"
            aria-label={{ hapus: 'Hapus angka', kirim: 'Kirim jawaban' }[tombol as string]}
            onClick={() => tekan(tombol)}
          >
            <LapisKaca isi={tombol === 'kirim' ? 'aksen' : 'tahan'} sudut={28} />
            {tombol === 'hapus' ? (
              <svg viewBox="0 0 24 24" aria-hidden>
                <path d="M9 5h11a1 1 0 0 1 1 1v12a1 1 0 0 1-1 1H9l-6-7ZM11 9l6 6m0-6-6 6" />
              </svg>
            ) : tombol === 'kirim' ? (
              <svg viewBox="0 0 24 24" aria-hidden className="hitung__kirim">
                <path d="m5 12.5 4.5 4.5L19 7.5" />
              </svg>
            ) : (
              tombol
            )}
          </button>
        ))}
      </div>
    </div>
  )
}
