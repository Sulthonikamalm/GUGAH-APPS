import type { IdNada } from './nada'

export interface Alarm {
  id: string
  jam: number
  menit: number
  /** Angka 1 (Senin) sampai 7 (Minggu). Kosong berarti sekali pakai. */
  hari: number[]
  label: string
  catatan: string
  aktif: boolean
  idNada: IdNada | 'bergilir'
  kerapatan: number
  kekuatan: number
  targetGoyangan: number
  targetLangkah: number
}

export const GOYANGAN = { bawaan: 20, paling: 60, selang: 5 }
export const LANGKAH = { bawaan: 30, paling: 100, selang: 10 }

const bawaan = {
  idNada: 'bergilir',
  kerapatan: 3,
  kekuatan: 2,
  targetGoyangan: GOYANGAN.bawaan,
  targetLangkah: LANGKAH.bawaan,
} as const

/** Data peragaan. Bukan milik siapa pun. */
export const ALARM_PERAGAAN: Alarm[] = [
  {
    ...bawaan,
    id: 'kuliah',
    jam: 5,
    menit: 0,
    hari: [1, 2, 3, 4, 5],
    label: 'Kuliah pagi',
    catatan: 'Presentasi jam 7. Baju sudah disetrika, tinggal mandi.',
    aktif: true,
  },
  {
    ...bawaan,
    id: 'lari',
    jam: 6,
    menit: 30,
    hari: [6, 7],
    label: 'Lari pagi',
    catatan: '',
    aktif: true,
    idNada: 'fajar',
  },
  {
    ...bawaan,
    id: 'kereta',
    jam: 4,
    menit: 15,
    hari: [],
    label: 'Kejar kereta',
    catatan: '',
    aktif: false,
    idNada: 'sirene',
  },
]

const HARI = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min']
export const namaHari = (hari: number) => HARI[hari - 1]!

/** Hari berurutan diringkas, misalnya "Sen–Rab, Jum". [hari] harus urut. */
export function ringkasanHari(hari: number[]) {
  if (!hari.length) return 'Sekali saja'
  if (hari.length === HARI.length) return 'Setiap hari'
  const kelompok: number[][] = []
  for (const satu of hari) {
    const terakhir = kelompok.at(-1)
    if (terakhir?.at(-1) === satu - 1) terakhir.push(satu)
    else kelompok.push([satu])
  }
  return kelompok
    .map((satu) =>
      satu.length > 2
        ? `${namaHari(satu[0]!)}–${namaHari(satu.at(-1)!)}`
        : satu.map(namaHari).join(', '),
    )
    .join(', ')
}

const duaAngka = (angka: number) => String(angka).padStart(2, '0')
export const waktu = (jam: number, menit: number) => `${duaAngka(jam)}.${duaAngka(menit)}`

/** Saat alarm berikutnya berbunyi, dihitung dari [sekarang]. Kosong bila alarmnya mati. */
export function bunyiBerikutnya(alarm: Alarm, sekarang: Date): Date | null {
  if (!alarm.aktif) return null
  for (let selisih = 0; selisih <= 7; selisih++) {
    const calon = new Date(sekarang)
    calon.setDate(calon.getDate() + selisih)
    calon.setHours(alarm.jam, alarm.menit, 0, 0)
    const hari = calon.getDay() || 7
    if (calon > sekarang && (!alarm.hari.length || alarm.hari.includes(hari))) return calon
  }
  return null
}

const HARI_LENGKAP = ['Minggu', 'Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu']

/** Misalnya "Besok, 7 jam 12 menit lagi". */
export function sisaMenuju(tujuan: Date, sekarang: Date) {
  const awalHari = (tanggal: Date) => new Date(tanggal).setHours(0, 0, 0, 0)
  const selisih = Math.round((awalHari(tujuan) - awalHari(sekarang)) / 86_400_000)
  const kapan = ['Hari ini', 'Besok'][selisih] ?? HARI_LENGKAP[tujuan.getDay()]
  const menit = Math.ceil((tujuan.getTime() - sekarang.getTime()) / 60_000)
  const [hari, jam, sisa] = [Math.floor(menit / 1440), Math.floor((menit % 1440) / 60), menit % 60]
  const bagian = [
    hari > 0 && `${hari} hari`,
    jam > 0 && `${jam} jam`,
    !hari && sisa > 0 && `${sisa} menit`,
  ]
  return `${kapan}, ${bagian.filter(Boolean).join(' ')} lagi`
}
